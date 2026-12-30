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
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray

/**
 * «I miei Pet», the home-screen widget of the owner's animals (owner requests 2026-09-29 and
 * 2026-12-28; the island look of 2026-12-24): a list that scrolls, under the landscape of the season,
 * each animal with its drawn figure and name, a new chat, a bell for a new reminder and - dogs only -
 * a paw for a walk. 4x2 at least; the height only decides how much landscape there is
 * ([WalksWidgetPlan]).
 *
 * The buttons deep-link into the app through home_widget's launch intent
 * (`homewidget://<action>?petId=...`), handled in walk_home_widget.dart:
 *  - `start_walk`   -> opens a new walk for the pet (active_walk_page.dart)
 *  - `new_reminder` -> opens the reminder creation form for the pet
 *  - `new_chat`     -> starts a chat about the pet, or leads to its chats when there is no room
 * walk_home_widget.dart also keeps [KEY_PETS] fresh via `HomeWidget.saveWidgetData`.
 *
 * Active walk (owner request 2026-09-30): while [KEY_ACTIVE_WALK] is set
 * (walk_home_widget.dart mirrors ActiveWalkController into it, throttled) the
 * walking pet leaves the list and stays above it, where it is always in sight: "In corso/In pausa -
 * km - mm:ss" under its name and one pause/resume button in place of its own. Only out of the list
 * can a button send a broadcast instead of opening the app.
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
    fun actionIntent(context: Context, action: String, petId: String): PendingIntent =
        launchIntent(
            context,
            "$action:$petId".hashCode(),
            Intent(context, MainActivity::class.java)
                .setAction(HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION)
                .setData(actionUri(action, petId)),
            PendingIntent.FLAG_IMMUTABLE,
        )

    /**
     * What a tap in the list opens: the buttons of a row can only add to it which action and which
     * animal ([fillIn]). Mutable for that, and closed to anyone else: it names the activity.
     */
    private fun rowsIntent(context: Context): PendingIntent =
        launchIntent(
            context,
            "rows".hashCode(),
            Intent(context, MainActivity::class.java)
                .setAction(HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION),
            if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0,
        )

    private fun fillIn(action: String, petId: String) = Intent().setData(actionUri(action, petId))

    private fun actionUri(action: String, petId: String): Uri =
        Uri.parse("homewidget://$action?petId=${Uri.encode(petId)}")

    private fun launchIntent(
        context: Context,
        requestCode: Int,
        intent: Intent,
        mutability: Int,
    ): PendingIntent {
      val flags = PendingIntent.FLAG_UPDATE_CURRENT or mutability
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

    /** The rows of the list, as the launcher shows them: all the animals but the walking one. */
    fun rows(baseContext: Context): List<RemoteViews> {
      val context = AppLanguageContext.localized(baseContext)
      val data = HomeWidgetPlugin.getData(context)
      val walk = parseActiveWalk(data.getString(KEY_ACTIVE_WALK, null))
      return rows(
          context,
          IslandScenes.today(context, data),
          parsePets(data.getString(KEY_PETS, null)).filter { it.id != walk?.petId },
      )
    }

    private fun rows(context: Context, scene: String, pets: List<WidgetPet>): List<RemoteViews> =
        pets.map { pet ->
          RemoteViews(context.packageName, R.layout.walks_widget_row).also {
            bindPet(context, it, scene, pet)
          }
        }

    private fun bindPet(context: Context, views: RemoteViews, scene: String, pet: WidgetPet) {
      views.setImageViewResource(R.id.walks_widget_face, IslandScenes.face(context, pet.figure))
      views.setTextViewText(R.id.walks_widget_name, pet.name)
      // Outside the buttons the app opens on the page it was.
      views.setOnClickFillInIntent(R.id.walks_widget_animal, Intent())

      fun button(id: Int, circle: Int, look: String, description: Int, action: String) {
        show(views, id, true)
        views.setImageViewResource(circle, IslandScenes.picture(context, look, scene))
        views.setContentDescription(id, "${context.getString(description)}, ${pet.name}")
        views.setOnClickFillInIntent(id, fillIn(action, pet.id))
      }
      button(
          R.id.walks_widget_chat,
          R.id.walks_widget_chat_circle,
          "button_quiet",
          R.string.dog_walks_widget_chat_cd,
          "new_chat",
      )
      button(
          R.id.walks_widget_reminder,
          R.id.walks_widget_reminder_circle,
          "button_quiet",
          R.string.dog_walks_widget_reminder_cd,
          "new_reminder",
      )
      // The walk shortcut only makes sense for dogs. Said for the others too: scrolling, the row of
      // a dog is used again for a cat.
      if (!pet.isDog) {
        show(views, R.id.walks_widget_walk, false)
      } else {
        button(
            R.id.walks_widget_walk,
            R.id.walks_widget_walk_circle,
            "button_accent",
            R.string.dog_walks_widget_walk_cd,
            "start_walk",
        )
      }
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
    // MAX_HEIGHT is the height with the phone upright.
    val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0)
    val scene = IslandScenes.today(context, widgetData)

    val pets = parsePets(widgetData.getString(KEY_PETS, null))
    val walk = parseActiveWalk(widgetData.getString(KEY_ACTIVE_WALK, null))
    val walking = pets.firstOrNull { it.id == walk?.petId }

    val views = RemoteViews(context.packageName, R.layout.walks_widget_list)
    val head = WalksWidgetPlan.head(height)
    if (head == WalksWidgetPlan.Head.NONE) {
      views.removeAllViews(R.id.walks_widget_top)
    } else {
      bindIslandHead(
          context,
          views,
          R.id.walks_widget_top,
          scene,
          low = head == WalksWidgetPlan.Head.LOW,
          title = context.getString(R.string.dog_walks_widget_title),
      )
    }

    views.removeAllViews(R.id.walks_widget_walking)
    if (walk != null && walking != null) {
      val row = RemoteViews(context.packageName, R.layout.walks_widget_row)
      row.setImageViewResource(R.id.walks_widget_face, IslandScenes.face(context, walking.figure))
      row.setTextViewText(R.id.walks_widget_name, walking.name)
      bindActiveWalk(context, row, scene, walking, walk)
      views.addView(R.id.walks_widget_walking, row)
    }

    views.setTextViewText(R.id.walks_widget_empty, context.getString(R.string.dog_walks_widget_empty))
    show(views, R.id.walks_widget_empty, pets.isEmpty())
    show(views, R.id.walks_widget_animals, pets.isNotEmpty())
    views.setPendingIntentTemplate(R.id.walks_widget_animals, rowsIntent(context))
    WidgetRows.set(
        context,
        views,
        R.id.walks_widget_animals,
        widgetId,
        WidgetRows.Kind.PETS,
        rows(context, scene, pets.filter { it.id != walking?.id }),
    )
    // Tapping anywhere that isn't an animal just opens the app.
    views.setOnClickPendingIntent(android.R.id.background, openAppIntent(context))
    appWidgetManager.updateAppWidget(widgetId, views)
    WidgetRows.refresh(appWidgetManager, widgetId, R.id.walks_widget_animals)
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

/** Puts the landscape of the season into [container], with [title] and, if any, a [pill] by it. */
internal fun bindIslandHead(
    context: Context,
    views: RemoteViews,
    container: Int,
    scene: String,
    low: Boolean,
    title: String,
    pill: String? = null,
    pillDescription: String? = null,
) {
  val head = RemoteViews(
      context.packageName,
      if (low) R.layout.walks_widget_head_low else R.layout.walks_widget_head,
  )
  head.setImageViewResource(R.id.walks_widget_picture, IslandScenes.picture(context, "head", scene))
  head.setTextViewText(R.id.walks_widget_title, title)
  val onSky = IslandScenes.color(context, "on_sky", scene)
  if (Build.VERSION.SDK_INT >= 31) {
    head.setColor(R.id.walks_widget_title, "setTextColor", onSky)
  } else {
    head.setTextColor(R.id.walks_widget_title, context.getColor(onSky))
  }
  head.setViewVisibility(R.id.walks_widget_more, if (pill != null) View.VISIBLE else View.GONE)
  if (pill != null) {
    head.setTextViewText(R.id.walks_widget_more, pill)
    head.setContentDescription(R.id.walks_widget_more, pillDescription)
  }
  views.removeAllViews(container)
  views.addView(container, head)
}
