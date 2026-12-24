package com.vetapp.vetapp

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.DashPathEffect
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.graphics.drawable.Icon
import android.os.Build
import android.os.Bundle
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import java.util.Calendar
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.sin

/**
 * «Oggi», 2x2: the way of the sun with the next thing to do on it, then its hour, what it is and
 * for which animal. A tap opens the app. Emptied at sign-out (phone_surfaces_sync.dart).
 */
class TodayWidgetProvider : HomeWidgetProvider() {

  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    appWidgetIds.forEach { render(context, appWidgetManager, it, widgetData) }
    IslandRefresh.setNext(context)
  }

  override fun onAppWidgetOptionsChanged(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetId: Int,
      newOptions: Bundle,
  ) {
    super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
    render(context, appWidgetManager, appWidgetId, HomeWidgetPlugin.getData(context))
  }

  override fun onDisabled(context: Context) {
    super.onDisabled(context)
    IslandRefresh.setNext(context)
  }

  private fun render(
      baseContext: Context,
      manager: AppWidgetManager,
      widgetId: Int,
      data: SharedPreferences,
  ) {
    val context = AppLanguageContext.localized(baseContext)
    val now = Calendar.getInstance()
    val minute = now.get(Calendar.HOUR_OF_DAY) * 60 + now.get(Calendar.MINUTE)
    val tomorrow = (now.clone() as Calendar).apply { add(Calendar.DAY_OF_MONTH, 1) }
    val content = TodayWidgetPlan.at(
        data.getString(TodayWidgetPlan.KEY_PLAN, null),
        IslandScenes.isoDay(now.time),
        IslandScenes.isoDay(tomorrow.time),
        minute,
    )

    val views = RemoteViews(context.packageName, R.layout.today_widget)
    views.setOnClickPendingIntent(android.R.id.background, openAppIntent(context))
    val next = content as? TodayWidgetContent.Next
    views.setViewVisibility(R.id.today_widget_next, if (next != null) View.VISIBLE else View.GONE)
    views.setViewVisibility(R.id.today_widget_message, if (next == null) View.VISIBLE else View.GONE)
    if (next != null) {
      views.setTextViewText(R.id.today_widget_when, next.label)
      views.setTextViewText(R.id.today_widget_title, next.title)
      views.setTextViewText(R.id.today_widget_pet, next.pet)
      views.setInt(R.id.today_widget_title, "setMaxLines", titleLines(manager, widgetId))
      // A long word («Antiparassitario») still whole on one line.
      views.setTextViewTextSize(
          R.id.today_widget_title,
          TypedValue.COMPLEX_UNIT_SP,
          if (next.title.length > 13) 16f else 18f,
      )
    } else {
      views.setTextViewText(
          R.id.today_widget_message,
          context.getString(
              if (content == TodayWidgetContent.Nothing) R.string.today_widget_nothing
              else R.string.today_widget_open_app
          ),
      )
    }

    val scene = IslandScenes.today(context, data, now.time)
    if (Build.VERSION.SDK_INT >= 31) {
      // The launcher picks between the two by itself when the phone changes theme.
      views.setIcon(
          R.id.today_widget_picture,
          "setImageIcon",
          Icon.createWithBitmap(TodayWidgetPicture.draw(themed(context, dark = false), scene, minute, next)),
          Icon.createWithBitmap(TodayWidgetPicture.draw(themed(context, dark = true), scene, minute, next)),
      )
    } else {
      views.setImageViewBitmap(
          R.id.today_widget_picture,
          TodayWidgetPicture.draw(context, scene, minute, next),
      )
    }
    manager.updateAppWidget(widgetId, views)
  }

  /** Two lines for a long title where they fit under the picture. */
  private fun titleLines(manager: AppWidgetManager, widgetId: Int): Int {
    val options = manager.getAppWidgetOptions(widgetId)
    val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0)
    val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0)
    val room = height - width * TodayWidgetPicture.HEIGHT / TodayWidgetPicture.WIDTH
    return if (room >= 104) 2 else 1
  }

  private fun themed(context: Context, dark: Boolean): Context {
    val configuration = Configuration(context.resources.configuration)
    configuration.uiMode =
        (configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK.inv()) or
            (if (dark) Configuration.UI_MODE_NIGHT_YES else Configuration.UI_MODE_NIGHT_NO)
    return context.createConfigurationContext(configuration)
  }
}

