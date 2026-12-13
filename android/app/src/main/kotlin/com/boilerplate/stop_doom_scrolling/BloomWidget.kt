package com.boilerplate.stop_doom_scrolling

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class BloomWidget : AppWidgetProvider() {
    companion object {
        fun updateAll(context: Context) {
            try {
                val manager = AppWidgetManager.getInstance(context)
                val ids = manager.getAppWidgetIds(ComponentName(context, BloomWidget::class.java))
                update(context, manager, ids)
            } catch (_: Exception) {
                // Ignore transient launcher/widget service errors.
            }
        }

        private fun update(context: Context, manager: AppWidgetManager, ids: IntArray) {
            if (ids.isEmpty()) return
            val rules = BlockRules(context)
            val health = rules.prefs.getInt("health", 100)
            val end = rules.prefs.getLong("focusEnd", 0)
            val name = rules.creatureName()
            val focusMinutes = rules.prefs.getInt("focusMinutes", 0)
            val now = System.currentTimeMillis()
            val focusText = if (end > now) {
                "Focus · ${((end - now).coerceAtLeast(0L) / 60_000) + 1} min left"
            } else {
                "$focusMinutes mindful minutes today"
            }
            val launch = PendingIntent.getActivity(
                context,
                0,
                Intent(context, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                },
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            ids.forEach { id ->
                val views = RemoteViews(context.packageName, R.layout.bloom_widget)
                views.setTextViewText(R.id.widget_title, name)
                views.setTextViewText(R.id.widget_score, "$health / 100 · growing together")
                views.setTextViewText(R.id.widget_focus, focusText)
                views.setOnClickPendingIntent(R.id.widget_root, launch)
                manager.updateAppWidget(id, views)
            }
        }
    }

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) =
        update(context, manager, ids)
}
