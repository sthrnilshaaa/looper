package com.looper.player

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.BitmapFactory
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.net.Uri
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.Person
import androidx.core.graphics.drawable.IconCompat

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

    fun show(
        context: Context,
        channelName: String,
        fromId: String,
        fromName: String,
        text: String,
        photoPath: String?
    ) {
        val manager = context.getSystemService(NotificationManager::class.java)
        try {
            manager.deleteNotificationChannel(OLD_CHANNEL_ID)
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    channelName,
                    NotificationManager.IMPORTANCE_HIGH
                ).apply {
                    setSound(null, null)
                    enableVibration(true)
                }
            )
            val person = Person.Builder().setKey(fromId).setName(fromName).apply {
                photoPath?.let { BitmapFactory.decodeFile(it) }
                    ?.let { setIcon(IconCompat.createWithAdaptiveBitmap(it)) }
            }.build()
            // The messages still in the shade stay above the new one.
            val style = manager.activeNotifications
                .firstOrNull { it.id == NOTIFICATION_ID }
                ?.let {
                    NotificationCompat.MessagingStyle
                        .extractMessagingStyleFromNotification(it.notification)
                }
                ?: NotificationCompat.MessagingStyle(
                    Person.Builder().setName("Looper").build()
                )
            style.addMessage(text, System.currentTimeMillis(), person)
            manager.notify(
                NOTIFICATION_ID,
                NotificationCompat.Builder(context, CHANNEL_ID)
                    .setSmallIcon(R.drawable.ic_notification_session)
                    .setStyle(style)
                    .setContentIntent(openChat(context))
                    .setAutoCancel(true)
                    .setCategory(NotificationCompat.CATEGORY_MESSAGE)
                    .setVisibility(Notification.VISIBILITY_PRIVATE)
                    .build()
            )
        } catch (e: Exception) {
            Log.w(TAG, "Could not show a chat message", e)
        }
    }

    /**
     * The chat's own short sound. As a notification sound it follows the
     * phone's silent mode and Do Not Disturb, and it never takes the audio
     * focus, so the music plays on underneath.
     */
    fun playSound(context: Context) {
        try {
            MediaPlayer.create(
                context,
                R.raw.connect_chat_message,
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_NOTIFICATION)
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
        Intent(context, MainActivity::class.java)
            .setAction(Intent.ACTION_VIEW)
            .setData(Uri.parse("looper://connect/chat"))
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
    )
}