/** The landscape of the widget with the way of the sun, in the measures of the design (172x92). */
internal object TodayWidgetPicture {
  const val WIDTH = 172f
  const val HEIGHT = 92f

  /** Pixels for each unit: sharp up to the largest phones, and light to hand to the launcher. */
  private const val SCALE = 3f

  private const val HORIZON = 76f
  private const val RADIUS_X = 70f
  private const val RADIUS_Y = 58f
  private const val SUN = 11f
  private const val FACE = 15f

  fun draw(context: Context, scene: String, minute: Int, next: TodayWidgetContent.Next?): Bitmap {
    val bitmap =
        Bitmap.createBitmap((WIDTH * SCALE).toInt(), (HEIGHT * SCALE).toInt(), Bitmap.Config.ARGB_8888)
    val canvas = Canvas(bitmap)
    canvas.scale(SCALE, SCALE)
    val whole = RectF(0f, 0f, WIDTH, HEIGHT)
    fun put(resource: Int, into: RectF) {
      // The files are already at their size: no scaling by the phone's density.
      val options = BitmapFactory.Options().apply { inScaled = false }
      val picture = BitmapFactory.decodeResource(context.resources, resource, options) ?: return
      canvas.drawBitmap(picture, null, into, Paint(Paint.FILTER_BITMAP_FLAG))
      picture.recycle()
    }

    put(IslandScenes.picture(context, "today_back", scene), whole)
    val now = TodayWidgetPlan.fractionOf(minute)
    val line = Paint(Paint.ANTI_ALIAS_FLAG).apply {
      style = Paint.Style.STROKE
      strokeCap = Paint.Cap.ROUND
      color = context.getColor(IslandScenes.color(context, "on_sky", scene))
    }
    // Gone: a full line; to come: dots.
    canvas.drawPath(arc(0f, now), line.apply { strokeWidth = 3f })
    canvas.drawPath(
        arc(now, 1f),
        line.apply {
          strokeWidth = 2.5f
          pathEffect = DashPathEffect(floatArrayOf(1f, 7f), 0f)
        },
    )
    val (sunX, sunY) = point(now)
    drawSun(canvas, context, scene, sunX, sunY)
    put(IslandScenes.picture(context, "today_front", scene), whole)
    if (next != null) {
      val (x, y) = point(TodayWidgetPlan.fractionOf(next.minute))
      put(IslandScenes.face(context, next.figure), RectF(x - FACE, y - FACE, x + FACE, y + FACE))
    }
    return bitmap
  }

  private fun point(fraction: Float): Pair<Float, Float> =
      Pair(
          WIDTH / 2 - RADIUS_X * cos(PI * fraction).toFloat(),
          HORIZON - RADIUS_Y * sin(PI * fraction).toFloat(),
      )

  private fun arc(from: Float, to: Float): Path {
    val path = Path()
    val steps = 48
    for (step in 0..steps) {
      val (x, y) = point(from + (to - from) * step / steps)
      if (step == 0) path.moveTo(x, y) else path.lineTo(x, y)
    }
    return path
  }

  /** As paintIslandSun in island_landscape.dart: the moon has craters, the sun a halo. */
  private fun drawSun(canvas: Canvas, context: Context, scene: String, x: Float, y: Float) {
    fun disc(dx: Float, dy: Float, radius: Float, part: String) {
      val paint = Paint(Paint.ANTI_ALIAS_FLAG)
      paint.color = context.getColor(IslandScenes.color(context, part, scene))
      canvas.drawCircle(x + dx * SUN, y + dy * SUN, radius * SUN, paint)
    }
    if (IslandScenes.isNight(context, scene)) {
      disc(0f, 0f, 1f, "sun")
      disc(-0.33f, -0.3f, 0.19f, "crater")
      disc(0.3f, -0.1f, 0.11f, "crater")
      disc(-0.07f, 0.4f, 0.26f, "crater")
    } else {
      disc(0f, 0f, 1.4f, "halo")
      disc(0f, 0f, 1f, "sun")
    }
  }
}
