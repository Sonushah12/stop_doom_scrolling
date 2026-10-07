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
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, BloomWidget::class.java))
            update(context,manager,ids)
        }
        private fun update(context: Context, manager: AppWidgetManager, ids: IntArray) {
            val rules = BlockRules(context)
            val health = rules.prefs.getInt("health",100)
            val end = rules.prefs.getLong("focusEnd",0)
            ids.forEach { id ->
                val views = RemoteViews(context.packageName,R.layout.bloom_widget)
                views.setTextViewText(R.id.widget_title, rules.prefs.getString("creatureName","Bloom"))
                views.setTextViewText(R.id.widget_score,"$health / 100 · growing together")
                views.setTextViewText(R.id.widget_focus,if (end > System.currentTimeMillis()) "Focus · ${((end-System.currentTimeMillis())/60_000)+1} min left" else "${rules.prefs.getInt("focusMinutes",0)} mindful minutes today")
                views.setOnClickPendingIntent(R.id.widget_root,PendingIntent.getActivity(context,0,Intent(context,MainActivity::class.java),PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE))
                manager.updateAppWidget(id,views)
            }
        }
    }
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) = update(context,manager,ids)
}
