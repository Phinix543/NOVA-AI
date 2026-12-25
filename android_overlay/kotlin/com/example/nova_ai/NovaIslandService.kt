package com.example.nova_ai
import android.app.*
import android.content.Intent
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
 companion object { const val ACTION_SHOW="com.example.nova_ai.SHOW_ISLAND"; private const val CHANNEL="nova_island"; private const val ID=731 }
 private lateinit var wm: WindowManager
 private var island: LinearLayout?=null
 private var clock: TextView?=null
 private val handler=Handler(Looper.getMainLooper())
 private val format=SimpleDateFormat("HH:mm", Locale.getDefault())
 private val ticker=object:Runnable { override fun run(){ clock?.text=format.format(Date()); handler.postDelayed(this,1000) } }
 override fun onCreate() {
  super.onCreate(); wm=getSystemService(WINDOW_SERVICE) as WindowManager
  if(Build.VERSION.SDK_INT>=26) (getSystemService(NOTIFICATION_SERVICE) as NotificationManager).createNotificationChannel(NotificationChannel(CHANNEL,"AUREVA Dynamic Island",NotificationManager.IMPORTANCE_LOW))
  val n=if(Build.VERSION.SDK_INT>=26) Notification.Builder(this,CHANNEL) else Notification.Builder(this)
  startForeground(ID,n.setContentTitle("AUREVA Dynamic Island").setContentText("Panel AUREVA aktif").setSmallIcon(android.R.drawable.ic_dialog_info).setOngoing(true).build())
 }
 override fun onStartCommand(intent:Intent?,flags:Int,startId:Int):Int { if(island==null) showIsland(); return START_STICKY }
 private fun dp(v:Int)=(v*resources.displayMetrics.density).toInt()
 private fun showIsland(){
  val root=LinearLayout(this).apply { orientation=LinearLayout.HORIZONTAL; gravity=Gravity.CENTER_VERTICAL; setPadding(dp(11),dp(7),dp(11),dp(7)); background=android.graphics.drawable.GradientDrawable().apply { setColor(Color.rgb(7,17,20)); cornerRadius=dp(26).toFloat(); setStroke(dp(1),Color.rgb(0,214,143)) } }
  val avatar=TextView(this).apply { text="A"; textSize=17f; setTextColor(Color.rgb(0,217,232)); gravity=Gravity.CENTER; setTypeface(typeface,1); background=android.graphics.drawable.GradientDrawable().apply { shape=1; setColor(Color.rgb(18,55,51)) } }
  root.addView(avatar,LinearLayout.LayoutParams(dp(31),dp(31)))
  val gap=View(this); root.addView(gap,LinearLayout.LayoutParams(dp(7),1))
  val info=LinearLayout(this).apply { orientation=LinearLayout.VERTICAL }
  val name=TextView(this).apply { text="AUREVA"; textSize=9f; setTextColor(Color.WHITE); setTypeface(typeface,1) }
  val state=TextView(this).apply { text="Assistant"; textSize=8f; setTextColor(Color.LTGRAY) }
  info.addView(name); info.addView(state); root.addView(info)
  val spacer=View(this); root.addView(spacer,LinearLayout.LayoutParams(0,1,1f))
  root.addView(TextView(this).apply { text="▰"; textSize=13f; setTextColor(Color.rgb(0,214,143)) })
  clock=TextView(this).apply { textSize=12f; setTextColor(Color.WHITE); setPadding(dp(7),0,dp(1),0) }; root.addView(clock)
  var expanded=false
  root.setOnClickListener { expanded=!expanded; state.text=if(expanded) "AUREVA siap membantu" else "Assistant"; name.text=if(expanded) "AUREVA • ACTIVE" else "AUREVA" }
  root.setOnTouchListener(object:View.OnTouchListener {
   var sx=0; var sy=0; var tx=0f; var ty=0f; var moved=false
   override fun onTouch(v:View,e:MotionEvent):Boolean {
    val p=island?.layoutParams as? WindowManager.LayoutParams ?: return false
    when(e.action){
     MotionEvent.ACTION_DOWN->{sx=p.x;sy=p.y;tx=e.rawX;ty=e.rawY;moved=false;return true}
     MotionEvent.ACTION_MOVE->{val dx=(e.rawX-tx).toInt();val dy=(e.rawY-ty).toInt();if(kotlin.math.abs(dx)+kotlin.math.abs(dy)>dp(5))moved=true;p.x=sx-dx;p.y=sy+dy;wm.updateViewLayout(v,p);return true}
     MotionEvent.ACTION_UP->{if(!moved)v.performClick();return true}
    };return false
   }
  })
  @Suppress("DEPRECATION") val type=if(Build.VERSION.SDK_INT>=26) WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY else WindowManager.LayoutParams.TYPE_PHONE
  val params=WindowManager.LayoutParams(WindowManager.LayoutParams.WRAP_CONTENT,WindowManager.LayoutParams.WRAP_CONTENT,type,WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,PixelFormat.TRANSLUCENT).apply { gravity=Gravity.TOP or Gravity.CENTER_HORIZONTAL; y=dp(24) }
  island=root;wm.addView(root,params);handler.post(ticker)
 }
 override fun onDestroy(){handler.removeCallbacks(ticker);island?.let{wm.removeView(it)};island=null;super.onDestroy()}
 override fun onBind(intent:Intent?):IBinder?=null
}