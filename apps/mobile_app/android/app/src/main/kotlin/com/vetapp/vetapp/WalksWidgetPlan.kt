package com.vetapp.vetapp

/** How the «Passeggiate» widget is laid out in the room it has: sizes in dp. */
object WalksWidgetPlan {
  /** From here up (about three home-screen cells) the widget is a list, below it a strip. */
  const val LIST_MIN_HEIGHT = 170

  /** As many as walk_home_widget.dart sends. */
  const val LIST_PETS = 4
  const val STRIP_PETS = 2

  const val HEAD = 66
  const val LOW_HEAD = 40
  const val ROW = 54
  private const val LIST_FOOT = 8

  /** Picture (52), two dogs with their two buttons (132 each) and the margins. */
  private const val STRIP_WITH_PICTURE = 324

  /** Face (40) and name under it, with the margins; lower, the name sits beside a small face. */
  private const val STRIP_WITH_NAME_BELOW = 68

  enum class Head { FULL, LOW, NONE }

  data class ListLayout(val head: Head, val fixedRows: Boolean)

  data class StripLayout(val picture: Boolean, val nameBelow: Boolean)

  fun isList(minHeight: Int): Boolean = minHeight >= LIST_MIN_HEIGHT

  /**
   * All the rows stay, as many as before the island: where the room is short the landscape gives
   * way first, then the rows share what is left. The «+N» needs the head.
   */
  fun list(height: Int, rows: Int, hidden: Int): ListLayout {
    val room = height - LIST_FOOT - rows * ROW
    return when {
      room >= HEAD -> ListLayout(Head.FULL, fixedRows = true)
      room >= LOW_HEAD -> ListLayout(Head.LOW, fixedRows = true)
      hidden > 0 || rows <= 2 -> ListLayout(Head.LOW, fixedRows = false)
      else -> ListLayout(Head.NONE, fixedRows = false)
    }
  }

  fun strip(width: Int, height: Int): StripLayout =
      StripLayout(
          picture = width >= STRIP_WITH_PICTURE,
          nameBelow = height >= STRIP_WITH_NAME_BELOW,
      )
}
