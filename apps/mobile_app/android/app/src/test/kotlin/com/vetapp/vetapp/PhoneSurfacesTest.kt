package com.vetapp.vetapp

import java.util.Calendar
import java.util.GregorianCalendar
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** The rules of the widgets that need no phone. The scenes themselves are decided and tested in Dart. */
class PhoneSurfacesTest {
  private val table =
      "2026-12-24:christmas,2026-12-31:new_year,2027-01-02:christmas,2027-01-07:winter," +
          "2027-03-01:base,2028-01-28:-"

  @Test
  fun `the scene of a day is the last one the table names before it`() {
    assertEquals("christmas", IslandScenes.sceneOn(table, "2026-12-24"))
    assertEquals("christmas", IslandScenes.sceneOn(table, "2026-12-30"))
    assertEquals("new_year", IslandScenes.sceneOn(table, "2027-01-01"))
    assertEquals("winter", IslandScenes.sceneOn(table, "2027-02-28"))
    assertEquals("base", IslandScenes.sceneOn(table, "2027-06-01"))
  }

  @Test
  fun `outside the table, or with none, the island is the neutral one`() {
    for (broken in listOf(null, "", "nonsense", "2026-12-24", "2026-12-24:../x")) {
      assertEquals(IslandScenes.BASE, IslandScenes.sceneOn(broken, "2026-12-25"))
    }
    assertEquals(IslandScenes.BASE, IslandScenes.sceneOn(table, "2026-12-23"))
    assertEquals(IslandScenes.BASE, IslandScenes.sceneOn(table, "2028-02-01"))
  }

  @Test
  fun `a list keeps all its animals and gives up the landscape first`() {
    val full = WalksWidgetPlan.list(height = 300, rows = 4, hidden = 0)
    assertEquals(WalksWidgetPlan.ListLayout(WalksWidgetPlan.Head.FULL, fixedRows = true), full)
    val low = WalksWidgetPlan.list(height = 270, rows = 4, hidden = 0)
    assertEquals(WalksWidgetPlan.ListLayout(WalksWidgetPlan.Head.LOW, fixedRows = true), low)
    val shortest = WalksWidgetPlan.list(WalksWidgetPlan.LIST_MIN_HEIGHT, rows = 4, hidden = 0)
    assertEquals(WalksWidgetPlan.ListLayout(WalksWidgetPlan.Head.NONE, fixedRows = false), shortest)
    // «+2» is written in the head.
    val more = WalksWidgetPlan.list(WalksWidgetPlan.LIST_MIN_HEIGHT, rows = 4, hidden = 2)
    assertEquals(WalksWidgetPlan.Head.LOW, more.head)
  }

  @Test
  fun `a strip shows the landscape only beside two whole animals`() {
    assertTrue(WalksWidgetPlan.strip(width = 358, height = 88).picture)
    assertFalse(WalksWidgetPlan.strip(width = 250, height = 88).picture)
    assertFalse(WalksWidgetPlan.strip(width = 358, height = 45).nameBelow)
    assertFalse(WalksWidgetPlan.isList(minHeight = 169))
  }

  private fun plan(days: String, courses: String = "") =
      """{"until":"2026-12-31","days":{$days},"courses":[$courses]}"""

  private fun day(day: String, minute: Int) =
      """"$day":{"minute":$minute,"when":"18:30","tomorrow":"Domani, 18:30",""" +
          """"title":"Antiparassitario","pet":"Luna","figure":"cat"}"""

  private fun at(json: String?, minute: Int, today: String = "2026-12-24") =
      TodayWidgetPlan.at(json, today, "2026-12-25", minute)

  @Test
  fun `today comes first, also when its hour has passed`() {
    val json = plan(day("2026-12-24", 1110) + "," + day("2026-12-25", 480))
    assertEquals(
        TodayWidgetContent.Next(1110, "18:30", "Antiparassitario", "Luna", "cat"),
        at(json, minute = 1300),
    )
  }

  @Test
  fun `tomorrow shows only within 24 hours`() {
    val json = plan(day("2026-12-25", 1110))
    assertEquals(TodayWidgetContent.Nothing, at(json, minute = 1109))
    assertEquals("Domani, 18:30", (at(json, minute = 1110) as TodayWidgetContent.Next).label)
  }

  @Test
  fun `a medicine course today sends to the app, never to «nothing»`() {
    val json = plan(day("2026-12-25", 480), courses = "\"2026-12-24\"")
    assertEquals(TodayWidgetContent.OpenApp, at(json, minute = 1200))
  }

  @Test
  fun `signed out, too old or broken - open the app`() {
    assertEquals(TodayWidgetContent.OpenApp, at(null, 600))
    assertEquals(TodayWidgetContent.OpenApp, at("{", 600))
    assertEquals(TodayWidgetContent.OpenApp, at(plan(""), 600, today = "2026-12-31"))
    assertEquals(TodayWidgetContent.Nothing, at(plan(""), 600))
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
  fun `the widgets are drawn again at midnight, and along the day for the sun`() {
    assertEquals("2027-01-01 00:00", next(15, 0, sunMoves = false))
    assertEquals("2026-12-31 15:30", next(15, 0, sunMoves = true))
    assertEquals("2026-12-31 06:00", next(0, 0, sunMoves = true))
    assertEquals("2026-12-31 22:15", next(21, 45, sunMoves = true))
    assertEquals("2027-01-01 00:00", next(22, 15, sunMoves = true))
  }
}
