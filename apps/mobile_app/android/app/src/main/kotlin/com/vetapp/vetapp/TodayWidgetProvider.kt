package com.vetapp.vetapp

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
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
 * «Oggi»: what there is to do for the animals - late, today, then what comes next - by the way of
 * the sun. The room it has decides how much goes to the landscape ([TodayWidgetPlan.form]); the
 * list scrolls. A tap opens the app. Emptied at sign-out (phone_surfaces_sync.dart).
 */
class TodayWidgetProvider : HomeWidgetProvider() {

  companion object {
    /** The rows of the list, as the launcher shows them. */
    fun rows(baseContext: Context): List<RemoteViews> {
      val context = AppLanguageContext.localized(baseContext)
      val content = contentOf(HomeWidgetPlugin.getData(context), Calendar.getInstance())
      return rows(context, (content as? TodayWidgetContent.Day)?.rows.orEmpty())
    }

    private fun contentOf(data: SharedPreferences, now: Calendar) =
        TodayWidgetPlan.at(
            data.getString(TodayWidgetPlan.KEY_PLAN, null),
            IslandScenes.isoDay(now.time),
        )

    private fun rows(context: Context, entries: List<TodayWidgetContent.Row>) =
        entries.map { entry ->
          RemoteViews(context.packageName, R.layout.today_widget_row).apply {
            setImageViewResource(R.id.today_widget_face, IslandScenes.face(context, entry.figure))
            setTextViewText(R.id.today_widget_title, entry.title)
            val late = entry.kind == TodayWidgetContent.Kind.LATE
            setViewVisibility(R.id.today_widget_late, if (late) View.VISIBLE else View.GONE)
            setViewVisibility(R.id.today_widget_when, if (late) View.GONE else View.VISIBLE)
            setTextViewText(if (late) R.id.today_widget_late else R.id.today_widget_when, entry.time)
            setTextViewText(R.id.today_widget_pet, entry.pet)
            // The list gives the tap to openAppIntent only through this.
            setOnClickFillInIntent(R.id.today_widget_row, Intent())
          }
        }
  }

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
    val day = contentOf(data, now) as? TodayWidgetContent.Day
    val entries = day?.rows.orEmpty()
    val scene = IslandScenes.today(context, data, now.time)

