package com.looper.player

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Rect
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.net.Uri
import android.os.Bundle
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.Person
import androidx.core.app.RemoteInput
import androidx.core.content.LocusIdCompat
import androidx.core.content.pm.ShortcutInfoCompat
import androidx.core.content.pm.ShortcutManagerCompat
import androidx.core.graphics.drawable.IconCompat
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel

/**
 * Looper Connect chat messages that arrive while the app isn't on screen.
 * One notification for the whole chat; Dart decides when
 * (connect_chat_notification.dart).
 */
object ConnectChatNotification {
    private const val TAG = "ConnectChat"
    // The first one had the system's sound, and a channel's sound can't be
    // changed once it exists. This one is silent: the app plays its own.
    private const val OLD_CHANNEL_ID = "looper_connect_chat"
    private const val CHANNEL_ID = "looper_connect_chat_v2"
    private const val NOTIFICATION_ID = 4101

    // One conversation: everyone linked shares the same chat.
    private const val SHORTCUT_ID = "connect_chat"
    const val ACTION_REPLY = "com.looper.player.action.REPLY_CONNECT_CHAT"
    const val ACTION_READ = "com.looper.player.action.READ_CONNECT_CHAT"
    private const val KEY_REPLY = "reply"
    private const val EXTRA_LABELS = "labels"

    /** [labels]: channel, you, reply, read and offline, in the app's language. */
    fun show(
        context: Context,
        labels: Bundle,
        fromId: String,
        fromName: String,
        text: String,
        photoPath: String?,
        isGroup: Boolean
    ) {
        try {
            val title = labels.getString("channel") ?: "Looper Connect"
            val face = IconCompat.createWithAdaptiveBitmap(avatar(fromName, photoPath))
            val person = Person.Builder().setKey(fromId).setName(fromName).setIcon(face).build()
            // The messages still in the shade stay above the new one.
            val style = shownStyle(context) ?: NotificationCompat.MessagingStyle(
                Person.Builder().setName(labels.getString("you") ?: "Looper").build()
            )
            // Somebody else wrote before and left since: still a group.
            val group = isGroup || style.messages.any { it.person != null && it.person?.key != fromId }
            style.isGroupConversation = group
            style.conversationTitle = if (group) title else null
            style.addMessage(text, System.currentTimeMillis(), person)
            pushShortcut(context, if (group) title else fromName, person, face.takeIf { !group })
            post(context, style, labels)
        } catch (e: Exception) {
            Log.w(TAG, "Could not show a chat message", e)
        }
    }

    /** A button of the notification, by way of ConnectService. */
    fun onAction(context: Context, intent: Intent) {
        // Not MainActivity's activeEngine: that is gone once Android removes
        // the Activity, while Dart runs on in the cached engine.
        val channel = FlutterEngineCache.getInstance().get("looper_cached_engine")?.let {
            MethodChannel(it.dartExecutor.binaryMessenger, "com.looper.player/connect_link")
        }
        if (intent.action == ACTION_READ) {
            hide(context)
            channel?.invokeMethod("onChatRead", null)
            return
        }
        val labels = intent.getBundleExtra(EXTRA_LABELS) ?: Bundle()
        val text = RemoteInput.getResultsFromIntent(intent)
            ?.getCharSequence(KEY_REPLY)?.toString()?.trim().orEmpty()
        // Always posted again, or Android shows the reply as sending for ever.
        fun done(sent: Boolean) {
            try {
                val style = shownStyle(context) ?: return
                if (sent) style.addMessage(text, System.currentTimeMillis(), null as Person?)
                val failed = !sent && text.isNotEmpty()
                post(
                    context, style, labels,
                    silent = true,
                    note = if (failed) labels.getString("offline") else null
                )
            } catch (e: Exception) {
                Log.w(TAG, "Could not show the reply", e)
            }
        }
        if (channel == null || text.isEmpty()) return done(false)
        channel.invokeMethod("onChatReply", text, object : MethodChannel.Result {
            override fun success(result: Any?) = done(result == true)
            override fun error(code: String, message: String?, details: Any?) = done(false)
            override fun notImplemented() = done(false)
        })
    }

    private fun shownStyle(context: Context) =
        context.getSystemService(NotificationManager::class.java).activeNotifications
            .firstOrNull { it.id == NOTIFICATION_ID }
            ?.let {
                NotificationCompat.MessagingStyle
                    .extractMessagingStyleFromNotification(it.notification)
            }

