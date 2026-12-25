package com.looper.player

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/// Switches the home screen icon by enabling one <activity-alias> from
/// AndroidManifest.xml and disabling the rest.
class LauncherIcons(private val context: Context) {
    companion object {
        const val CHANNEL = "com.looper.music/launcher_icon"
        private const val DEFAULT = "default"

        // Never rename or remove one: see the manifest.
        private val aliases = mapOf(
            DEFAULT to "com.looper.player.LauncherDefault",
            "lime_peek" to "com.looper.player.LauncherLimePeek",
            "white_peek" to "com.looper.player.LauncherWhitePeek",
            "red_peek" to "com.looper.player.LauncherRedPeek",
            "dark_peek" to "com.looper.player.LauncherDarkPeek",
            "lime_headphones" to "com.looper.player.LauncherLimeHeadphones",
            "white_headphones" to "com.looper.player.LauncherWhiteHeadphones",
            "red_headphones" to "com.looper.player.LauncherRedHeadphones",
            "dark_headphones" to "com.looper.player.LauncherDarkHeadphones",
            "light_play" to "com.looper.player.LauncherLightPlay",
            "dark_play" to "com.looper.player.LauncherDarkPlay",
            "lime_play" to "com.looper.player.LauncherLimePlay",
            "red_play" to "com.looper.player.LauncherRedPlay",
            "classic_note" to "com.looper.player.LauncherClassicNote",
            "classic_vinyl" to "com.looper.player.LauncherClassicVinyl",
            "classic_dark" to "com.looper.player.LauncherClassicDark",
            "classic_white" to "com.looper.player.LauncherClassicWhite",
        )
    }

    fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val pm = context.packageManager
        fun component(cls: String) = ComponentName(context.packageName, cls)
        when (call.method) {
            "getIcon" -> {
                val active = aliases.entries.firstOrNull { (id, cls) ->
                    when (pm.getComponentEnabledSetting(component(cls))) {
                        PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
                        // Unset: the manifest default, only LauncherDefault.
                        PackageManager.COMPONENT_ENABLED_STATE_DEFAULT -> id == DEFAULT
                        else -> false
                    }
                }?.key ?: DEFAULT
                result.success(active)
            }
            "setIcon" -> {
                val target = aliases[call.argument<String>("id") ?: DEFAULT]
                if (target == null) {
                    result.error("INVALID_ICON", "Unknown icon", null)
                    return
                }
                try {
                    // Enable the new one first so there is always a launcher entry.
                    pm.setComponentEnabledSetting(
                        component(target),
                        PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
                        PackageManager.DONT_KILL_APP,
                    )
                    for (cls in aliases.values) {
                        if (cls == target) continue
                        pm.setComponentEnabledSetting(
                            component(cls),
                            PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                            PackageManager.DONT_KILL_APP,
                        )
                    }
                    result.success(null)
                } catch (e: Exception) {
                    result.error("SET_ICON_FAILED", e.message, null)
                }
            }
            else -> result.notImplemented()
        }
    }
}