    // The room there is with the phone upright: MIN_WIDTH x MAX_HEIGHT.
    val options = manager.getAppWidgetOptions(widgetId)
    val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0)
    val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0)
    val form = TodayWidgetPlan.form(width, height, entries.size)
    val views = RemoteViews(
        context.packageName,
        when (form) {
          TodayWidgetPlan.Form.PICTURE -> R.layout.today_widget
          TodayWidgetPlan.Form.SIDE -> R.layout.today_widget_side
          TodayWidgetPlan.Form.STRIP -> R.layout.today_widget_strip
        },
    )
    views.setOnClickPendingIntent(android.R.id.background, openAppIntent(context))

    val message = day?.line ?: context.getString(R.string.today_widget_open_app)
    when (form) {
      TodayWidgetPlan.Form.STRIP ->
        bindIslandHead(
            context,
            views,
            R.id.today_widget_top,
            scene,
            low = height < TodayWidgetPlan.STRIP_FULL_FROM,
            title = context.getString(R.string.today_widget_title),
            pill = day?.count?.takeIf { it > 0 }?.toString(),
            pillDescription = message,
        )
      TodayWidgetPlan.Form.SIDE -> {
        // Inside the widget the picture is a card of its own.
        drawPicture(context, views, scene, now, entries, corners = 14f)
        views.setTextViewText(R.id.today_widget_line, message)
      }
      TodayWidgetPlan.Form.PICTURE -> {
        drawPicture(context, views, scene, now, entries)
        views.setTextViewText(R.id.today_widget_message, message)
        bindSingle(views, entries.singleOrNull(), titleLines(width, height))
      }
    }

    // One thing alone, under the picture, is written larger than a row.
    val listed = entries.isNotEmpty() &&
        (form != TodayWidgetPlan.Form.PICTURE || entries.size > 1)
    views.setViewVisibility(R.id.today_widget_list, if (listed) View.VISIBLE else View.GONE)
    if (form == TodayWidgetPlan.Form.PICTURE) {
      views.setViewVisibility(
          R.id.today_widget_message,
          if (entries.isEmpty()) View.VISIBLE else View.GONE,
      )
    }
    views.setPendingIntentTemplate(R.id.today_widget_list, openAppIntent(context))
    WidgetRows.set(
        context,
        views,
        R.id.today_widget_list,
        widgetId,
        WidgetRows.Kind.TODAY,
        if (listed) rows(context, entries) else emptyList(),
    )
    manager.updateAppWidget(widgetId, views)
    WidgetRows.refresh(manager, widgetId, R.id.today_widget_list)
  }

  private fun bindSingle(views: RemoteViews, entry: TodayWidgetContent.Row?, lines: Int) {
    views.setViewVisibility(R.id.today_widget_next, if (entry != null) View.VISIBLE else View.GONE)
    if (entry == null) return
    val late = entry.kind == TodayWidgetContent.Kind.LATE
    views.setViewVisibility(R.id.today_widget_late, if (late) View.VISIBLE else View.GONE)
    views.setViewVisibility(R.id.today_widget_when, if (late) View.GONE else View.VISIBLE)
    views.setTextViewText(if (late) R.id.today_widget_late else R.id.today_widget_when, entry.time)
    views.setTextViewText(R.id.today_widget_title, entry.title)
    views.setTextViewText(R.id.today_widget_pet, entry.pet)
    views.setInt(R.id.today_widget_title, "setMaxLines", lines)
    // A long word («Antiparassitario») still whole on one line.
    views.setTextViewTextSize(
        R.id.today_widget_title,
        TypedValue.COMPLEX_UNIT_SP,
        if (entry.title.length > 13) 16f else 18f,
    )
  }

  private fun drawPicture(
      context: Context,
      views: RemoteViews,
      scene: String,
      now: Calendar,
      entries: List<TodayWidgetContent.Row>,
      corners: Float = 0f,
  ) {
    val minute = now.get(Calendar.HOUR_OF_DAY) * 60 + now.get(Calendar.MINUTE)
    if (Build.VERSION.SDK_INT >= 31) {
      // The launcher picks between the two by itself when the phone changes theme.
      views.setIcon(
          R.id.today_widget_picture,
          "setImageIcon",
          Icon.createWithBitmap(
              TodayWidgetPicture.draw(themed(context, dark = false), scene, minute, entries, corners)),
          Icon.createWithBitmap(
              TodayWidgetPicture.draw(themed(context, dark = true), scene, minute, entries, corners)),
      )
    } else {
      views.setImageViewBitmap(
          R.id.today_widget_picture,
          TodayWidgetPicture.draw(context, scene, minute, entries, corners),
      )
    }
  }

  /** Two lines for a long title where they fit under the picture. */
  private fun titleLines(width: Int, height: Int): Int {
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

  /** Beyond these the faces would hide the arc. */
  private const val MOST_FACES = 4

  fun draw(
      context: Context,
      scene: String,
      minute: Int,
      entries: List<TodayWidgetContent.Row>,
      corners: Float = 0f,
  ): Bitmap {
    val bitmap =
        Bitmap.createBitmap((WIDTH * SCALE).toInt(), (HEIGHT * SCALE).toInt(), Bitmap.Config.ARGB_8888)
    val canvas = Canvas(bitmap)
    canvas.scale(SCALE, SCALE)
    val whole = RectF(0f, 0f, WIDTH, HEIGHT)
    if (corners > 0) {
      canvas.clipPath(Path().apply { addRoundRect(whole, corners, corners, Path.Direction.CW) })
    }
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
    // Each thing of today at its hour; the first one on top of the others.
    val faces = entries.filter { it.minute != null }.take(MOST_FACES)
    val size = if (faces.size > 1) FACE - 2 else FACE
    for (entry in faces.reversed()) {
      val (x, y) = point(TodayWidgetPlan.fractionOf(entry.minute ?: continue))
      put(IslandScenes.face(context, entry.figure), RectF(x - size, y - size, x + size, y + size))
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
