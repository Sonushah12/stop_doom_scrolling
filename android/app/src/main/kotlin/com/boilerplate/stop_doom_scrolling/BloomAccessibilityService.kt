package com.boilerplate.stop_doom_scrolling

import android.accessibilityservice.AccessibilityService
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.CountDownTimer
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.Gravity
import android.view.KeyEvent
import android.view.View
import android.view.WindowInsets
import android.view.WindowManager
import android.view.accessibility.AccessibilityEvent
import android.widget.Button
import android.widget.EditText
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

class BloomAccessibilityService : AccessibilityService() {
    companion object { var current: BloomAccessibilityService? = null; private set }
    private val rules by lazy { BlockRules(this) }
    private val handler = Handler(Looper.getMainLooper())
    private var foreground = ""
    private var overlay: View? = null
    private var timer: CountDownTimer? = null
    private val recheckTask = object : Runnable {
        override fun run() { recheck() }
    }

    override fun onServiceConnected() { current = this }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event?.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) return
        val pkg = event.packageName?.toString() ?: return
        // Ignore system permission panels and our own overlay events.
        if (pkg == packageName && overlay != null && event.className?.toString() != MainActivity::class.java.name) return
        // Ignore active keyboard windows while unlocked so the 15s pass-expiry recheck stays active.
        if (overlay == null && isActiveImePackage(pkg)) return
        if (pkg == foreground) return
        foreground = pkg
        recheck()
    }

    private fun isActiveImePackage(pkg: String): Boolean {
        val ime = Settings.Secure.getString(contentResolver, Settings.Secure.DEFAULT_INPUT_METHOD) ?: return false
        return ComponentName.unflattenFromString(ime)?.packageName == pkg
    }

    fun recheck() {
        handler.removeCallbacks(recheckTask)
        if (rules.shouldBlock(foreground)) { if (overlay == null) showShield() }
        else hideShield()
        // Wake only while a selected app is foreground, for schedule/pass boundaries.
        if (foreground in rules.packages) handler.postDelayed(recheckTask, 15_000)
    }

    override fun onInterrupt() { hideShield() }

    override fun onUnbind(intent: Intent?): Boolean {
        current = null
        handler.removeCallbacksAndMessages(null)
        hideShield()
        return super.onUnbind(intent)
    }

    override fun onDestroy() {
        current = null
        handler.removeCallbacksAndMessages(null)
        hideShield()
        super.onDestroy()
    }

    private fun hideShield() {
        timer?.cancel()
        timer = null
        overlay?.let {
            try {
                (getSystemService(Context.WINDOW_SERVICE) as WindowManager).removeView(it)
            } catch (_: IllegalArgumentException) {
            }
        }
        overlay = null
    }

    private fun showShield() {
        val pkg = foreground
        val attempts = rules.count("intercepted") + 1
        val strict = rules.prefs.getBoolean("strict", false)
        val name = rules.creatureName()
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(dp(28), dp(44), dp(28), dp(32))
            setBackgroundColor(Color.rgb(5, 5, 5))
        }
        val scroll = ScrollView(this).apply {
            isFillViewport = true
            fitsSystemWindows = true
            setBackgroundColor(Color.rgb(5, 5, 5))
            addView(root)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            scroll.setOnApplyWindowInsetsListener { view, insets ->
                val bars = insets.getInsets(
                    WindowInsets.Type.systemBars() or WindowInsets.Type.ime() or WindowInsets.Type.displayCutout()
                )
                view.setPadding(bars.left, bars.top, bars.right, bars.bottom)
                insets
            }
        } else {
            @Suppress("DEPRECATION")
            scroll.setOnApplyWindowInsetsListener { view, insets ->
                @Suppress("DEPRECATION")
                view.setPadding(
                    insets.systemWindowInsetLeft,
                    insets.systemWindowInsetTop,
                    insets.systemWindowInsetRight,
                    insets.systemWindowInsetBottom,
                )
                insets
            }
        }

        fun label(text: String, size: Float = 17f, color: Int = Color.rgb(242, 242, 242)) = TextView(this).apply {
            this.text = text
            textSize = size
            setTextColor(color)
            gravity = Gravity.CENTER
            setPadding(0, dp(10), 0, dp(10))
            root.addView(this, LinearLayout.LayoutParams(-1, -2))
        }

        fun button(text: String, primary: Boolean = false, action: () -> Unit) = Button(this).apply {
            this.text = text
            isAllCaps = false
            textSize = 16f
            minHeight = dp(56)
            setTextColor(if (primary) Color.rgb(10, 10, 10) else Color.rgb(242, 242, 242))
            background = GradientDrawable().apply {
                cornerRadius = dp(999).toFloat()
                setColor(if (primary) Color.rgb(242, 242, 242) else Color.rgb(5, 5, 5))
                if (!primary) setStroke(dp(1), Color.rgb(48, 48, 48))
            }
            root.addView(this, LinearLayout.LayoutParams(-1, -2).apply { topMargin = dp(12) })
            setOnClickListener { action() }
        }

        label("U N S C R O L L", 13f, Color.rgb(138, 141, 145))
        root.addView(
            ImageView(this).apply {
                setImageResource(R.drawable.bloom_icon)
                contentDescription = "$name is taking a mindful pause"
            },
            LinearLayout.LayoutParams(dp(104), dp(104)).apply { gravity = Gravity.CENTER_HORIZONTAL },
        )
        label("A little pause.\nA better choice.", 32f).setTypeface(null, Typeface.BOLD)
        label("$name is saving a little room for your real life. Take a breath before opening this app.")
        var allowBreakReward = false
        val breathing = label("Breathe in … breathe out", 21f, Color.rgb(63, 214, 198))
        button("Back to my day", true) {
            performGlobalAction(GLOBAL_ACTION_HOME)
            hideShield()
            if (allowBreakReward) rules.increment("breaks")
            BloomWidget.updateAll(this@BloomAccessibilityService)
        }
        val message = label(
            if (strict) "Strict mode is on. You can still unlock in an emergency."
            else "When the pause ends, choose what you came here to do.",
            14f,
            Color.rgb(166, 169, 173),
        )
        val allow = button("Pause · 10 seconds") {}
        allow.isEnabled = false
        val intention = EditText(this).apply {
            hint = "Type: I choose to be intentional"
            setTextColor(Color.WHITE)
            setHintTextColor(Color.rgb(138, 141, 145))
            textSize = 16f
            visibility = View.GONE
            root.addView(this, LinearLayout.LayoutParams(-1, -2))
        }

        scroll.isFocusableInTouchMode = true
        scroll.setOnKeyListener { _, keyCode, event ->
            if (keyCode == KeyEvent.KEYCODE_BACK && event.action == KeyEvent.ACTION_UP && !event.isCanceled) {
                performGlobalAction(GLOBAL_ACTION_HOME)
                hideShield()
                if (allowBreakReward) rules.increment("breaks")
                BloomWidget.updateAll(this@BloomAccessibilityService)
                true
            } else {
                false
            }
        }

        timer?.cancel()
        timer = object : CountDownTimer(10_000, 1000) {
            override fun onTick(left: Long) {
                if (overlay == null) return
                allow.text = "Pause · ${left / 1000 + 1} seconds"
                breathing.text = if ((left / 1000) % 6 < 3) "Breathe in gently" else "Let it go slowly"
            }

            override fun onFinish() {
                if (overlay == null) return
                allowBreakReward = true
                allow.isEnabled = true
                allow.text = if (strict) "Emergency · unlock for 5 minutes" else "I have a purpose · 5-minute pass"
                allow.setOnClickListener {
                    if (!strict && attempts >= 3 && intention.visibility != View.VISIBLE) {
                        intention.visibility = View.VISIBLE
                        message.text = "A little more intention. Type the sentence, or choose the breathing alternative below."
                        var breathBtn: Button? = null
                        breathBtn = button("Take a 30-second breathing pause") {
                            breathBtn?.isEnabled = false
                            allow.isEnabled = false
                            timer?.cancel()
                            timer = object : CountDownTimer(30_000, 1000) {
                                override fun onTick(left: Long) {
                                    if (overlay == null) return
                                    allow.text = "Breathe · ${left / 1000 + 1}s"
                                }

                                override fun onFinish() {
                                    if (overlay == null) return
                                    rules.pass(pkg)
                                    hideShield()
                                    BloomWidget.updateAll(this@BloomAccessibilityService)
                                }
                            }.start()
                        }
                    } else if (!strict && attempts >= 3 && !intention.text.toString().trim().equals("I choose to be intentional", true)) {
                        intention.error = "Use the sentence above, or the breathing alternative."
                    } else if (!strict && attempts == 2 && allow.tag != true) {
                        message.text = "What do you need right now? Boredom is a cue to try something offline."
                        allow.text = "Message or post intentionally · 5 minutes"
                        allow.tag = true
                    } else {
                        rules.pass(pkg, strict)
                        hideShield()
                        BloomWidget.updateAll(this@BloomAccessibilityService)
                    }
                }
            }
        }

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.OPAQUE,
        ).apply {
            softInputMode = WindowManager.LayoutParams.SOFT_INPUT_ADJUST_RESIZE
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
            }
        }

        overlay = scroll
        try {
            (getSystemService(Context.WINDOW_SERVICE) as WindowManager).addView(scroll, params)
            scroll.requestFocus()
            rules.increment("intercepted")
            timer?.start()
        } catch (_: Exception) {
            overlay = null
            timer?.cancel()
            timer = null
        }
    }

    private fun dp(value: Int) = (value * resources.displayMetrics.density).toInt()
}
