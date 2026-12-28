package com.example.nova_ai
import android.content.Intent
import android.content.ComponentName
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
class MainActivity : FlutterActivity() {
 override fun configureFlutterEngine(engine: FlutterEngine) {
  super.configureFlutterEngine(engine)
  MethodChannel(engine.dartExecutor.binaryMessenger, "nova/launcher").setMethodCallHandler { call, result ->
   when (call.method) {
    "openHomeSettings" -> {
     startActivity(Intent(Settings.ACTION_HOME_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
     result.success(true)
    }
    "setLauncherEnabled" -> {
     val enabled = call.argument<Boolean>("enabled") ?: false
     val component = ComponentName(this, "$packageName.AurevaHomeActivity")
     val state = if (enabled) PackageManager.COMPONENT_ENABLED_STATE_ENABLED else PackageManager.COMPONENT_ENABLED_STATE_DISABLED
     packageManager.setComponentEnabledSetting(component, state, PackageManager.DONT_KILL_APP)
     result.success(enabled)
    }
    else -> result.notImplemented()
   }
  }
  MethodChannel(engine.dartExecutor.binaryMessenger, "nova/dynamic_island").setMethodCallHandler { call, result ->
   when (call.method) {
    "openHomeSettings" -> {
     startActivity(Intent(Settings.ACTION_HOME_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
     result.success(true)
    }
    "hasOverlayPermission" -> result.success(Settings.canDrawOverlays(this))
    "requestOverlayPermission" -> {
     if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !Settings.canDrawOverlays(this))
      startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName")))
     result.success(null)
    }
    "startIsland" -> {
     if (!Settings.canDrawOverlays(this)) result.error("NO_PERMISSION", "Izin tampil di atas aplikasi lain belum diberikan.", null)
     else {
      val intent = Intent(this, AurevaIslandService::class.java).setAction(AurevaIslandService.ACTION_SHOW)
      if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(intent) else startService(intent)
      result.success(true)
     }
    }
    "stopIsland" -> { stopService(Intent(this, AurevaIslandService::class.java)); result.success(true) }
    else -> result.notImplemented()
   }
  }
 }
}