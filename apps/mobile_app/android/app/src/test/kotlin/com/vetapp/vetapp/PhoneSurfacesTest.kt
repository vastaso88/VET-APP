package com.vetapp.vetapp

import java.util.Calendar
import java.util.GregorianCalendar
import org.junit.Assert.assertEquals
import org.junit.Test

/** The rules of the widgets that need no phone. The scenes themselves are decided and tested in Dart. */
class PhoneSurfacesTest {
  private val table =
      "2026-12-24:christmas,2026-12-31T12:new_year,2027-01-02:christmas,2027-01-07:winter," +
          "2027-03-01:base,2028-01-28:-"

  @Test
  fun `the scene of a day is the last one the table names before it`() {
    assertEquals("christmas", IslandScenes.sceneOn(table, "2026-12-24T00"))
    assertEquals("christmas", IslandScenes.sceneOn(table, "2026-12-31T11"))
    assertEquals("new_year", IslandScenes.sceneOn(table, "2026-12-31T12"))
    assertEquals("new_year", IslandScenes.sceneOn(table, "2027-01-01T23"))
    assertEquals("christmas", IslandScenes.sceneOn(table, "2027-01-02T00"))
    assertEquals("winter", IslandScenes.sceneOn(table, "2027-02-28T09"))
    assertEquals("base", IslandScenes.sceneOn(table, "2027-06-01T09"))
  }

  @Test
  fun `the hour of the phone is written as in the table`() {
    val noon = GregorianCalendar(2026, Calendar.DECEMBER, 31, 12, 5).time
    assertEquals("2026-12-31T12", IslandScenes.isoHour(noon))
    val night = GregorianCalendar(2027, Calendar.JANUARY, 1, 0, 0).time
    assertEquals("2027-01-01T00", IslandScenes.isoHour(night))
  }

  @Test
  fun `outside the table, or with none, the island is the neutral one`() {
    for (broken in listOf(null, "", "nonsense", "2026-12-24", "2026-12-24:../x")) {
      assertEquals(IslandScenes.BASE, IslandScenes.sceneOn(broken, "2026-12-25T09"))
    }
    assertEquals(IslandScenes.BASE, IslandScenes.sceneOn(table, "2026-12-23T23"))
    assertEquals(IslandScenes.BASE, IslandScenes.sceneOn(table, "2028-02-01T09"))
  }

  @Test
  fun `the animals get the room first, the landscape what is left`() {
    assertEquals(WalksWidgetPlan.Head.FULL, WalksWidgetPlan.head(height = 300))
    assertEquals(WalksWidgetPlan.Head.LOW, WalksWidgetPlan.head(height = 190))
    // Placed when the widget could be one cell high.
    assertEquals(WalksWidgetPlan.Head.NONE, WalksWidgetPlan.head(height = 84))
  }

  private fun row(kind: String, more: String = "") =
      """{"kind":"$kind","when":"18:30","title":"Antiparassitario","pet":"Luna","figure":"cat"$more}"""

  private fun plan(vararg rows: String) =
      """{"until":"2026-12-31","days":{"2026-12-24":""" +
          """{"line":"Oggi: 2 cose da fare","count":2,"rows":[${rows.joinToString()}]}}}"""

  @Test
  fun `a day has its line, its count and its rows in order`() {
    val day = TodayWidgetPlan.at(
        plan(row("late"), row("today", ""","minute":1110"""), row("next")),
        "2026-12-24",
    ) as TodayWidgetContent.Day
    assertEquals("Oggi: 2 cose da fare", day.line)
    assertEquals(2, day.count)
    assertEquals(TodayWidgetContent.Kind.entries, day.rows.map { it.kind })
    assertEquals(listOf(null, 1110, null), day.rows.map { it.minute })
    assertEquals("Antiparassitario", day.rows.first().title)
  }

  @Test
  fun `signed out, too old, broken or of an older version - open the app`() {
    val older = """{"until":"2026-12-31","days":{"2026-12-24":{"minute":1110,"when":"18:30"}},"courses":[]}"""
    for (json in listOf(null, "", "{", older, """{"until":"2026-12-31","days":{},"courses":[]}""")) {
      assertEquals(TodayWidgetContent.OpenApp, TodayWidgetPlan.at(json, "2026-12-24"))
    }
    assertEquals(TodayWidgetContent.OpenApp, TodayWidgetPlan.at(plan(), "2026-12-31"))
  }

  @Test
  fun `the more there is to do, the smaller the landscape`() {
    fun form(width: Int, height: Int, rows: Int) = TodayWidgetPlan.form(width, height, rows)
    // 2x2: one thing under the picture, more in a list.
    assertEquals(TodayWidgetPlan.Form.PICTURE, form(170, 190, 1))
    assertEquals(TodayWidgetPlan.Form.STRIP, form(170, 190, 4))
    assertEquals(TodayWidgetPlan.Form.PICTURE, form(170, 300, 4))
    // 4x2 and 4x4.
    assertEquals(TodayWidgetPlan.Form.SIDE, form(358, 190, 6))
    assertEquals(TodayWidgetPlan.Form.SIDE, form(358, 400, 2))
    assertEquals(TodayWidgetPlan.Form.STRIP, form(358, 400, 6))
  }

  @Test
  fun `the sun goes from 6 to 22`() {
    assertEquals(0f, TodayWidgetPlan.fractionOf(0), 0f)
    assertEquals(0.5f, TodayWidgetPlan.fractionOf(14 * 60), 0f)
    assertEquals(1f, TodayWidgetPlan.fractionOf(23 * 60), 0f)
  }

  private fun next(hour: Int, minute: Int, sunMoves: Boolean): String {
    val at = IslandRefresh.nextRefresh(
        GregorianCalendar(2026, Calendar.DECEMBER, 31, hour, minute),
        sunMoves,
    )
    return "%tF %<tR".format(at)
  }

  @Test
  fun `the widgets are drawn again at midnight and at noon, and along the day for the sun`() {
    assertEquals("2026-12-31 12:00", next(0, 0, sunMoves = false))
    assertEquals("2027-01-01 00:00", next(15, 0, sunMoves = false))
    assertEquals("2026-12-31 15:30", next(15, 0, sunMoves = true))
    assertEquals("2026-12-31 06:00", next(0, 0, sunMoves = true))
    assertEquals("2026-12-31 22:15", next(21, 45, sunMoves = true))
    assertEquals("2027-01-01 00:00", next(22, 15, sunMoves = true))
  }
}
