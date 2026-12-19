package com.looper.player

import android.media.AudioFormat
import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.os.Handler
import android.os.Looper
import android.os.Process
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.FileInputStream
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicInteger
import kotlin.math.PI
import kotlin.math.exp
import kotlin.math.sqrt

/**
 * Reads a whole song file once, for the seek bars drawn from the song: how
 * loud it is, and how loud its lows and highs are, [FPS] times a second.
 * What that says about the song is worked out in Dart (song_shape.dart).
 *
 * One song at a time on a background-priority thread; asking for another
 * song stops the one being read.
 */
object SongShape {
    const val CHANNEL = "com.looper.player/song_shape"
    private const val FPS = 43.066
    private const val TIMEOUT_US = 10_000L

    private val worker = Executors.newSingleThreadExecutor { job ->
        Thread({
            Process.setThreadPriority(Process.THREAD_PRIORITY_BACKGROUND)
            job.run()
        }, "song-shape")
    }
    private val main = Handler(Looper.getMainLooper())
    private val latest = AtomicInteger()

    fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "read") return result.notImplemented()
        val path = call.argument<String>("path") ?: return result.success(null)
        val turn = latest.incrementAndGet()
        worker.execute {
            // Null when it was stopped or can't be decoded: the bar then
            // learns the song as it plays, like a streamed one.
            val read = try {
                if (turn == latest.get()) read(path) { turn != latest.get() } else null
            } catch (_: Throwable) {
                null
            }
            main.post { result.success(read) }
        }
    }

    private class Levels(rate: Int, private val channels: Int) {
        private val hop = (rate / FPS).toInt().coerceAtLeast(1)
        private val keepLow = 1 - exp(-2 * PI * 130 / rate)
        private val keepHigh = 1 - exp(-2 * PI * 1800 / rate)
        val fps = rate.toDouble() / hop
        private var low1 = 0.0
        private var low2 = 0.0
        private var under = 0.0
        private var all = 0.0
        private var lows = 0.0
        private var highs = 0.0
        private var inHop = 0
        private var channel = 0
        private var mix = 0.0
        private var out = FloatArray(3 * 16384)
        private var size = 0

        fun add(sample: Double) {
            mix += sample
            if (++channel < channels) return
            val x = mix / channels
            channel = 0
            mix = 0.0
            low1 += keepLow * (x - low1)
            low2 += keepLow * (low1 - low2)
            under += keepHigh * (x - under)
            all += x * x
            lows += low2 * low2
            highs += (x - under) * (x - under)
            if (++inHop < hop) return
            if (size + 3 > out.size) out = out.copyOf(out.size * 2)
            out[size++] = sqrt(all / hop).toFloat()
            out[size++] = sqrt(lows / hop).toFloat()
            out[size++] = sqrt(highs / hop).toFloat()
            inHop = 0
            all = 0.0
            lows = 0.0
            highs = 0.0
        }

        fun done(): FloatArray = out.copyOf(size)
    }

    private fun read(path: String, stopped: () -> Boolean): Map<String, Any>? {
        val extractor = MediaExtractor()
        var codec: MediaCodec? = null
        try {
            FileInputStream(path).use { extractor.setDataSource(it.fd) }
            val track = (0 until extractor.trackCount).firstOrNull {
                extractor.getTrackFormat(it).getString(MediaFormat.KEY_MIME)?.startsWith("audio/") == true
            } ?: return null
            extractor.selectTrack(track)
            val format = extractor.getTrackFormat(track)
            val decoder = MediaCodec.createDecoderByType(format.getString(MediaFormat.KEY_MIME)!!)
            codec = decoder
            decoder.configure(format, null, null, 0)
            decoder.start()

            var levels: Levels? = null
            var rate = 0
            var channels = 0
            var encoding = AudioFormat.ENCODING_PCM_16BIT
            fun follow(f: MediaFormat) {
                val r = f.getInteger(MediaFormat.KEY_SAMPLE_RATE)
                val c = f.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
                encoding = if (f.containsKey(MediaFormat.KEY_PCM_ENCODING)) {
                    f.getInteger(MediaFormat.KEY_PCM_ENCODING)
                } else {
                    AudioFormat.ENCODING_PCM_16BIT
                }
                if (levels == null || r != rate || c != channels) levels = Levels(r, c)
                rate = r
                channels = c
            }

            val info = MediaCodec.BufferInfo()
            var fed = false
            while (true) {
                if (stopped()) return null
                if (!fed) {
                    val i = decoder.dequeueInputBuffer(TIMEOUT_US)
                    if (i >= 0) {
                        val n = extractor.readSampleData(decoder.getInputBuffer(i)!!, 0)
                        if (n < 0) {
                            decoder.queueInputBuffer(i, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                            fed = true
                        } else {
                            decoder.queueInputBuffer(i, 0, n, extractor.sampleTime, 0)
                            extractor.advance()
                        }
                    }
                }
                val o = decoder.dequeueOutputBuffer(info, TIMEOUT_US)
                if (o == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
                    follow(decoder.outputFormat)
                } else if (o >= 0) {
                    if (info.size > 0) {
                        if (levels == null) follow(decoder.outputFormat)
                        val pcm = decoder.getOutputBuffer(o)!!
                        pcm.position(info.offset)
                        pcm.limit(info.offset + info.size)
                        if (!add(pcm.slice().order(ByteOrder.nativeOrder()), encoding, levels!!)) return null
                    }
                    decoder.releaseOutputBuffer(o, false)
                    if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) break
                }
            }
            val l = levels ?: return null
            return mapOf("fps" to l.fps, "levels" to l.done())
        } finally {
            codec?.runCatching { stop() }
            codec?.release()
            extractor.release()
        }
    }

    /** False for a sample format it doesn't know. */
    private fun add(pcm: ByteBuffer, encoding: Int, levels: Levels): Boolean {
        when (encoding) {
            AudioFormat.ENCODING_PCM_16BIT -> {
                val s = pcm.asShortBuffer()
                while (s.hasRemaining()) levels.add(s.get() / 32768.0)
            }
            AudioFormat.ENCODING_PCM_FLOAT -> {
                val s = pcm.asFloatBuffer()
                while (s.hasRemaining()) levels.add(s.get().toDouble())
            }
            AudioFormat.ENCODING_PCM_32BIT -> {
                val s = pcm.asIntBuffer()
                while (s.hasRemaining()) levels.add(s.get() / 2147483648.0)
            }
            AudioFormat.ENCODING_PCM_24BIT_PACKED -> while (pcm.remaining() >= 3) {
                val b0 = pcm.get().toInt() and 0xFF
                val b1 = pcm.get().toInt() and 0xFF
                levels.add(((pcm.get().toInt() shl 16) or (b1 shl 8) or b0) / 8388608.0)
            }
            else -> return false
        }
        return true
    }
}
