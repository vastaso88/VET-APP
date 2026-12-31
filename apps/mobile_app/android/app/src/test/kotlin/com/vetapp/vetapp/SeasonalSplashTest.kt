package com.vetapp.vetapp

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class SeasonalSplashTest {
  @Test
  fun `each holiday has its hat, north and south, every other scene none`() {
    val hats = mapOf(
        "christmas" to "santa",
        "christmas_in_summer" to "santa",
        "new_year" to "party",
        "new_year_in_summer" to "party",
        "birthday" to "party",
        "easter" to "daisy",
        "easter_in_autumn" to "daisy",
        "halloween" to "witch",
        "halloween_in_spring" to "witch",
    )
    for ((scene, hat) in hats) assertEquals(hat, SeasonalSplash.hatFor(scene))
    for (scene in listOf("base", "spring", "autumn", "winter", "")) {
      assertNull(SeasonalSplash.hatFor(scene))
    }
  }
}
