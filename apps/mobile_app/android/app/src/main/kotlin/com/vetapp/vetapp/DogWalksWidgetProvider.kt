package com.vetapp.vetapp

import android.app.ActivityOptions
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray

/**
 * «Passeggiate», the home-screen widget of the owner's animals (owner request 2026-09-29; the island
 * look of 2026-12-24): each with its drawn figure and name, a bell for a new reminder and - dogs
 * only - a paw for a walk.
 *
 * Two forms, by the widget's height ([WalksWidgetPlan]): a strip 4x1 (up to 2 animals and «+N») and,
 * made taller by the owner, a list of up to 4 under the landscape of the season.
 *
 * Both buttons deep-link into the app through home_widget's launch intent
 * (`homewidget://<action>?petId=...`), handled in walk_home_widget.dart:
 *  - `start_walk`   -> opens a new walk for the pet (active_walk_page.dart)
 *  - `new_reminder` -> opens the reminder creation form for the pet
 * walk_home_widget.dart also keeps [KEY_PETS] / [KEY_TOTAL] fresh via
 * `HomeWidget.saveWidgetData`.
 *
 * Active walk (owner request 2026-09-30): while [KEY_ACTIVE_WALK] is set
 * (walk_home_widget.dart mirrors ActiveWalkController into it, throttled) the
 * walking pet shows "In corso/In pausa - km - mm:ss" under its name and one
 * pause/resume button in place of its two and, in the strip, takes all of it.
 * The mm:ss is a Chronometer, so it ticks with no widget updates. Taps:
 *  - the row -> `open_walk` (opens ActiveWalkPage for the pet)
 *  - the pause/resume button -> a broadcast to this provider; [WalkWidgetBridge]
 *    forwards it over a MethodChannel to the live Dart isolate, so the app is
 *    NOT brought to the foreground. If no Flutter engine is alive (process
 *    restarted, activity finished) it falls back to opening the app with
 *    `pause_walk` / `resume_walk`.
 */
class DogWalksWidgetProvider : HomeWidgetProvider() {

  private data class WidgetPet(
      val id: String,
      val name: String,
      val isDog: Boolean,
      val figure: String,
  )

  /** Mirrors the JSON walk_home_widget.dart writes under [KEY_ACTIVE_WALK]. */
  private data class ActiveWalk(
      val petId: String,
      val paused: Boolean,
      val distanceLabel: String,
      val activeSeconds: Long,
      val updatedAtMs: Long,
  )

  companion object {
    private const val KEY_PETS = "dog_walks_widget_pets"
    private const val KEY_TOTAL = "dog_walks_widget_total"
    const val KEY_ACTIVE_WALK = "dog_walks_widget_active_walk"

    /** Broadcast (to this provider) behind the pause/resume button. */
    private const val ACTION_WALK_CONTROL = "com.vetapp.vetapp.WIDGET_WALK_CONTROL"
    private const val EXTRA_COMMAND = "command"
    private const val EXTRA_PET_ID = "petId"

    /**
     * Drops the active-walk data and redraws every widget. Called when the
     * activity finishes (engine and walk tracking die with it), so the widget
     * doesn't keep advertising a walk nobody is tracking any more.
     */
    fun clearActiveWalk(context: Context) {
      val prefs = HomeWidgetPlugin.getData(context)
      if (!prefs.contains(KEY_ACTIVE_WALK)) return
      prefs.edit().remove(KEY_ACTIVE_WALK).apply()
      val manager = AppWidgetManager.getInstance(context)
      val ids = manager.getAppWidgetIds(ComponentName(context, DogWalksWidgetProvider::class.java))
      if (ids.isEmpty()) return
      context.sendBroadcast(
          Intent(context, DogWalksWidgetProvider::class.java).apply {
            action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
          }
      )
    }

    fun controlBroadcast(context: Context, command: String, petId: String): PendingIntent {
      val intent = Intent(context, DogWalksWidgetProvider::class.java).apply {
        action = ACTION_WALK_CONTROL
        putExtra(EXTRA_COMMAND, command)
        putExtra(EXTRA_PET_ID, petId)
      }
      return PendingIntent.getBroadcast(
          context,
          "broadcast:$command:$petId".hashCode(),
          intent,
          PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
      )
    }

    /**
     * Same intent as home_widget's HomeWidgetLaunchIntent (LAUNCH action + data
     * URI, delivered to MainActivity and surfaced to Dart by the plugin), but
     * with a request code unique per (action, pet) instead of a constant 0, so
     * no two pills can ever share (and FLAG_UPDATE_CURRENT overwrite) one
     * PendingIntent.
     */
    fun actionIntent(context: Context, action: String, petId: String): PendingIntent {
      val intent = Intent(context, MainActivity::class.java).apply {
        this.action = HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION
        data = Uri.parse("homewidget://$action?petId=${Uri.encode(petId)}")
      }
      val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
      val requestCode = "$action:$petId".hashCode()

      if (Build.VERSION.SDK_INT < 34) {
        return PendingIntent.getActivity(context, requestCode, intent, flags)
      }
      val options = ActivityOptions.makeBasic()
      if (Build.VERSION.SDK_INT >= 35) {
        options.setPendingIntentCreatorBackgroundActivityStartMode(
            ActivityOptions.MODE_BACKGROUND_ACTIVITY_START_ALLOWED
        )
      } else {
        options.pendingIntentBackgroundActivityStartMode =
            ActivityOptions.MODE_BACKGROUND_ACTIVITY_START_ALLOWED
      }
      return PendingIntent.getActivity(context, requestCode, intent, flags, options.toBundle())
    }
  }

