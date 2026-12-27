package com.looper.player

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.BitmapFactory
import android.util.Log
import androidx.core.app.NotificationCompat
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel

/**
 * An invite to listen together that arrives while the app isn't on screen.
 * Dart decides when it shows (connect_invite_notification.dart). The buttons
 * answer without opening the app; a tap opens it, where the invite is a sheet.
 */
object ConnectInviteNotification {
    private const val TAG = "ConnectInvite"
    private const val CHANNEL_ID = "looper_connect_invite"
    private const val NOTIFICATION_ID = 4102
    const val ACTION_ANSWER = "com.looper.player.action.ANSWER_CONNECT_INVITE"
    private const val EXTRA_ID = "inviteId"
    private const val EXTRA_ACCEPT = "accept"

    fun show(
        context: Context,
        id: String,
        from: String,
        text: String,
        accept: String,
        decline: String,
        photoPath: String?,
        timeoutMs: Long
    ) {
        val manager = context.getSystemService(NotificationManager::class.java)
        try {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL_ID, text, NotificationManager.IMPORTANCE_HIGH)
                    .apply { enableVibration(true) }
            )
            manager.notify(
                NOTIFICATION_ID,
                NotificationCompat.Builder(context, CHANNEL_ID)
                    .setSmallIcon(R.drawable.ic_notification_session)
                    .setContentTitle(from)
                    .setContentText(text)
                    .setLargeIcon(photoPath?.let { BitmapFactory.decodeFile(it) })
                    .setContentIntent(
                        PendingIntent.getActivity(
                            context,
                            0,
                            Intent(context, MainActivity::class.java).addFlags(
                                Intent.FLAG_ACTIVITY_NEW_TASK or
                                    Intent.FLAG_ACTIVITY_SINGLE_TOP
                            ),
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                        )
                    )
                    .addAction(0, decline, answerIntent(context, 3, id, false))
                    .addAction(0, accept, answerIntent(context, 4, id, true))
                    .setAutoCancel(true)
                    .setTimeoutAfter(timeoutMs)
                    .setPriority(NotificationCompat.PRIORITY_HIGH)
                    .setCategory(NotificationCompat.CATEGORY_SOCIAL)
                    .build()
            )
        } catch (e: Exception) {
            Log.w(TAG, "Could not show an invite", e)
        }
    }

    fun hide(context: Context) =
        context.getSystemService(NotificationManager::class.java).cancel(NOTIFICATION_ID)

    /** A tapped button, by way of ConnectService. */
    fun answer(context: Context, intent: Intent) {
        hide(context)
        // Not MainActivity's activeEngine: that is gone once Android removes
        // the Activity, while Dart runs on in the cached engine.
        val engine = FlutterEngineCache.getInstance().get("looper_cached_engine") ?: return
        MethodChannel(engine.dartExecutor.binaryMessenger, "com.looper.player/connect_link")
            .invokeMethod(
                "onInviteAnswer",
                mapOf(
                    "id" to intent.getStringExtra(EXTRA_ID),
                    "accept" to intent.getBooleanExtra(EXTRA_ACCEPT, false)
                )
            )
    }

    // Not a looper:// link: any web page could then accept an invite.
    private fun answerIntent(
        context: Context,
        requestCode: Int,
        id: String,
        accept: Boolean
    ): PendingIntent = PendingIntent.getService(
        context,
        requestCode,
        Intent(context, ConnectService::class.java)
            .setAction(ACTION_ANSWER)
            .putExtra(EXTRA_ID, id)
            .putExtra(EXTRA_ACCEPT, accept),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
    )
}
