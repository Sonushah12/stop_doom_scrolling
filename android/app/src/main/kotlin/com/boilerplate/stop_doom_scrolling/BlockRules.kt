package com.boilerplate.stop_doom_scrolling

import android.content.Context
import org.json.JSONArray
import java.util.Calendar

/** Shared by the event-driven service, activity and widget; no Flutter engine needed. */
class BlockRules(context: Context) {
    val prefs = context.getSharedPreferences("brainbloom", Context.MODE_PRIVATE)
    val packages: Set<String>
        get() = prefs.getStringSet("blockedApps", null)?.toSet() ?: emptySet()

    fun creatureName(): String =
        prefs.getString("creatureName", null)?.takeIf { it.isNotBlank() } ?: "Bloom"

    fun active(now: Long = System.currentTimeMillis()): Boolean {
        if (prefs.getBoolean("mindfulMode", false) || prefs.getLong("focusEnd", 0) > now) return true
        val calendar = Calendar.getInstance().apply { timeInMillis = now }
        val minute = calendar.get(Calendar.HOUR_OF_DAY) * 60 + calendar.get(Calendar.MINUTE)
        val day = ((calendar.get(Calendar.DAY_OF_WEEK) + 5) % 7) + 1
        val yesterday = if (day == 1) 7 else day - 1
        val raw = prefs.getString("schedules", "[]") ?: "[]"
        val schedules = try {
            JSONArray(raw)
        } catch (_: Exception) {
            return false
        }
        for (i in 0 until schedules.length()) {
            val rule = schedules.optJSONObject(i) ?: continue
            if (!rule.optBoolean("enabled", true)) continue
            val start = rule.optInt("startMinute", -1)
            val end = rule.optInt("endMinute", -1)
            if (start < 0 || end < 0 || start == end) continue
            val days = rule.optJSONArray("days") ?: continue
            fun has(d: Int) = (0 until days.length()).any { days.optInt(it, -1) == d }
            if (start < end && has(day) && minute >= start && minute < end) return true
            if (start > end && ((has(day) && minute >= start) || (has(yesterday) && minute < end))) return true
        }
        return false
    }

    fun shouldBlock(pkg: String, now: Long = System.currentTimeMillis()) =
        packages.contains(pkg) && active(now) &&
            prefs.getLong("pass_$pkg", 0) <= now && prefs.getLong("emergencyUntil", 0) <= now

    fun todayKey(): String {
        val c = Calendar.getInstance()
        return "${c.get(Calendar.YEAR)}-${c.get(Calendar.DAY_OF_YEAR)}"
    }

    fun count(key: String) = prefs.getInt("${todayKey()}_$key", 0)

    fun increment(key: String): Int {
        val value = count(key) + 1
        prefs.edit().putInt("${todayKey()}_$key", value).apply()
        return value
    }

    fun pass(pkg: String, emergency: Boolean = false) {
        val until = System.currentTimeMillis() + 5 * 60_000
        prefs.edit().putLong(if (emergency) "emergencyUntil" else "pass_$pkg", until).apply()
        increment("passes")
    }
}
