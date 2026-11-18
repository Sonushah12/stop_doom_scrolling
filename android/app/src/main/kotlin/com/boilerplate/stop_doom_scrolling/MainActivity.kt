package com.boilerplate.stop_doom_scrolling

import android.Manifest
import android.app.AlarmManager
import android.app.AppOpsManager
import android.app.PendingIntent
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Notification
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import java.util.Calendar
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val worker = Executors.newSingleThreadExecutor()
    private val rules by lazy { BlockRules(this) }
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "brainbloom/screen_time").setMethodCallHandler { call, result ->
            when (call.method) {
                "access" -> result.success(mapOf("platform" to "android", "usage" to usageAllowed(), "blocking" to accessibilityAllowed()))
                "permission" -> {
                    when (call.arguments as? String) {
                        "usage" -> startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
                        "blocking" -> startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
                        "battery" -> startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
                        "notifications" -> if (Build.VERSION.SDK_INT >= 33) requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 42)
                    }
                    result.success(null)
                }
                "apps" -> background(result) { installedApps() }
                "usage" -> background(result) { usage((call.argument<List<String>>("packages") ?: emptyList()).toSet()) }
                "configure" -> {
                    try {
                        val data = call.arguments as Map<*, *>
                        rules.prefs.edit()
                            .putStringSet("blockedApps", (data["blockedApps"] as? List<*>)?.filterIsInstance<String>()?.toSet() ?: emptySet())
                            .putString("schedules", JSONArray(data["schedules"] as? List<*> ?: emptyList<Any>()).toString())
                            .putLong("focusEnd", (data["focusEnd"] as? Number)?.toLong() ?: 0)
                            .putBoolean("mindfulMode", data["mindfulMode"] == true)
                            .putBoolean("strict", data["strict"] == true)
                            .putString("creatureName", data["creatureName"] as? String ?: "Bloom")
                            .putInt("health", (data["health"] as? Number)?.toInt() ?: 100)
                            .putInt("focusMinutes", (data["focusMinutes"] as? Number)?.toInt() ?: 0).commit()
                        FocusAlarm.schedule(this)
                        BloomWidget.updateAll(this)
                        BloomAccessibilityService.current?.recheck()
                        result.success(null)
                    } catch (e: Exception) { result.error("save_failed", e.message, null) }
                }
                "appIcon" -> {
                    try { IconUnscroll.select(this, call.arguments as? String ?: "unscroll"); result.success(null) }
                    catch (e: Exception) { result.error("save_failed", e.message, null) }
                }
                "completeBreak" -> { rules.increment("breaks"); BloomWidget.updateAll(this); result.success(null) }
                "reset" -> {
                    rules.prefs.edit().clear().commit(); FocusAlarm.schedule(this); IconUnscroll.select(this, "unscroll")
                    BloomAccessibilityService.current?.recheck(); BloomWidget.updateAll(this); result.success(null)
                }
                "share" -> {
                    startActivity(Intent.createChooser(Intent(Intent.ACTION_SEND).apply {
                        type = "text/plain"; putExtra(Intent.EXTRA_TEXT, call.arguments as String)
                    }, "Share from Unscroll")); result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }
    private fun background(result: MethodChannel.Result, block: () -> Any) {
        worker.execute {
            try { val data = block(); runOnUiThread { result.success(data) } }
            catch (e: Exception) { runOnUiThread { result.error("device_error", e.message, null) } }
        }
    }
    private fun usageAllowed(): Boolean {
        val manager = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        return manager.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, android.os.Process.myUid(), packageName) == AppOpsManager.MODE_ALLOWED
    }
    private fun accessibilityAllowed(): Boolean {
        val services = Settings.Secure.getString(contentResolver, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES) ?: ""
        return services.split(':').any { ComponentName.unflattenFromString(it) == ComponentName(this, BloomAccessibilityService::class.java) }
    }
    private fun installedApps(): List<Map<String, String>> {
        val homePackages = packageManager.queryIntentActivities(Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME), 0).map { it.activityInfo.packageName }.toSet()
        val dialers = packageManager.queryIntentActivities(Intent(Intent.ACTION_DIAL, Uri.parse("tel:")), 0).map { it.activityInfo.packageName }.toSet()
        val protected = homePackages + dialers + setOf(packageName, "com.android.settings", "com.android.dialer", "com.google.android.dialer", "com.android.contacts", "com.android.phone", "com.android.permissioncontroller", "com.google.android.permissioncontroller", "com.coloros.safecenter", "com.oppo.safe", "com.android.packageinstaller")
        return packageManager.queryIntentActivities(Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER), 0)
            .filter { it.activityInfo.packageName !in protected && !it.activityInfo.packageName.contains("emergency") }
            .distinctBy { it.activityInfo.packageName }
            .map { mapOf("packageName" to it.activityInfo.packageName, "name" to it.loadLabel(packageManager).toString()) }
            .sortedBy { it["name"]?.lowercase() }
    }
    private fun usage(selected: Set<String>): Map<String, Any> {
        val now = System.currentTimeMillis()
        val start = Calendar.getInstance().apply { set(Calendar.HOUR_OF_DAY, 0); set(Calendar.MINUTE, 0); set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0); add(Calendar.DAY_OF_YEAR, -6) }.timeInMillis
        val days = linkedMapOf<Long, Long>()
        val calendar = Calendar.getInstance().apply { timeInMillis = start }
        repeat(7) { days[calendar.timeInMillis] = 0; calendar.add(Calendar.DAY_OF_YEAR, 1) }
        val today = days.keys.last()
        val totals = mutableMapOf<String, Long>()
        var selectedToday = 0L
        fun interval(pkg: String?, from: Long, to: Long) {
            if (pkg == null || to <= from) return
            var cursor = maxOf(from, start)
            while (cursor < to) {
                val c = Calendar.getInstance().apply { timeInMillis = cursor; set(Calendar.HOUR_OF_DAY, 0); set(Calendar.MINUTE, 0); set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0) }
                val day = c.timeInMillis; c.add(Calendar.DAY_OF_YEAR, 1)
                val end = minOf(to, c.timeInMillis)
                val elapsed = end - cursor
                if (day == today && pkg != packageName) {
                    totals[pkg] = (totals[pkg] ?: 0) + elapsed
                    if (pkg in selected) selectedToday += elapsed
                }
                if (pkg in selected && day in days) days[day] = (days[day] ?: 0) + elapsed
                cursor = end
            }
        }
        if (usageAllowed()) {
            val manager = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
            // One chronological pass, O(events + day splits), rather than querying each app.
            val events = manager.queryEvents(start - 86_400_000, now)
            val event = UsageEvents.Event()
            var foreground: String? = null; var began = start
            while (events.hasNextEvent()) {
                events.getNextEvent(event)
                when (event.eventType) {
                    UsageEvents.Event.ACTIVITY_RESUMED -> if (foreground != event.packageName) {
                        interval(foreground, began, event.timeStamp); foreground = event.packageName; began = event.timeStamp
                    }
                    UsageEvents.Event.ACTIVITY_PAUSED -> if (foreground == event.packageName) {
                        interval(foreground, began, event.timeStamp); foreground = null
                    }
                    UsageEvents.Event.SCREEN_NON_INTERACTIVE -> { interval(foreground, began, event.timeStamp); foreground = null }
                }
            }
            interval(foreground, began, now)
        }
        val apps = totals.entries.sortedByDescending { it.value }.take(10).map { entry ->
            val name = try { packageManager.getApplicationLabel(packageManager.getApplicationInfo(entry.key, 0)).toString() } catch (_: PackageManager.NameNotFoundException) { entry.key }
            mapOf("packageName" to entry.key, "name" to name, "milliseconds" to entry.value)
        }
        return mapOf("selectedMilliseconds" to selectedToday, "totalMilliseconds" to totals.values.sum(), "apps" to apps,
            "days" to days.map { mapOf("date" to it.key, "milliseconds" to it.value) },
            "passes" to rules.count("passes"), "breaks" to rules.count("breaks"), "intercepted" to rules.count("intercepted"))
    }
    override fun onDestroy() { worker.shutdown(); super.onDestroy() }
}
