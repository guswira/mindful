package com.guswira.mindful.widgets

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import com.guswira.mindful.MainActivity
import com.guswira.mindful.R
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Full-width (4x1) today's spending widget: what was spent today, a bar of
 * the daily budget used (when one is set) and a round "Add spending"
 * button that opens the app's AddMoneySheet. Black and white, straight on
 * the wallpaper with no side padding, so it lines up with a list
 * launcher's icon column. Data
 * is written already formatted by `widget_service.dart`. See SPEC.md Home
 * and Lock Screen Widgets.
 */
class MindfulBudgetWidget : AppWidgetProvider() {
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
    val prefs = HomeWidgetPlugin.getData(context)
    val views = RemoteViews(context.packageName, R.layout.mindful_budget_widget)

    views.setTextViewText(
        R.id.budget_label, prefs.getString("labelTodaySpending", null) ?: "Today's spending")
    views.setContentDescription(
        R.id.budget_add_spending,
        prefs.getString("labelAddSpending", null) ?: "Add spending",
    )

    // Saved on an earlier day: nothing can have been spent today without
    // the app writing fresh data, so today starts at 0.
    val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
    val isToday = prefs.getString("spendingDate", null) == today
    val currency = prefs.getString("spendingCurrency", null) ?: ""
    views.setTextViewText(
        R.id.budget_remaining,
        if (isToday) prefs.getString("todaySpending", null) ?: "$currency 0"
        else "$currency 0".trim(),
    )

    val hasDailyBudget = prefs.getBoolean("dailyBudgetSet", false)
    views.setViewVisibility(
        R.id.budget_progress, if (hasDailyBudget) View.VISIBLE else View.GONE)
    views.setProgressBar(
        R.id.budget_progress,
        100,
        if (isToday) prefs.getInt("dailyUsedPercent", 0) else 0,
        false,
    )

    views.setOnClickPendingIntent(
        R.id.budget_info,
        HomeWidgetLaunchIntent.getActivity(
            context, MainActivity::class.java, Uri.parse("mindful://home/money")),
    )
    views.setOnClickPendingIntent(
        R.id.budget_add_spending,
        HomeWidgetLaunchIntent.getActivity(
            context, MainActivity::class.java, Uri.parse("mindful://add-spending")),
    )
    appWidgetManager.updateAppWidget(widgetId, views)
  }
}
