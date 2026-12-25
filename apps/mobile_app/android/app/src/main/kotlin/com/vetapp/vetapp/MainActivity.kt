package com.vetapp.vetapp

import android.app.ActivityManager
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import android.speech.SpeechRecognizer
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Lets the home-screen widget's pause/resume pill reach the live Dart isolate
 * (walk_home_widget.dart -> ActiveWalkController) without opening the app.
 * The widget provider and the activity share one process, so a static handle
 * to the main engine's channel is enough: it exists exactly while a Flutter
 * engine (and therefore the walk tracker) is alive.
 */
object WalkWidgetBridge {
  const val CHANNEL = "vetapp/home_widget_control"

  @Volatile private var channel: MethodChannel? = null

  val isAvailable: Boolean
    get() = channel != null

  fun attach(newChannel: MethodChannel?) {
    channel = newChannel
  }

  /** Sends `pause` / `resume` for [petId]; false when no engine is alive. */
  fun send(command: String, petId: String): Boolean {
    val current = channel ?: return false
    Handler(Looper.getMainLooper()).post {
      current.invokeMethod(command, petId)
    }
    return true
  }
}

class MainActivity : FlutterActivity() {
  companion object {
    private const val APP_NAVIGATION_CHANNEL = "vetapp/app_navigation"
  }

  /** The icon was tapped with the app already open below: this one goes away at once. */
  private var isRepeat = false

  override fun onCreate(savedInstanceState: Bundle?) {
    // Opened from a widget or a notification, then something of another app over it (the camera,
    // the photos, Google's question about the position), Home, and the icon: Android puts a second
    // app on top of the first, from the start and without the walk or the form left open.
    if (savedInstanceState == null && isIconOverOpenApp()) {
      isRepeat = true
      // Android asks for it even so; without onStart Dart does not start.
      super.onCreate(null)
      finish()
      return
    }
    // After the system killed the process and restores this Activity (e.g.
    // from Recents), Android replays the ORIGINAL launch intent. If that was a
    // home-screen widget tap, the plugin would report it to Dart again and
    // re-open the reminder form / walk the owner already handled. A restored
    // instance (savedInstanceState != null) never carries a fresh tap, so
    // drop the widget action before Flutter reads it.
    if (savedInstanceState != null &&
        intent?.action == HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION) {
      intent = Intent(Intent.ACTION_MAIN)
    }
    super.onCreate(savedInstanceState)
  }

  private fun isIconOverOpenApp(): Boolean {
    if (isTaskRoot || intent?.action != Intent.ACTION_MAIN) return false
    if (intent?.hasCategory(Intent.CATEGORY_LAUNCHER) != true) return false
    return try {
      // Only with this same app at the bottom of the task: never close the only one there is.
      getSystemService(ActivityManager::class.java).appTasks.any { task ->
        @Suppress("DEPRECATION") val id = task.taskInfo.id
        id == taskId && task.taskInfo.baseActivity?.packageName == packageName
      }
    } catch (_: Exception) {
      false
    }
  }

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    // No plugins and no channels: they belong to the app below.
    if (isRepeat) return
    super.configureFlutterEngine(flutterEngine)
    WalkWidgetBridge.attach(
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WalkWidgetBridge.CHANNEL)
    )
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WalkTrackingService.CHANNEL)
        .setMethodCallHandler { call, result ->
          val args = call.arguments as? Map<*, *> ?: emptyMap<String, Any>()
          when (call.method) {
            "start" -> result.success(WalkTrackingService.start(applicationContext, args))
            "update" -> {
              WalkTrackingService.update(applicationContext, args)
              result.success(null)
            }
            "stop" -> {
              WalkTrackingService.stop(applicationContext)
              result.success(null)
            }
            else -> result.notImplemented()
          }
        }
    // Back on the shell's root page: send the app to the background like
    // Android 12+ does for launcher activities, instead of finishing the
    // activity - which used to kill the Flutter engine and so any walk being
    // tracked (owner report, 2026-10-07).
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, APP_NAVIGATION_CHANNEL)
        .setMethodCallHandler { call, result ->
          if (call.method == "moveToBackground") {
            result.success(moveTaskToBack(true))
          } else if (call.method == "openNotificationSettings") {
            result.success(openNotificationSettings())
          } else if (call.method == "speechRecognitionAvailable") {
            result.success(speechRecognitionAvailable())
          } else {
            result.notImplemented()
          }
        }
  }

  /**
   * Whether this phone has a speech recognition service: without one the chat
   * shows no microphone (system_dictation.dart). Asks for no permission.
   */
  private fun speechRecognitionAvailable(): Boolean =
      try {
        SpeechRecognizer.isRecognitionAvailable(this)
      } catch (_: Exception) {
        false
      }

  /**
   * Opens this app's notification settings page (Android 8+), where the owner
   * can switch the notifications back on; false when the system has no such
   * screen, so Dart falls back to the app's general settings.
   */
  private fun openNotificationSettings(): Boolean {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
    return try {
      startActivity(
          Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
              .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
              .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
      )
      true
    } catch (_: Exception) {
      false
    }
  }

  override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
    if (isRepeat) return
    WalkWidgetBridge.attach(null)
    super.cleanUpFlutterEngine(flutterEngine)
  }

  /** Another screen (camera, picker, share) was opened for a result and the owner comes back here. */
  private var awaitsResult = false

  @Deprecated("Deprecated in Java")
  override fun startActivityForResult(intent: Intent, requestCode: Int, options: Bundle?) {
    awaitsResult = true
    super.startActivityForResult(intent, requestCode, options)
  }

  override fun onStart() {
    super.onStart()
    awaitsResult = false
  }

  override fun onStop() {
    super.onStop()
    if (!isRepeat) SeasonalSplash.apply(this)
    // The icon of the holidays changes only here, with the app off the screen: not for a screen
    // opened over it, a phone that is just locked, or a walk still being tracked.
    val screenOn = getSystemService(PowerManager::class.java)?.isInteractive == true
    if (awaitsResult || isChangingConfigurations || !screenOn || WalkTrackingService.isRunning) return
    SeasonalIcon.apply(applicationContext)
  }

  override fun onDestroy() {
    val finishing = isFinishing
    super.onDestroy()
    // The engine (and the walk tracking in it) dies with a finished activity:
    // stop advertising the walk on the widget and in the notification. A
    // walk recovered on the next launch is re-published by Dart.
    if (finishing && !isRepeat) {
      DogWalksWidgetProvider.clearActiveWalk(applicationContext)
      WalkTrackingService.stop(applicationContext)
    }
  }
}
