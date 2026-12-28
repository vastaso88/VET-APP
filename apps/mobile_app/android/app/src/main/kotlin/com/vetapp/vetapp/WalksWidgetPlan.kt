package com.vetapp.vetapp

/** How much of «I miei Pet» goes to its landscape, by its height in dp: the rest is the list. */
object WalksWidgetPlan {
  enum class Head { FULL, LOW, NONE }

  /** The whole landscape (66) leaves room for three animals. */
  const val FULL_HEAD_FROM = 236

  /** The low one (40) for one: below, a widget placed when it could be one cell high. */
  const val LOW_HEAD_FROM = 96

  fun head(height: Int): Head =
      when {
        height >= FULL_HEAD_FROM -> Head.FULL
        height >= LOW_HEAD_FROM -> Head.LOW
        else -> Head.NONE
      }
}
