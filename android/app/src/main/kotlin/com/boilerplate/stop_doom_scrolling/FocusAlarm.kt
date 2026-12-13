package com.boilerplate.stop_doom_scrolling

import android.Manifest
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build

class FocusAlarm : BroadcastReceiver() {
    companion object {
        fun schedule(context: Context) {
            val end = BlockRules(context).prefs.getLong("focusEnd", 0)
            val alarm = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
            val pending = PendingIntent.getBroadcast(
                context,
                1,
                Intent(context, FocusAlarm::class.java),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            alarm.cancel(pending)
            if (end > System.currentTimeMillis()) {
                try {
                    alarm.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, end, pending)
                } catch (_: SecurityException) {
                    // Alarm scheduling is best-effort if restricted by OEM battery policy.
                }
            }
        }
    }

    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.action
        if (action == Intent.ACTION_BOOT_COMPLETED ||
            action == Intent.ACTION_TIME_CHANGED ||
            action == Intent.ACTION_TIMEZONE_CHANGED ||
            action == Intent.ACTION_MY_PACKAGE_REPLACED
        ) {
            schedule(context)
            BloomWidget.updateAll(context)
            return
        }

        val end = BlockRules(context).prefs.getLong("focusEnd", 0)
        val now = System.currentTimeMillis()
        if (end > now + 5_000L) {
            schedule(context)
            return
        }

        BloomAccessibilityService.current?.recheck()
        BloomWidget.updateAll(context)
        if (end <= 0L) return

        if (Build.VERSION.SDK_INT >= 33 &&
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            return
        }

        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager ?: return
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel("focus", "Focus sessions", NotificationManager.IMPORTANCE_DEFAULT),
            )
            Notification.Builder(context, "focus")
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }

        val launch = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val notification = builder
            .setSmallIcon(android.R.drawable.ic_menu_recent_history)
            .setContentTitle("Room to bloom")
            .setContentText("Your focus session is complete. Open Unscroll to see your growth.")
            .setContentIntent(launch)
            .setAutoCancel(true)
            .build()
        try {
            manager.notify(1, notification)
        } catch (_: SecurityException) {
            /* Notifications are optional. */
        }
    }
}
