package com.guswira.mindful.widgets

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import com.guswira.mindful.MainActivity
import com.guswira.mindful.R
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin

/**
 * Black and white take on [MindfulMediumWidget]: the same todo and routine
 * lists and taps, stacked — Todo on top, Routines below — straight on the
 * wallpaper with no side padding, in launcher-styled rows (bare icon on
 * the edge, label where app labels start — widget_mono_*_row.xml, sizes
 * in dimens.xml); every accent and routine color drawn white
 * ([EXTRA_MONOCHROME]). The pencil sits in the Routines header. Todo is
 * hidden when no task is due. See SPEC.md
 * Home and Lock Screen Widgets.
 */
class MindfulMonoWidget : AppWidgetProvider() {
  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
  ) {
    for (widgetId in appWidgetIds) {
      updateWidget(context, appWidgetManager, widgetId)
    }
  }

  private fun updateWidget(
      context: Context,
      appWidgetManager: AppWidgetManager,
      widgetId: Int,
  ) {
    val views = RemoteViews(context.packageName, R.layout.mindful_mono_widget)
    val prefs = HomeWidgetPlugin.getData(context)

    val habitsDone = prefs.getInt("habitsDone", 0)
    val habitsTotal = prefs.getInt("habitsTotal", 0)
    val tasksDone = prefs.getInt("tasksDone", 0)
    val tasksTotal = prefs.getInt("tasksTotal", 0)

    views.setTextViewText(
        R.id.mono_habits_label, prefs.getString("labelHabits", null) ?: "Routines")
    views.setTextViewText(R.id.mono_tasks_label, prefs.getString("labelTasks", null) ?: "Todo")
    views.setTextViewText(
        R.id.mono_habits_count,
        prefs.getString("labelHabitsCount", null) ?: "$habitsDone/$habitsTotal done",
    )
    views.setTextViewText(
        R.id.mono_tasks_count,
        prefs.getString("labelTasksCount", null) ?: "$tasksDone/$tasksTotal done",
    )

    val tasksVisibility = if (tasksTotal > 0) View.VISIBLE else View.GONE
    views.setViewVisibility(R.id.mono_tasks_section, tasksVisibility)
    views.setViewVisibility(R.id.mono_sections_divider, tasksVisibility)

    // A unique `data` URI per call keeps the system from serving a cached
    // factory with stale rows — see MindfulMediumWidget.
    val tasksIntent =
        Intent(context, TaskWidgetService::class.java).apply {
          putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
          putExtra("tasksJson", prefs.getString("tasks", "[]") ?: "[]")
          putExtra(EXTRA_MONOCHROME, true)
          data = Uri.parse("widget://mono/tasks/$widgetId/${System.currentTimeMillis()}")
        }
    views.setRemoteAdapter(R.id.mono_tasks_list, tasksIntent)

    val habitsIntent =
        Intent(context, HabitWidgetService::class.java).apply {
          putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
          putExtra("habitsJson", prefs.getString("habits", "[]") ?: "[]")
          putExtra(EXTRA_MONOCHROME, true)
          data = Uri.parse("widget://mono/habits/$widgetId/${System.currentTimeMillis()}")
        }
    views.setRemoteAdapter(R.id.mono_habits_list, habitsIntent)

    // Rows can only be tapped through a mutable template on their list —
    // see launchTemplatePendingIntent.
    views.setPendingIntentTemplate(
        R.id.mono_tasks_list,
        launchTemplatePendingIntent(context, requestCode = 4),
    )
    views.setPendingIntentTemplate(
        R.id.mono_habits_list,
        launchTemplatePendingIntent(context, requestCode = 5),
    )

    views.setOnClickPendingIntent(
        R.id.mono_pencil_btn,
        HomeWidgetLaunchIntent.getActivity(
            context, MainActivity::class.java, Uri.parse("mindful://open-write-sheet")),
    )

    appWidgetManager.updateAppWidget(widgetId, views)
    appWidgetManager.notifyAppWidgetViewDataChanged(widgetId, R.id.mono_tasks_list)
    appWidgetManager.notifyAppWidgetViewDataChanged(widgetId, R.id.mono_habits_list)
  }
}
