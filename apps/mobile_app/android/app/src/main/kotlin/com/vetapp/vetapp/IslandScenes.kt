package com.vetapp.vetapp

import android.annotation.SuppressLint
import android.content.Context
import android.content.SharedPreferences
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * The scene of the island at a moment, read from the table the app writes
 * (lib/features/phone_surfaces/domain/scene_days.dart): the calendar of seasons and holidays, the
 * country and the owner's switch are all applied there, so no rule is repeated here.
 */
object IslandScenes {
  const val KEY_SCENE_DAYS = "isola_scene_days"
  const val BASE = "base"

  /**
   * The scene [table] gives to [moment] (`2026-12-24T09`, see [isoHour]); [BASE] before its first
   * day, after its last one, and for anything it cannot read. They compare as text, and a day alone
   * (`2026-12-24`) comes before all its hours.
   */
  fun sceneOn(table: String?, moment: String): String {
    var scene = BASE
    for (row in table.orEmpty().split(',')) {
      val from = row.substringBefore(':', "")
      if (from.isEmpty()) continue
      if (from > moment) break
      scene = row.substringAfter(':')
    }
    return if (SCENE_NAME.matches(scene)) scene else BASE
  }

  /** The scene of now, or [BASE] when this build has no pictures of it yet. */
  fun today(context: Context, data: SharedPreferences, now: Date = Date()): String {
    val scene = sceneOn(data.getString(KEY_SCENE_DAYS, null), isoHour(now))
    return if (find(context, "drawable", "isola_strip_$scene") != 0) scene else BASE
  }

  fun picture(context: Context, part: String, scene: String): Int =
      resource(context, "drawable", part, scene)

  fun color(context: Context, part: String, scene: String): Int =
      resource(context, "color", part, scene)

  fun isNight(context: Context, scene: String): Boolean =
      context.resources.getBoolean(resource(context, "bool", "night", scene))

  /** The drawn figure of an animal's kind; the paw for one this build does not know. */
  fun face(context: Context, figure: String): Int =
      find(context, "drawable", "isola_face_$figure").takeIf { SCENE_NAME.matches(figure) && it != 0 }
          ?: R.drawable.isola_face_paw

  /** The way the table writes a day; digits only, whatever the phone's language. */
  fun isoDay(date: Date): String = SimpleDateFormat("yyyy-MM-dd", Locale.ROOT).format(date)

  /** The day and the hour, from 00 to 23. */
  fun isoHour(date: Date): String =
      SimpleDateFormat("yyyy-MM-dd'T'HH", Locale.ROOT).format(date)

  private fun resource(context: Context, type: String, part: String, scene: String): Int {
    val id = find(context, type, "isola_${part}_$scene")
    return if (id != 0) id else find(context, type, "isola_${part}_$BASE")
  }

  // By name, so that the pictures of a new scene need no code (kept by res/raw/keep.xml).
  @SuppressLint("DiscouragedApi")
  private fun find(context: Context, type: String, name: String): Int =
      context.resources.getIdentifier(name, type, context.packageName)

  private val SCENE_NAME = Regex("[a-z_]+")
}
