package com.looper.player

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.net.wifi.WifiManager
import android.os.IBinder
import android.os.PowerManager
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat

/**
 * Looper Connect's small notification: which devices are linked. As a
 * foreground service it also keeps the link alive with the screen off, when
 * this phone plays nothing itself and Android would otherwise freeze the app.
 * Dart decides when it shows (connect_status_notification.dart).
 */
class ConnectService : Service() {
    companion object {
        private const val TAG = "ConnectService"
        private const val CHANNEL_ID = "looper_connect"
        private const val NOTIFICATION_ID = 4100
        private const val ACTION_HIDE = "com.looper.player.action.HIDE_CONNECT"
        private const val EXTRA_TEXT = "text"
        private const val EXTRA_LINKED = "linked"
        private const val ACTION_PLAY_HERE = "com.looper.player.ACTION_PLAY_HERE"
        private const val EXTRA_PLAY_HERE = "playHere"

        /** False when Android refuses a start from the background. */
        fun show(
            context: Context,
            text: String,
            linked: Boolean,
            playHere: String?
        ): Boolean = try {
            ContextCompat.startForegroundService(
                context,
                Intent(context, ConnectService::class.java)
                    .putExtra(EXTRA_TEXT, text)
                    .putExtra(EXTRA_LINKED, linked)
                    .putExtra(EXTRA_PLAY_HERE, playHere)
            )
            true
        } catch (e: Exception) {
            Log.w(TAG, "Could not start", e)
            false
        }

        fun hide(context: Context) {
            // Not stopService(): stopping before a start just sent has reached
            // startForeground() crashes the app. This waits its turn.
            try {
                context.startService(
                    Intent(context, ConnectService::class.java).setAction(ACTION_HIDE)
                )
            } catch (e: Exception) {
                Log.w(TAG, "Not running, nothing to hide", e)
            }
        }
    }

    private var cpuLock: PowerManager.WakeLock? = null
    private var wifiLock: WifiManager.WifiLock? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent == null || intent.action == ACTION_HIDE) {
            stopSelf()
            return START_NOT_STICKY
        }
        if (intent.action == ACTION_PLAY_HERE) {
            MainActivity.sendWidgetAction(this, ACTION_PLAY_HERE)
            return START_NOT_STICKY
        }
        if (intent.action == ConnectInviteNotification.ACTION_ANSWER) {
            ConnectInviteNotification.answer(this, intent)
            return START_NOT_STICKY
        }
        if (intent.action == ConnectChatNotification.ACTION_REPLY ||
            intent.action == ConnectChatNotification.ACTION_READ
        ) {
            ConnectChatNotification.onAction(this, intent)
            return START_NOT_STICKY
        }
        val text = intent.getStringExtra(EXTRA_TEXT) ?: ""
        try {
            startForeground(
                NOTIFICATION_ID,
                notification(text, intent.getStringExtra(EXTRA_PLAY_HERE)),
                ServiceInfo.FOREGROUND_SERVICE_TYPE_CONNECTED_DEVICE
            )
        } catch (e: Exception) {
            Log.w(TAG, "Could not enter the foreground", e)
            stopSelf()
            return START_NOT_STICKY
        }
        // Only while a device is linked or was a moment ago: waiting for one
        // can take days and must not drain the battery.
        if (intent.getBooleanExtra(EXTRA_LINKED, false)) holdLocks() else releaseLocks()
        return START_NOT_STICKY
    }

    private fun notification(text: String, playHere: String?) =
        NotificationCompat.Builder(this, CHANNEL_ID).also {
            getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    "Looper Connect",
                    NotificationManager.IMPORTANCE_LOW
                ).apply { setShowBadge(false) }
            )
        }
            .setSmallIcon(R.drawable.ic_notification_session)
            .setContentTitle("Looper Connect")
            .setContentText(text)
            .apply {
                // The way back in after a pause: Android may have removed the
                // media notification by then, this one stays.
                if (playHere != null) addAction(
                    R.drawable.ic_play,
                    playHere,
                    PendingIntent.getService(
                        this@ConnectService,
                        1,
                        Intent(this@ConnectService, ConnectService::class.java)
                            .setAction(ACTION_PLAY_HERE),
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                    )
                )
            }
            .setContentIntent(
                PendingIntent.getActivity(
                    this,
                    0,
                    Intent(this, MainActivity::class.java)
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
            )
            .setOngoing(true)
            .setSilent(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE)
            .build()

    // No timeout: held for as long as a device is linked, by design, and
    // released by hide(), by "waiting" and by onDestroy.
    @android.annotation.SuppressLint("WakelockTimeout")
    @Suppress("DEPRECATION") // The replacement mode only works with the screen on.
    private fun holdLocks() {
        try {
            val cpu = cpuLock ?: getSystemService(PowerManager::class.java)
                .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "Looper:Connect")
                .also {
                    it.setReferenceCounted(false)
                    cpuLock = it
                }
            if (!cpu.isHeld) cpu.acquire()
            val wifi = wifiLock ?: applicationContext.getSystemService(WifiManager::class.java)
                .createWifiLock(WifiManager.WIFI_MODE_FULL_HIGH_PERF, "Looper:Connect")
                .also {
                    it.setReferenceCounted(false)
                    wifiLock = it
                }
            if (!wifi.isHeld) wifi.acquire()
        } catch (e: Exception) {
            Log.w(TAG, "Could not keep the phone awake", e)
        }
    }

    private fun releaseLocks() {
        try {
            cpuLock?.let { if (it.isHeld) it.release() }
            wifiLock?.let { if (it.isHeld) it.release() }
        } catch (e: Exception) {
            Log.w(TAG, "Could not release the locks", e)
        }
    }

    override fun onDestroy() {
        releaseLocks()
        super.onDestroy()
    }
}
