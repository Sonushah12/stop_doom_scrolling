package com.boilerplate.stop_doom_scrolling

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build

class FocusAlarm : BroadcastReceiver() {
    companion object {
        fun schedule(context: Context) {
            val end = BlockRules(context).prefs.getLong("focusEnd",0)
            val alarm = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val pending = PendingIntent.getBroadcast(context, 1, Intent(context, FocusAlarm::class.java), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            alarm.cancel(pending)
            if (end > System.currentTimeMillis()) alarm.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, end, pending)
        }
    }
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action == Intent.ACTION_BOOT_COMPLETED || intent?.action == Intent.ACTION_TIME_CHANGED || intent?.action == Intent.ACTION_TIMEZONE_CHANGED) {
            schedule(context); BloomWidget.updateAll(context); return
        }
        BloomAccessibilityService.current?.recheck(); BloomWidget.updateAll(context)
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.createNotificationChannel(NotificationChannel("focus", "Focus sessions", NotificationManager.IMPORTANCE_DEFAULT))
        val launch = PendingIntent.getActivity(context,0,Intent(context,MainActivity::class.java),PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val notification = Notification.Builder(context,"focus").setSmallIcon(android.R.drawable.ic_menu_recent_history)
            .setContentTitle("Room to bloom").setContentText("Your focus session is complete. Open BrainBloom to see your growth.")
            .setContentIntent(launch).setAutoCancel(true).build()
        try { manager.notify(1,notification) } catch (_: SecurityException) { /* Notifications are optional. */ }
    }
}
