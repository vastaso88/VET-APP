package com.vetapp.vetapp

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import android.content.pm.PackageManager.ComponentEnabledSetting
import android.os.Build
import es.antonborri.home_widget.HomeWidgetPlugin

/**
 * The launcher icon of the holidays: one activity-alias for each icon, one of them on.
 *
 * The flavors prod and francesco have the aliases (src/seasonal/AndroidManifest.xml); in the
 * roberto one there is nothing to change. The alias of every day is the one the manifest switches on, so a new
 * install, and a phone where something here fails, has the usual icon.
 */
object SeasonalIcon {
  const val EVERY_DAY = "IconEveryDay"
  private const val CHRISTMAS = "IconChristmas"
  private const val PARTY = "IconParty"
  private const val EASTER = "IconEaster"
  private const val HALLOWEEN = "IconHalloween"

  private val ALL = listOf(EVERY_DAY, CHRISTMAS, PARTY, EASTER, HALLOWEEN)

  /**
   * The icon for a scene of the island (IslandScenes.kt). By the first word, so that the scene of a
   * holiday that is still to be drawn, or its southern one, finds its icon by itself.
   */
  fun iconFor(scene: String): String = when {
    scene.startsWith("christmas") -> CHRISTMAS
    scene.startsWith("new_year") || scene.startsWith("birthday") -> PARTY
    scene.startsWith("easter") -> EASTER
    scene.startsWith("halloween") -> HALLOWEEN
    else -> EVERY_DAY
  }

  /**
   * What to switch, first the icon to turn on, then those to turn off: between two steps there may
   * be two icons, never none. Empty when all is as it should be, or in a build without the icon of
   * every day. [states] has the icons this build knows and whether each is on.
   */
  fun changes(wanted: String, states: Map<String, Boolean>): List<Pair<String, Boolean>> {
    if (EVERY_DAY !in states) return emptyList()
    val on = if (wanted in states) wanted else EVERY_DAY
    val others = states.filter { (icon, isOn) -> icon != on && isOn }.keys.map { it to false }
    return if (states.getValue(on)) others else listOf(on to true) + others
  }

  /**
   * Puts on the icon of today. To be called only as the app leaves the screen: the launcher takes a
   * moment to redraw the icon.
   */
  fun apply(context: Context) {
    try {
      val packages = context.packageManager
      val states = ALL.mapNotNull { icon -> isOn(context, packages, icon)?.let { icon to it } }.toMap()
      if (EVERY_DAY !in states) return
      val scene = IslandScenes.sceneOn(
          HomeWidgetPlugin.getData(context).getString(IslandScenes.KEY_SCENE_DAYS, null),
          IslandScenes.isoHour(java.util.Date()),
      )
      val changes = changes(iconFor(scene), states)
      if (changes.isEmpty()) return
      if (Build.VERSION.SDK_INT >= 33) {
        // All at once: not even two icons for a moment.
        packages.setComponentEnabledSettings(
            changes.map { (icon, on) ->
              ComponentEnabledSetting(component(context, icon), state(on), PackageManager.DONT_KILL_APP)
            }
        )
      } else {
        for ((icon, on) in changes) {
          packages.setComponentEnabledSetting(
              component(context, icon),
              state(on),
              PackageManager.DONT_KILL_APP,
          )
        }
      }
    } catch (_: Exception) {
      // The icon stays as it is; the app tries again the next time it leaves the screen.
    }
  }

  private fun state(on: Boolean): Int =
      if (on) PackageManager.COMPONENT_ENABLED_STATE_ENABLED
      else PackageManager.COMPONENT_ENABLED_STATE_DISABLED

  /** Whether [icon] is on; null when this build does not have it. */
  private fun isOn(context: Context, packages: PackageManager, icon: String): Boolean? {
    val component = component(context, icon)
    val info = try {
      packages.getActivityInfo(component, PackageManager.MATCH_DISABLED_COMPONENTS)
    } catch (_: PackageManager.NameNotFoundException) {
      return null
    }
    return when (packages.getComponentEnabledSetting(component)) {
      PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
      // As the manifest says.
      PackageManager.COMPONENT_ENABLED_STATE_DEFAULT -> info.enabled
      else -> false
    }
  }

  // The class has the package of the code, the same in every flavor; the app id has a suffix.
  private fun component(context: Context, icon: String) =
      ComponentName(context.packageName, "com.vetapp.vetapp.$icon")
}
