package com.boilerplate.stop_doom_scrolling

import android.app.Activity
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Bundle

/** Launcher entry for one name/icon preset; it only forwards to the Flutter activity. */
open class IconUnscroll : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        startActivity(Intent(this, MainActivity::class.java))
        finish()
    }

    companion object {
        private val entries = mapOf(
            "unscroll" to IconUnscroll::class.java,
            "stillpoint" to IconStillpoint::class.java,
            "brainbloom" to IconBrainBloom::class.java,
        )

        /** Enables exactly one launcher entry. Unknown ids fall back to the default. */
        fun select(context: Context, id: String) {
            val chosen = entries[id] ?: IconUnscroll::class.java
            val pm = context.packageManager
            // Enable the new entry first so the app never has zero launcher icons.
            pm.setComponentEnabledSetting(ComponentName(context, chosen), PackageManager.COMPONENT_ENABLED_STATE_ENABLED, PackageManager.DONT_KILL_APP)
            entries.values.filter { it != chosen }.forEach {
                pm.setComponentEnabledSetting(ComponentName(context, it), PackageManager.COMPONENT_ENABLED_STATE_DISABLED, PackageManager.DONT_KILL_APP)
            }
        }
    }
}

class IconStillpoint : IconUnscroll()
class IconBrainBloom : IconUnscroll()
