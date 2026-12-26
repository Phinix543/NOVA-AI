package com.example.nova_ai

import android.app.*
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Color
import android.graphics.PixelFormat
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.view.*
import android.widget.LinearLayout
import android.widget.TextView
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class AurevaIslandService : Service() {
    companion object {
        const val ACTION_SHOW = "com.example.nova_ai.SHOW_ISLAND"
        private const val CHANNEL = "nova_island"
        private const val ID = 731
    }

    private lateinit var wm: WindowManager
    private var island: LinearLayout? = null
    private var clock: TextView? = null
    private var battery: TextView? = null
    private val handler = Handler(Looper.getMainLooper())
    private val format = SimpleDateFormat("HH:mm", Locale.getDefault())

    private val ticker = object : Runnable {
        override fun run() {
            clock?.text = format.format(Date())
            battery?.text = batteryPercent()
            handler.postDelayed(this, 30_000)
        }
    }

    override fun onCreate() {
        super.onCreate()
        wm = getSystemService(WINDOW_SERVICE) as WindowManager
        if (Build.VERSION.SDK_INT >= 26) {
            (getSystemService(NOTIFICATION_SERVICE) as NotificationManager)
                .createNotificationChannel(
                    NotificationChannel(
                        CHANNEL,
                        "AUREVA Dynamic Island",
                        NotificationManager.IMPORTANCE_LOW
                    )
                )
        }
        val notification = if (Build.VERSION.SDK_INT >= 26) {
            Notification.Builder(this, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        startForeground(
            ID,
            notification
                .setContentTitle("AUREVA Dynamic Island")
                .setContentText("Panel AUREVA aktif")
                .setSmallIcon(android.R.drawable.ic_dialog_info)
                .setOngoing(true)
                .build()
        )
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (island == null) showIsland()
        return START_STICKY
    }

    private fun dp(value: Int) =
        (value * resources.displayMetrics.density).toInt()

    private fun batteryPercent(): String {
        val status = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
            ?: return "--%"
        val level = status.getIntExtra("level", -1)
        val scale = status.getIntExtra("scale", -1)
        if (level < 0 || scale <= 0) return "--%"
        return "${(level * 100 / scale)}%"
    }

    private fun showIsland() {
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(8), dp(4), dp(8), dp(4))
            background = android.graphics.drawable.GradientDrawable().apply {
                setColor(Color.rgb(7, 17, 20))
                cornerRadius = dp(20).toFloat()
                setStroke(dp(1), Color.rgb(0, 214, 143))
            }
        }

        val avatar = TextView(this).apply {
            text = "A"
            textSize = 12f
            setTextColor(Color.rgb(0, 217, 232))
            gravity = Gravity.CENTER
            setTypeface(typeface, 1)
            background = android.graphics.drawable.GradientDrawable().apply {
                shape = 1
                setColor(Color.rgb(18, 55, 51))
            }
        }
        root.addView(avatar, LinearLayout.LayoutParams(dp(21), dp(21)))
        root.addView(View(this), LinearLayout.LayoutParams(dp(5), 1))

        val info = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
        }
        val name = TextView(this).apply {
            text = "AUREVA"
            textSize = 9f
            setTextColor(Color.WHITE)
            setTypeface(typeface, 1)
        }
        val state = TextView(this).apply {
            text = "Assistant"
            textSize = 8f
            setTextColor(Color.LTGRAY)
        }
        info.addView(name)
        info.addView(state)
        root.addView(info)

        root.addView(View(this), LinearLayout.LayoutParams(0, 1, 1f))

        battery = TextView(this).apply {
            text = batteryPercent()
            textSize = 10f
            setTextColor(Color.rgb(0, 214, 143))
            setPadding(dp(3), 0, dp(2), 0)
        }
        root.addView(battery)

        clock = TextView(this).apply {
            text = format.format(Date())
            textSize = 12f
            setTextColor(Color.WHITE)
            setPadding(dp(2), 0, dp(1), 0)
        }
        root.addView(clock)

        var expanded = false
        root.setOnClickListener {
            expanded = !expanded
            state.text = if (expanded) "Siap membantu" else "Assistant"
            name.text = if (expanded) "AUREVA • ACTIVE" else "AUREVA"
            root.setPadding(
                dp(8),
                if (expanded) dp(9) else dp(4),
                dp(8),
                if (expanded) dp(9) else dp(4)
            )
            val windowParams = island?.layoutParams as? WindowManager.LayoutParams
            windowParams?.width = dp(if (expanded) 260 else 196)
            windowParams?.let { wm.updateViewLayout(root, it) }
        }

        root.setOnTouchListener(object : View.OnTouchListener {
            private var startX = 0
            private var startY = 0
            private var touchX = 0f
            private var touchY = 0f
            private var moved = false

            override fun onTouch(view: View, event: MotionEvent): Boolean {
                val params = island?.layoutParams as? WindowManager.LayoutParams
                    ?: return false
                when (event.action) {
                    MotionEvent.ACTION_DOWN -> {
                        startX = params.x
                        startY = params.y
                        touchX = event.rawX
                        touchY = event.rawY
                        moved = false
                        return true
                    }
                    MotionEvent.ACTION_MOVE -> {
                        val dx = (event.rawX - touchX).toInt()
                        val dy = (event.rawY - touchY).toInt()
                        if (kotlin.math.abs(dx) + kotlin.math.abs(dy) > dp(5)) {
                            moved = true
                        }
                        params.x = startX - dx
                        params.y = startY + dy
                        wm.updateViewLayout(view, params)
                        return true
                    }
                    MotionEvent.ACTION_UP -> {
                        if (!moved) view.performClick()
                        return true
                    }
                }
                return false
            }
        })

        @Suppress("DEPRECATION")
        val type = if (Build.VERSION.SDK_INT >= 26) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            WindowManager.LayoutParams.TYPE_PHONE
        }
        val params = WindowManager.LayoutParams(
            dp(196),
            WindowManager.LayoutParams.WRAP_CONTENT,
            type,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.CENTER_HORIZONTAL
            y = dp(24)
        }

        island = root
        wm.addView(root, params)
        handler.post(ticker)
    }

    override fun onDestroy() {
        handler.removeCallbacks(ticker)
        island?.let { wm.removeView(it) }
        island = null
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
