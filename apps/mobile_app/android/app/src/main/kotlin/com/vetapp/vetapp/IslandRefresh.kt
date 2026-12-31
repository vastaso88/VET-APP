package com.vetapp.vetapp

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import java.util.Calendar

/**
 * Redraws the home-screen widgets when the day changes, at noon (New Year begins then), and the «Oggi» one along the day, so that
 * its sun moves.
 *
 * With an inexact alarm that never wakes the phone: a widget nobody looks at can wait, and no
 * permission is needed. Android also redraws them after a restart or an update of the app, and
 * every few hours by itself, which sets the alarm again.
 */
class IslandRefreshReceiver : BroadcastReceiver() {
  override fun onReceive(context: Context, intent: Intent) {
    when (intent.action) {
      IslandRefresh.ACTION,
      Intent.ACTION_TIME_CHANGED,
      Intent.ACTION_TIMEZONE_CHANGED -> IslandRefresh.redraw(context)
    }
  }
}

object IslandRefresh {
  const val ACTION = "com.vetapp.vetapp.ISLAND_REFRESH"

  private const val SUN_STEP_MINUTES = 30

  /** Asks both widgets to draw themselves again; each sets the next alarm. */
  fun redraw(context: Context) {
    for (provider in PROVIDERS) {
      val ids = idsOf(context, provider)
      if (ids.isEmpty()) continue
      context.sendBroadcast(
          Intent(context, provider)
              .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
              .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
      )
    }
  }

  fun setNext(context: Context) {
    val alarms = context.getSystemService(AlarmManager::class.java) ?: return
    val alarm = PendingIntent.getBroadcast(
        context,
        0,
        Intent(context, IslandRefreshReceiver::class.java).setAction(ACTION),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )
    if (PROVIDERS.all { idsOf(context, it).isEmpty() }) {
      alarms.cancel(alarm)
      return
    }
    val now = Calendar.getInstance()
    val sunMoves = idsOf(context, TodayWidgetProvider::class.java).isNotEmpty()
    alarms.set(AlarmManager.RTC, nextRefresh(now, sunMoves).timeInMillis, alarm)
  }

  /**
   * Just after midnight or noon or, with the sun to move, half an hour from now if that comes first. Before
   * 6 and after 22 the sun waits at the ends of its arc.
   */
  fun nextRefresh(now: Calendar, sunMoves: Boolean): Calendar {
    fun at(day: Int, hour: Int) = (now.clone() as Calendar).apply {
      add(Calendar.DAY_OF_MONTH, day)
      set(Calendar.HOUR_OF_DAY, hour)
      set(Calendar.MINUTE, 0)
      set(Calendar.SECOND, 5)
      set(Calendar.MILLISECOND, 0)
    }
    val hour = now.get(Calendar.HOUR_OF_DAY)
    return when {
      !sunMoves && hour < 12 -> at(day = 0, hour = 12)
      !sunMoves || hour >= 22 -> at(day = 1, hour = 0)
      hour < 6 -> at(day = 0, hour = 6)
      else -> (now.clone() as Calendar).apply { add(Calendar.MINUTE, SUN_STEP_MINUTES) }
    }
  }

  private val PROVIDERS = listOf(DogWalksWidgetProvider::class.java, TodayWidgetProvider::class.java)

  private fun idsOf(context: Context, provider: Class<*>): IntArray =
      AppWidgetManager.getInstance(context)?.getAppWidgetIds(ComponentName(context, provider))
          ?: IntArray(0)
}