  /** Pause/resume button taps (see [controlBroadcast]) land here. */
  override fun onReceive(context: Context, intent: Intent) {
    if (intent.action == ACTION_WALK_CONTROL) {
      val command = intent.getStringExtra(EXTRA_COMMAND) ?: return
      val petId = intent.getStringExtra(EXTRA_PET_ID) ?: return
      if (!WalkWidgetBridge.send(command, petId)) {
        // No live Dart isolate: best-effort fallback to opening the app (the
        // background-activity-start rules may block this from a receiver).
        try {
          context.startActivity(
              Intent(context, MainActivity::class.java).apply {
                action = HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION
                data = Uri.parse("homewidget://${command}_walk?petId=${Uri.encode(petId)}")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
              }
          )
        } catch (_: Exception) {
        }
      }
      return
    }
    super.onReceive(context, intent)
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

  override fun onDisabled(context: Context) {
    super.onDisabled(context)
    IslandRefresh.setNext(context)
  }

  /** Resizing across the height threshold swaps the strip and the list. */
  override fun onAppWidgetOptionsChanged(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetId: Int,
      newOptions: Bundle,
  ) {
    super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
    render(context, appWidgetManager, appWidgetId, HomeWidgetPlugin.getData(context))
  }

  private fun render(
      baseContext: Context,
      appWidgetManager: AppWidgetManager,
      widgetId: Int,
      widgetData: SharedPreferences,
  ) {
    val context = AppLanguageContext.localized(baseContext)
    val options = appWidgetManager.getAppWidgetOptions(widgetId)
    // MIN_HEIGHT is the height with the phone on its side: what chooses the form, as it always did.
    // Within the form counts the room there is with the phone upright: MIN_WIDTH x MAX_HEIGHT.
    val minHeight = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 0)
    val height = maxOf(minHeight, options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0))
    val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0)
    val list = WalksWidgetPlan.isList(minHeight)
    val scene = IslandScenes.today(context, widgetData)

    val allPets = parsePets(widgetData.getString(KEY_PETS, null))
    val activeWalk = parseActiveWalk(widgetData.getString(KEY_ACTIVE_WALK, null))
        ?.takeIf { walk -> allPets.any { it.id == walk.petId } }
    val pets = when {
      list -> allPets.take(WalksWidgetPlan.LIST_PETS)
      // The strip is too narrow for the walk next to a second pet: the
      // walking one takes all of it.
      activeWalk != null -> allPets.filter { it.id == activeWalk.petId }
      else -> allPets.take(WalksWidgetPlan.STRIP_PETS)
    }
    val total = maxOf(
        allPets.size,
        widgetData.getString(KEY_TOTAL, null)?.toIntOrNull() ?: 0,
    )
    val hidden = total - pets.size

    val views = if (list) {
      listViews(context, scene, pets, activeWalk, height, hidden)
    } else {
      stripViews(context, scene, pets, activeWalk, width, height, hidden)
    }
    views.setTextViewText(R.id.walks_widget_empty, context.getString(R.string.dog_walks_widget_empty))
    show(views, R.id.walks_widget_empty, pets.isEmpty())
    show(views, R.id.walks_widget_animals, pets.isNotEmpty())
    // Tapping anywhere that isn't a button (background, empty state, a
    // row's name/figure, "+N") just opens the app.
    views.setOnClickPendingIntent(android.R.id.background, openAppIntent(context))
    appWidgetManager.updateAppWidget(widgetId, views)
  }

  private fun listViews(
      context: Context,
      scene: String,
      pets: List<WidgetPet>,
      walk: ActiveWalk?,
      height: Int,
      hidden: Int,
  ): RemoteViews {
    val views = RemoteViews(context.packageName, R.layout.walks_widget_list)
    val layout = WalksWidgetPlan.list(height, pets.size, hidden)
    views.removeAllViews(R.id.walks_widget_top)
    if (layout.head != WalksWidgetPlan.Head.NONE) {
      val head = RemoteViews(
          context.packageName,
          if (layout.head == WalksWidgetPlan.Head.FULL) R.layout.walks_widget_head
          else R.layout.walks_widget_head_low,
      )
      head.setImageViewResource(R.id.walks_widget_picture, IslandScenes.picture(context, "head", scene))
      head.setTextViewText(R.id.walks_widget_title, context.getString(R.string.dog_walks_widget_title))
      val onSky = IslandScenes.color(context, "on_sky", scene)
      if (Build.VERSION.SDK_INT >= 31) {
        head.setColor(R.id.walks_widget_title, "setTextColor", onSky)
      } else {
        head.setTextColor(R.id.walks_widget_title, context.getColor(onSky))
      }
      show(head, R.id.walks_widget_more, hidden > 0)
      if (hidden > 0) {
        head.setTextViewText(
            R.id.walks_widget_more,
            context.getString(R.string.dog_walks_widget_more, hidden),
        )
      }
      views.addView(R.id.walks_widget_top, head)
    }

    views.removeAllViews(R.id.walks_widget_animals)
    for (pet in pets) {
      val row = RemoteViews(
          context.packageName,
          if (layout.fixedRows) R.layout.walks_widget_row else R.layout.walks_widget_row_tight,
      )
      bindPet(context, row, scene, pet, walk?.takeIf { it.petId == pet.id })
      if (!layout.fixedRows) {
        row.setTextViewTextSize(R.id.walks_widget_name, TypedValue.COMPLEX_UNIT_SP, 14f)
        row.setTextViewTextSize(R.id.walks_widget_status, TypedValue.COMPLEX_UNIT_SP, 12f)
      }
      views.addView(R.id.walks_widget_animals, row)
    }
    return views
  }

  private fun stripViews(
      context: Context,
      scene: String,
      pets: List<WidgetPet>,
      walk: ActiveWalk?,
      width: Int,
      height: Int,
      hidden: Int,
  ): RemoteViews {
    val views = RemoteViews(context.packageName, R.layout.walks_widget_strip)
    val layout = WalksWidgetPlan.strip(width, height)
    views.setImageViewResource(R.id.walks_widget_picture, IslandScenes.picture(context, "side", scene))
    show(views, R.id.walks_widget_side, layout.picture)
    show(views, R.id.walks_widget_more, layout.picture && hidden > 0)
    show(views, R.id.walks_widget_more_plain, !layout.picture && hidden > 0)
    if (hidden > 0) {
      for (more in intArrayOf(R.id.walks_widget_more, R.id.walks_widget_more_plain)) {
        views.setTextViewText(more, "+$hidden")
        views.setContentDescription(more, context.getString(R.string.dog_walks_widget_more, hidden))
      }
    }

    views.removeAllViews(R.id.walks_widget_animals)
    for (pet in pets) {
      val slot = RemoteViews(
          context.packageName,
          when {
            walk != null -> R.layout.walks_widget_slot_walk
            layout.nameBelow -> R.layout.walks_widget_slot
            else -> R.layout.walks_widget_slot_low
          },
      )
      bindPet(context, slot, scene, pet, walk)
      views.addView(R.id.walks_widget_animals, slot)
    }
    return views
  }

  private fun bindPet(
      context: Context,
      views: RemoteViews,
      scene: String,
      pet: WidgetPet,
      walk: ActiveWalk?,
  ) {
    views.setImageViewResource(R.id.walks_widget_face, IslandScenes.face(context, pet.figure))
    views.setTextViewText(R.id.walks_widget_name, pet.name)
    if (walk != null) {
      bindActiveWalk(context, views, scene, pet, walk)
      return
    }

    show(views, R.id.walks_widget_reminder, true)
    views.setImageViewResource(
        R.id.walks_widget_reminder_circle,
        IslandScenes.picture(context, "button_quiet", scene),
    )
    views.setContentDescription(
        R.id.walks_widget_reminder,
        "${context.getString(R.string.dog_walks_widget_reminder_cd)}, ${pet.name}",
    )
    views.setOnClickPendingIntent(
        R.id.walks_widget_reminder,
        actionIntent(context, "new_reminder", pet.id),
    )

    // The walk shortcut only makes sense for dogs.
    if (!pet.isDog) return
    show(views, R.id.walks_widget_walk, true)
    views.setImageViewResource(
        R.id.walks_widget_walk_circle,
        IslandScenes.picture(context, "button_accent", scene),
    )
    views.setContentDescription(
        R.id.walks_widget_walk,
        "${context.getString(R.string.dog_walks_widget_walk_cd)}, ${pet.name}",
    )
    views.setOnClickPendingIntent(R.id.walks_widget_walk, actionIntent(context, "start_walk", pet.id))
  }

  /** Walking pet: live status under the name, pause/resume button, tap-to-open. */
  private fun bindActiveWalk(
      context: Context,
      views: RemoteViews,
      scene: String,
      pet: WidgetPet,
      walk: ActiveWalk,
  ) {
    val now = System.currentTimeMillis()
    val elapsedMs = walk.activeSeconds * 1000 +
        if (walk.paused) 0L else maxOf(0L, now - walk.updatedAtMs)
    val format = context.getString(
        if (walk.paused) R.string.dog_walks_widget_walk_paused
        else R.string.dog_walks_widget_walk_running,
        walk.distanceLabel,
    )
    show(views, R.id.walks_widget_status, true)
    // A stopped chronometer (paused) shows the value as of setChronometer time.
    views.setChronometer(
        R.id.walks_widget_status,
        SystemClock.elapsedRealtime() - elapsedMs,
        format,
        !walk.paused,
    )
    views.setOnClickPendingIntent(R.id.walks_widget_animal, actionIntent(context, "open_walk", pet.id))
    views.setContentDescription(
        R.id.walks_widget_status,
        context.getString(R.string.dog_walks_widget_open_walk_cd),
    )

    val command = if (walk.paused) "resume" else "pause"
    show(views, R.id.walks_widget_pause, true)
    views.setImageViewResource(
        R.id.walks_widget_pause_circle,
        IslandScenes.picture(context, "button_accent", scene),
    )
    views.setImageViewResource(
        R.id.walks_widget_pause_icon,
        if (walk.paused) R.drawable.isola_ic_play else R.drawable.isola_ic_pause,
    )
    views.setContentDescription(
        R.id.walks_widget_pause,
        context.getString(
            if (walk.paused) R.string.dog_walks_widget_resume_cd else R.string.dog_walks_widget_pause_cd
        ),
    )
    views.setOnClickPendingIntent(
        R.id.walks_widget_pause,
        if (WalkWidgetBridge.isAvailable) {
          controlBroadcast(context, command, pet.id)
        } else {
          actionIntent(context, "${command}_walk", pet.id)
        },
    )
  }

  private fun show(views: RemoteViews, id: Int, visible: Boolean) =
      views.setViewVisibility(id, if (visible) View.VISIBLE else View.GONE)

  private fun parseActiveWalk(json: String?): ActiveWalk? {
    if (json.isNullOrEmpty()) return null
    return try {
      val entry = org.json.JSONObject(json)
      val petId = entry.optString("petId")
      if (petId.isEmpty()) return null
      ActiveWalk(
          petId = petId,
          paused = entry.optBoolean("paused", false),
          distanceLabel = entry.optString("distanceLabel", "0,0 km"),
          activeSeconds = entry.optLong("activeSeconds", 0L),
          updatedAtMs = entry.optLong("updatedAtMs", System.currentTimeMillis()),
      )
    } catch (_: Exception) {
      null
    }
  }

  /** Mirrors the shape walk_home_widget.dart's `syncPetsToHomeWidget` writes. */
  private fun parsePets(json: String?): List<WidgetPet> {
    if (json.isNullOrEmpty()) return emptyList()

    return try {
      val array = JSONArray(json)
      (0 until array.length()).mapNotNull { i ->
        val entry = array.optJSONObject(i) ?: return@mapNotNull null
        val id = entry.optString("id")
        if (id.isEmpty()) return@mapNotNull null
        val name = entry.optString("name", "")
        val isDog = if (entry.has("isDog")) {
          entry.optBoolean("isDog", false)
        } else {
          entry.optString("species", "").trim().equals("cane", ignoreCase = true)
        }
        WidgetPet(id = id, name = name, isDog = isDog, figure = entry.optString("figure", "paw"))
      }
    } catch (_: Exception) {
      emptyList()
    }
  }
}

/**
 * Opens the app on the page it was. Names the activity itself: with the holiday icons of the
 * francesco flavor the launcher's entry changes during the year (SeasonalIcon.kt).
 */
internal fun openAppIntent(context: Context): PendingIntent =
    PendingIntent.getActivity(
        context,
        0,
        Intent(context, MainActivity::class.java)
            .setAction(Intent.ACTION_MAIN)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )
