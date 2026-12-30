package com.vetapp.vetapp

import org.json.JSONObject

/**
 * What the «Oggi» widget shows on a day, from what the app left
 * (lib/features/phone_surfaces/domain/today_widget_plan.dart).
 */
sealed interface TodayWidgetContent {
  /** [line] says how much there is to do today, [count] how many things. */
  data class Day(val line: String, val count: Int, val rows: List<Row>) : TodayWidgetContent

  /** Not known: signed out, app not opened for days, or a plan of an older version. */
  data object OpenApp : TodayWidgetContent

  data class Row(
      val kind: Kind,
      val time: String,
      val title: String,
      val pet: String,
      val figure: String,
      /** Where it stands on the arc of the day; only the things of today have it. */
      val minute: Int?,
  )

  enum class Kind { LATE, TODAY, NEXT }
}

object TodayWidgetPlan {
  const val KEY_PLAN = "isola_today_plan"

  enum class Form {
    /** The landscape above, what there is to do under it. */
    PICTURE,

    /** The landscape on the left, the list beside it. */
    SIDE,

    /** A strip of landscape with the title, and all the rest to the list. */
    STRIP,
  }

  private const val WIDE = 250
  private const val TALL = 250
  private const val ROW = 44

  /** From here up the strip shows the whole of its landscape. */
  const val STRIP_FULL_FROM = 236

  fun at(json: String?, today: String): TodayWidgetContent {
    if (json.isNullOrEmpty()) return TodayWidgetContent.OpenApp
    return try {
      val plan = JSONObject(json)
      if (today >= plan.getString("until")) return TodayWidgetContent.OpenApp
      val day = plan.getJSONObject("days").getJSONObject(today)
      val rows = day.getJSONArray("rows")
      TodayWidgetContent.Day(
          line = day.getString("line"),
          count = day.getInt("count"),
          rows = (0 until rows.length()).map { row(rows.getJSONObject(it)) },
      )
    } catch (_: Exception) {
      TodayWidgetContent.OpenApp
    }
  }

  private fun row(entry: JSONObject) =
      TodayWidgetContent.Row(
          kind = TodayWidgetContent.Kind.valueOf(entry.getString("kind").uppercase()),
          time = entry.getString("when"),
          title = entry.getString("title"),
          pet = entry.getString("pet"),
          figure = entry.getString("figure"),
          minute = if (entry.has("minute")) entry.getInt("minute") else null,
      )

  /**
   * How [rows] things share a widget of [width] x [height] dp: the more there are and the less the
   * room, the smaller the landscape.
   */
  fun form(width: Int, height: Int, rows: Int): Form {
    if (width >= WIDE) return if (height >= TALL && rows > 3) Form.STRIP else Form.SIDE
    val room = height - width * 92 / 172
    return if (rows > 1 && room < minOf(rows, 3) * ROW) Form.STRIP else Form.PICTURE
  }

  /** 6:00 is 0, 22:00 is 1, as on the arc of Home (IslandDayArc.fractionOf). */
  fun fractionOf(minuteOfDay: Int): Float =
      ((minuteOfDay - 6 * 60) / (16f * 60)).coerceIn(0f, 1f)
}
