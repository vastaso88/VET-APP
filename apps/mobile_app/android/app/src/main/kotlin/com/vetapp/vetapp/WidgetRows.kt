package com.vetapp.vetapp

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.widget.RemoteViews
import android.widget.RemoteViewsService

/**
 * The rows of a widget's list, that scrolls.
 *
 * From Android 12 they are handed to the launcher with the widget itself: they show at once, also on
 * phones that stop the services of closed apps. Before, Android asks [WidgetRowsService] for them.
 * All the rows of a list have the same layout.
 */
internal object WidgetRows {
  enum class Kind { PETS, TODAY }

  private const val EXTRA_KIND = "kind"

  /** Call before `updateAppWidget`, and [refresh] after it. */
  fun set(
      context: Context,
      views: RemoteViews,
      listId: Int,
      widgetId: Int,
      kind: Kind,
      rows: List<RemoteViews>,
  ) {
    if (Build.VERSION.SDK_INT >= 31) {
      val items = RemoteViews.RemoteCollectionItems.Builder().setViewTypeCount(1)
      rows.forEachIndexed { index, row -> items.addItem(index.toLong(), row) }
      views.setRemoteAdapter(listId, items.build())
      return
    }
    val intent = Intent(context, WidgetRowsService::class.java)
        .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
        .putExtra(EXTRA_KIND, kind.name)
    // Extras do not tell two intents apart, and Android keeps one list for each intent.
    intent.data = Uri.parse(intent.toUri(Intent.URI_INTENT_SCHEME))
    @Suppress("DEPRECATION")
    views.setRemoteAdapter(listId, intent)
  }

  fun refresh(manager: AppWidgetManager, widgetId: Int, listId: Int) {
    if (Build.VERSION.SDK_INT >= 31) return
    @Suppress("DEPRECATION")
    manager.notifyAppWidgetViewDataChanged(widgetId, listId)
  }

  fun kindOf(intent: Intent): Kind = Kind.valueOf(intent.getStringExtra(EXTRA_KIND) ?: Kind.PETS.name)
}

/** Gives the launcher the rows of a widget, read again at each change. Before Android 12 only. */
class WidgetRowsService : RemoteViewsService() {
  override fun onGetViewFactory(intent: Intent): RemoteViewsFactory =
      Factory(applicationContext, WidgetRows.kindOf(intent))

  private class Factory(private val context: Context, private val kind: WidgetRows.Kind) :
      RemoteViewsFactory {
    private var rows: List<RemoteViews> = emptyList()

    override fun onCreate() = Unit

    override fun onDataSetChanged() {
      rows = when (kind) {
        WidgetRows.Kind.PETS -> DogWalksWidgetProvider.rows(context)
        WidgetRows.Kind.TODAY -> TodayWidgetProvider.rows(context)
      }
    }

    override fun onDestroy() = Unit

    override fun getCount(): Int = rows.size

    // The list can shrink between the count and the question.
    override fun getViewAt(position: Int): RemoteViews? = rows.getOrNull(position)

    override fun getLoadingView(): RemoteViews? = null

    override fun getViewTypeCount(): Int = 1

    override fun getItemId(position: Int): Long = position.toLong()

    override fun hasStableIds(): Boolean = false
  }
}
