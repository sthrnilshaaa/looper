package com.looper.player

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.Log
import androidx.core.app.NotificationCompat

class LooperTaskService : Service() {
    companion object {
        const val ACTION_BEGIN_HANDOVER = "com.looper.player.action.BEGIN_HANDOVER"
        const val ACTION_END_HANDOVER = "com.looper.player.action.END_HANDOVER"
        private const val HANDOVER_CHANNEL_ID = "looper_crossfade_handover"
        private const val HANDOVER_NOTIFICATION_ID = 4099
        private const val HANDOVER_TIMEOUT_MS = 3000L
    }

    private val handler = Handler(Looper.getMainLooper())
    private var inHandoverForeground = false
    private val endHandoverTimeout = Runnable { endHandoverForeground() }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_BEGIN_HANDOVER -> beginHandoverForeground()
            ACTION_END_HANDOVER -> endHandoverForeground()
        }
        return START_NOT_STICKY
    }

    private fun beginHandoverForeground() {
        handler.removeCallbacks(endHandoverTimeout)
        handler.postDelayed(endHandoverTimeout, HANDOVER_TIMEOUT_MS)
        if (inHandoverForeground) return

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val nm = getSystemService(NotificationManager::class.java)
                if (nm.getNotificationChannel(HANDOVER_CHANNEL_ID) == null) {
                    val channel = NotificationChannel(
                        HANDOVER_CHANNEL_ID,
                        "Playback Transition",
                        NotificationManager.IMPORTANCE_MIN
                    ).apply {
                        setShowBadge(false)
                        setSound(null, null)
                        enableVibration(false)
                    }
                    nm.createNotificationChannel(channel)
                }
            }

            val notification = NotificationCompat.Builder(this, HANDOVER_CHANNEL_ID)
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle("Looper Player")
                .setSilent(true)
                .setOngoing(true)
                .setPriority(NotificationCompat.PRIORITY_MIN)
                .build()

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(
                    HANDOVER_NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK
                )
            } else {
                startForeground(HANDOVER_NOTIFICATION_ID, notification)
            }
            inHandoverForeground = true
            Log.d("LooperTaskService", "Entered handover foreground (mediaPlayback)")
        } catch (e: Exception) {
            Log.w("LooperTaskService", "Failed to enter handover foreground", e)
        }
    }

    private fun endHandoverForeground() {
        handler.removeCallbacks(endHandoverTimeout)
        if (!inHandoverForeground) return
        inHandoverForeground = false
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                stopForeground(STOP_FOREGROUND_REMOVE)
            } else {
                @Suppress("DEPRECATION")
                stopForeground(true)
            }
            Log.d("LooperTaskService", "Exited handover foreground")
        } catch (e: Exception) {
            Log.w("LooperTaskService", "Failed to exit handover foreground", e)
        }
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        Log.d("LooperTaskService", "onTaskRemoved: App swiped away from recent apps list")
        if (MainActivity.stopOnTaskRemoved) {
            Log.d("LooperTaskService", "stopOnTaskRemoved is true, cleaning up MediaSession and terminating process")
            
            stopService(
                Intent().setClassName(
                    packageName,
                    "com.alesdrnz.mpv_audio_kit.media_session.MpvMediaSessionService"
                )
            )
            stopSelf()
            android.os.Process.killProcess(android.os.Process.myPid())
        } else {
            // Media3 already keeps its foreground media service alive while
            // playback is active. Restarting its internal manager here caused
            // duplicate notifications and races during task removal.
            Log.d("LooperTaskService", "Playback service remains owned by Media3")
        }
        super.onTaskRemoved(rootIntent)
    }
}