    private fun post(
        context: Context,
        style: NotificationCompat.MessagingStyle,
        labels: Bundle,
        silent: Boolean = false,
        note: String? = null
    ) {
        val manager = context.getSystemService(NotificationManager::class.java)
        manager.deleteNotificationChannel(OLD_CHANNEL_ID)
        manager.createNotificationChannel(
            NotificationChannel(
                CHANNEL_ID,
                labels.getString("channel") ?: "Looper Connect",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                setSound(null, null)
                enableVibration(true)
            }
        )
        val replyLabel = labels.getString("reply") ?: "Reply"
        val reply = NotificationCompat.Action.Builder(
            0, replyLabel,
            // Mutable: Android puts the typed text in it.
            action(context, 5, ACTION_REPLY, labels, PendingIntent.FLAG_MUTABLE)
        )
            .addRemoteInput(RemoteInput.Builder(KEY_REPLY).setLabel(replyLabel).build())
            .setSemanticAction(NotificationCompat.Action.SEMANTIC_ACTION_REPLY)
            .setAllowGeneratedReplies(true)
            .setShowsUserInterface(false)
            .build()
        val read = NotificationCompat.Action.Builder(
            0, labels.getString("read") ?: "Mark as read",
            action(context, 6, ACTION_READ, labels, PendingIntent.FLAG_IMMUTABLE)
        )
            .setSemanticAction(NotificationCompat.Action.SEMANTIC_ACTION_MARK_AS_READ)
            .setShowsUserInterface(false)
            .build()
        manager.notify(
            NOTIFICATION_ID,
            NotificationCompat.Builder(context, CHANNEL_ID)
                .setSmallIcon(R.drawable.ic_notification_session)
                .setStyle(style)
                // With the shortcut Android 11+ lists it under Conversations.
                .setShortcutId(SHORTCUT_ID)
                .setLocusId(LocusIdCompat(SHORTCUT_ID))
                .apply { style.messages.lastOrNull { it.person != null }?.person?.let(::addPerson) }
                .setContentIntent(openChat(context))
                .addAction(reply)
                .addAction(read)
                .setSubText(note)
                .setSilent(silent)
                .setAutoCancel(true)
                .setShowWhen(true)
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setCategory(NotificationCompat.CATEGORY_MESSAGE)
                .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
                .build()
        )
    }

    private fun action(
        context: Context,
        requestCode: Int,
        action: String,
        labels: Bundle,
        mutability: Int
    ): PendingIntent = PendingIntent.getService(
        context,
        requestCode,
        Intent(context, ConnectService::class.java)
            .setAction(action)
            .putExtra(EXTRA_LABELS, labels),
        PendingIntent.FLAG_UPDATE_CURRENT or mutability
    )

    private fun pushShortcut(context: Context, name: String, person: Person, face: IconCompat?) {
        try {
            ShortcutManagerCompat.pushDynamicShortcut(
                context,
                ShortcutInfoCompat.Builder(context, SHORTCUT_ID)
                    .setShortLabel(name)
                    .setLongLived(true)
                    .setLocusId(LocusIdCompat(SHORTCUT_ID))
                    .setCategories(setOf("android.shortcut.conversation"))
                    .setPerson(person)
                    .setIcon(face ?: IconCompat.createWithResource(context, R.mipmap.ic_launcher))
                    .setIntent(chatIntent(context))
                    .build()
            )
        } catch (e: Exception) {
            // The message still shows, only not under Conversations.
            Log.w(TAG, "Could not publish the chat shortcut", e)
        }
    }

    /**
     * The sender's photo, else their first letter. An adaptive icon shows only
     * its middle two thirds, so the picture goes there, uncropped.
     */
    private fun avatar(name: String, photoPath: String?): Bitmap {
        val bitmap = Bitmap.createBitmap(216, 216, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        canvas.drawColor(0xFF3A3A3C.toInt())
        val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
        val photo = photoPath?.let { BitmapFactory.decodeFile(it) }
        if (photo != null) {
            val side = minOf(photo.width, photo.height)
            val x = (photo.width - side) / 2
            val y = (photo.height - side) / 2
            canvas.drawBitmap(
                photo, Rect(x, y, x + side, y + side), Rect(36, 36, 180, 180), paint
            )
        } else {
            val first = name.trim().ifEmpty { "L" }
            paint.color = Color.WHITE
            paint.textSize = 72f
            paint.textAlign = Paint.Align.CENTER
            canvas.drawText(
                first.substring(0, first.offsetByCodePoints(0, 1)).uppercase(),
                108f, 108f - (paint.ascent() + paint.descent()) / 2, paint
            )
        }
        return bitmap
    }

    /**
     * The chat's own short sound. On silent or vibrate Android mutes
     * notification sounds, so there it plays as media, at the media volume:
     * the switch in the settings decides, not the ringer. Do Not Disturb still
     * keeps it quiet. It never takes the audio focus, so the music plays on
     * underneath.
     */
    fun playSound(context: Context) {
        try {
            val ringerOff = context.getSystemService(AudioManager::class.java)
                .ringerMode != AudioManager.RINGER_MODE_NORMAL
            val doNotDisturb = context.getSystemService(NotificationManager::class.java)
                .currentInterruptionFilter > NotificationManager.INTERRUPTION_FILTER_ALL
            val usage = if (ringerOff && !doNotDisturb) AudioAttributes.USAGE_MEDIA
                else AudioAttributes.USAGE_NOTIFICATION
            MediaPlayer.create(
                context,
                R.raw.connect_chat_message,
                AudioAttributes.Builder()
                    .setUsage(usage)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
                AudioManager.AUDIO_SESSION_ID_GENERATE
            )?.apply {
                setOnCompletionListener { it.release() }
                setOnErrorListener { player, _, _ ->
                    player.release()
                    true
                }
                start()
            }
        } catch (e: Exception) {
            Log.w(TAG, "Could not play the chat sound", e)
        }
    }

    fun hide(context: Context) =
        context.getSystemService(NotificationManager::class.java).cancel(NOTIFICATION_ID)

    /** The same way in as a Connect link; see ConnectLinkHandler.open. */
    private fun openChat(context: Context): PendingIntent = PendingIntent.getActivity(
        context,
        2,
        chatIntent(context),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
    )

    private fun chatIntent(context: Context) = Intent(context, MainActivity::class.java)
        .setAction(Intent.ACTION_VIEW)
        .setData(Uri.parse("looper://connect/chat"))
        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
}
