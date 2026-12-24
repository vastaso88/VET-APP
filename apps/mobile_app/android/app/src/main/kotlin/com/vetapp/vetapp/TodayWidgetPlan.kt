package com.vetapp.vetapp

import org.json.JSONObject

/**
 * What the «Oggi» widget shows at a moment, from what the app left
 * (lib/features/phone_surfaces/domain/today_widget_plan.dart).
 */
sealed interface TodayWidgetContent {
  /** The next thing to do. */
  data class Next(
      val minute: Int,
      val label: String,
      val title: String,
      val pet: String,
      val figure: String,
  ) : TodayWidgetContent

  /** Known: nothing today, and nothing within 24 hours. */
  data object Nothing : TodayWidgetContent

  /** Not known (signed out, app not opened for days) or better seen in the app. */
  data object OpenApp : TodayWidgetContent
}

object TodayWidgetPlan {
  const val KEY_PLAN = "isola_today_plan"

  fun at(json: String?, today: String, tomorrow: String, minuteOfDay: Int): TodayWidgetContent {
    if (json.isNullOrEmpty()) return TodayWidgetContent.OpenApp
    return try {
      val plan = JSONObject(json)
      if (today >= plan.getString("until")) return TodayWidgetContent.OpenApp
      val days = plan.getJSONObject("days")
      val courses = plan.getJSONArray("courses")
      days.optJSONObject(today)?.let { return next(it, "when") }
      for (index in 0 until courses.length()) {
        if (courses.getString(index) == today) return TodayWidgetContent.OpenApp
      }
      days.optJSONObject(tomorrow)
          ?.takeIf { it.getInt("minute") <= minuteOfDay }
          ?.let { return next(it, "tomorrow") }
      TodayWidgetContent.Nothing
    } catch (_: Exception) {
      TodayWidgetContent.OpenApp
    }
  }

  private fun next(entry: JSONObject, label: String) =
      TodayWidgetContent.Next(
          minute = entry.getInt("minute"),
          label = entry.getString(label),
          title = entry.getString("title"),
          pet = entry.getString("pet"),
          figure = entry.getString("figure"),
      )

  /** 6:00 is 0, 22:00 is 1, as on the arc of Home (IslandDayArc.fractionOf). */
  fun fractionOf(minuteOfDay: Int): Float =
      ((minuteOfDay - 6 * 60) / (16f * 60)).coerceIn(0f, 1f)
}
