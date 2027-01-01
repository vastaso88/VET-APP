package com.vetapp.vetapp

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class SeasonalIconTest {
  private val icons = listOf("IconEveryDay", "IconChristmas", "IconParty", "IconEaster", "IconHalloween")

  private fun states(vararg on: String) = icons.associateWith { it in on }

  @Test
  fun `each holiday has its icon, every other scene the usual one`() {
    for (scene in listOf("christmas", "christmas_in_summer")) {
      assertEquals("IconChristmas", SeasonalIcon.iconFor(scene))
    }
    for (scene in listOf("new_year", "new_year_in_summer", "birthday")) {
      assertEquals("IconParty", SeasonalIcon.iconFor(scene))
    }
    assertEquals("IconEaster", SeasonalIcon.iconFor("easter"))
    assertEquals("IconHalloween", SeasonalIcon.iconFor("halloween"))
    for (scene in listOf("base", "winter", "spring", "")) {
      assertEquals(SeasonalIcon.EVERY_DAY, SeasonalIcon.iconFor(scene))
    }
  }

  @Test
  fun `whatever is on before, one icon is on after and never none in between`() {
    for (mask in 0 until (1 shl icons.size)) {
      val before = icons.withIndex().associate { (index, icon) -> icon to (mask shr index and 1 == 1) }
      for (wanted in icons) {
        val now = before.toMutableMap()
        for ((index, change) in SeasonalIcon.changes(wanted, before).withIndex()) {
          now[change.first] = change.second
          assertTrue("step $index from $before to $wanted", now.containsValue(true))
        }
        assertEquals(listOf(wanted), now.filterValues { it }.keys.toList())
      }
    }
  }

  @Test
  fun `nothing to do when it is right already, or in the flavors without icons`() {
    assertTrue(SeasonalIcon.changes("IconChristmas", states("IconChristmas")).isEmpty())
    assertTrue(SeasonalIcon.changes("IconChristmas", emptyMap()).isEmpty())
  }

  @Test
  fun `an icon this build does not have leaves the usual one`() {
    val states = states("IconEaster") - "IconChristmas"
    assertEquals(
        listOf("IconEveryDay" to true, "IconEaster" to false),
        SeasonalIcon.changes("IconChristmas", states),
    )
  }
}
