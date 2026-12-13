package com.boilerplate.stop_doom_scrolling

import android.app.Activity
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle

/** Launcher entry for one name/icon preset; it only forwards to the Flutter activity. */
open class IconUnscroll : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        startActivity(
            Intent(this, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
            },
        )
        finish()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            overrideActivityTransition(OVERRIDE_TRANSITION_OPEN, 0, 0)
            overrideActivityTransition(OVERRIDE_TRANSITION_CLOSE, 0, 0)
        } else {
            @Suppress("DEPRECATION")
            overridePendingTransition(0, 0)
        }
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
            val chosenComponent = ComponentName(context, chosen)
            val chosenState = pm.getComponentEnabledSetting(chosenComponent)
            val alreadyEnabled = chosenState == PackageManager.COMPONENT_ENABLED_STATE_ENABLED ||
                (chosen == IconUnscroll::class.java && chosenState == PackageManager.COMPONENT_ENABLED_STATE_DEFAULT)
            // Enable the new entry first so the app never has zero launcher icons.
            if (!alreadyEnabled) {
                pm.setComponentEnabledSetting(
                    chosenComponent,
                    PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
                    PackageManager.DONT_KILL_APP,
                )
            }
            entries.values.filter { it != chosen }.forEach {
                val component = ComponentName(context, it)
                val state = pm.getComponentEnabledSetting(component)
                val alreadyDisabled = state == PackageManager.COMPONENT_ENABLED_STATE_DISABLED ||
                    (it != IconUnscroll::class.java && state == PackageManager.COMPONENT_ENABLED_STATE_DEFAULT)
                if (!alreadyDisabled) {
                    pm.setComponentEnabledSetting(
                        component,
                        PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                        PackageManager.DONT_KILL_APP,
                    )
                }
            }
        }
    }
}

class IconStillpoint : IconUnscroll()
class IconBrainBloom : IconUnscroll()
