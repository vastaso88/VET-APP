package com.vetapp.vetapp

import android.app.Activity
import android.content.res.Resources
import android.os.Build
import es.antonborri.home_widget.HomeWidgetPlugin

/**
 * The hat of the holidays on the picture Android itself shows while the app starts, before Flutter
 * draws its own opening page (splash_page.dart) with the same head in the same place.
 *
 * Android 12 and later let the app choose that picture for the NEXT start and keep the choice; on
 * older phones the head is without a hat for that first moment.
 */
object SeasonalSplash {
  /** The hat of a scene, as QuokkaHat.of (quokka_face.dart); null on ordinary days. */
  fun hatFor(scene: String): String? = when {
    scene.startsWith("christmas") -> "santa"
    scene.startsWith("new_year") || scene.startsWith("birthday") -> "party"
    scene.startsWith("easter") -> "daisy"
    scene.startsWith("halloween") -> "witch"
    else -> null
  }

  /** To be called as the app leaves the screen: nothing changes on what is being shown. */
  fun apply(activity: Activity) {
    if (Build.VERSION.SDK_INT < 31) return
    try {
      val scene = IslandScenes.sceneOn(
          HomeWidgetPlugin.getData(activity).getString(IslandScenes.KEY_SCENE_DAYS, null),
          IslandScenes.isoHour(java.util.Date()),
      )
      activity.splashScreen.setSplashScreenTheme(
          when (hatFor(scene)) {
            "santa" -> R.style.LaunchTheme_Santa
            "party" -> R.style.LaunchTheme_Party
            "daisy" -> R.style.LaunchTheme_Daisy
            "witch" -> R.style.LaunchTheme_Witch
            // The one of the manifest.
            else -> Resources.ID_NULL
          }
      )
    } catch (_: Exception) {
      // The picture stays as it is; the app tries again the next time it leaves the screen.
    }
  }
}
