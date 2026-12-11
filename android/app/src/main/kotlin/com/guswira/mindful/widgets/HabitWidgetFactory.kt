package com.guswira.mindful.widgets

import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.net.Uri
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import androidx.core.content.ContextCompat
import com.guswira.mindful.R
import org.json.JSONArray

/** One habit row's worth of the `habits` JSON `widget_service.dart` saves. */
private data class HabitEntry(
    val id: String,
    val name: String,
    val icon: String,
    val color: String?,
    val actions: List<String>,
    val isCompleted: Boolean,
)

/**
 * Renders one row per habit for the medium widget's habits list — a name
 * and icon, plus either a checkmark (done) or up to 2 action pills. Tapping
 * a pill opens the app and logs that action (`navigateFromWidgetUri` on the
 * Dart side does the logging). A habit with no actions shows an empty
 * checkbox instead, and tapping it logs the habit as plain "done". Tapping
 * a done habit's checkmark undoes it (`unlog-habit`). Tapping the rest of
 * an actionless row opens that habit's detail screen. With the
 * `monochrome` extra ([MindfulMonoWidget]) rows use the launcher-styled
 * widget_mono_habit_row and everything is white instead of the routine's
 * color. See SPEC.md Home and Lock Screen Widgets.
 */
class HabitWidgetFactory(
    private val context: Context,
    intent: Intent,
) : RemoteViewsService.RemoteViewsFactory {
  private val habitsJson = intent.getStringExtra("habitsJson") ?: "[]"
  private val monochrome = intent.getBooleanExtra(EXTRA_MONOCHROME, false)
  private var habits: List<HabitEntry> = emptyList()

  override fun onCreate() {}

  override fun onDataSetChanged() {
    habits = parseHabits(habitsJson)
  }

  override fun onDestroy() {}

  override fun getCount(): Int = habits.size

  override fun getViewAt(position: Int): RemoteViews {
    val habit = habits[position]
    val views =
        RemoteViews(
            context.packageName,
            if (monochrome) R.layout.widget_mono_habit_row else R.layout.widget_habit_row,
        )
    // The user's color for this routine tints its icon, pills and check —
    // white on the black and white widget. The shapes are white at alpha,
    // so white keeps their translucency.
    val color =
        if (monochrome) Color.WHITE
        else routineColor(habit.color, ContextCompat.getColor(context, R.color.widget_habit_accent))
    showRoutineIcon(views, habit, color)
    views.setInt(R.id.habit_icon_background, "setColorFilter", color)
    views.setInt(R.id.habit_check, "setColorFilter", color)
    views.setTextViewText(R.id.habit_name, habit.name)
    views.removeAllViews(R.id.action_buttons)

    if (habit.actions.isEmpty()) {
      // No custom actions to log from a pill — tapping the row instead
      // opens the habit's own detail screen, same as a task row does.
      val fillInIntent =
          Intent().apply {
            data = Uri.parse("mindful://open-habit?habitId=${habit.id}")
          }
      views.setOnClickFillInIntent(R.id.habit_row_root, fillInIntent)
    }

    if (habit.isCompleted) {
      views.setViewVisibility(R.id.habit_check, View.VISIBLE)
      views.setImageViewResource(R.id.habit_check, R.drawable.ic_widget_check_habit)
      // Tapping the filled check undoes today's log (with or without
      // actions) — the pills come back once the widget redraws.
      val fillInIntent =
          Intent().apply { data = Uri.parse("mindful://unlog-habit?habitId=${habit.id}") }
      views.setOnClickFillInIntent(R.id.habit_check, fillInIntent)
    } else if (habit.actions.isEmpty()) {
      // No pill to log from — an empty checkbox logs it as plain "done"
      // (a `log-habit` with no action_label). Its own fill-in intent takes
      // precedence over the row's `open-habit` one for taps on it.
      views.setViewVisibility(R.id.habit_check, View.VISIBLE)
      views.setImageViewResource(R.id.habit_check, R.drawable.ic_widget_circle_habit_todo)
      val fillInIntent =
          Intent().apply { data = Uri.parse("mindful://log-habit?habitId=${habit.id}") }
      views.setOnClickFillInIntent(R.id.habit_check, fillInIntent)
    } else {
      views.setViewVisibility(R.id.habit_check, View.GONE)
      for (action in habit.actions.take(2)) {
        val pill = RemoteViews(context.packageName, R.layout.widget_action_pill)
        pill.setTextViewText(R.id.pill_label, action)
        pill.setTextColor(R.id.pill_label, color)
        if (monochrome) {
          // In step with the launcher-sized row text.
          pill.setTextViewTextSize(R.id.pill_label, TypedValue.COMPLEX_UNIT_SP, 14f)
        }
        pill.setInt(R.id.pill_background, "setColorFilter", color)
        // A view inside a RemoteViewsService-backed list can't use
        // setOnClickPendingIntent (silently ignored) — only a fill-in
        // intent merged into the ListView's PendingIntentTemplate, set
        // once in MindfulMediumWidget.
        val fillInIntent =
            Intent().apply {
              data =
                  Uri.parse(
                      "mindful://log-habit?habitId=${habit.id}&action_label=$action",
                  )
            }
        pill.setOnClickFillInIntent(R.id.pill_label, fillInIntent)
        views.addView(R.id.action_buttons, pill)
      }
    }
    return views
  }

  /** The preset's flat icon in [color], else the emoji itself. */
  private fun showRoutineIcon(views: RemoteViews, habit: HabitEntry, color: Int) {
    val iconRes = routineIconRes(habit.icon)
    if (iconRes == null) {
      views.setViewVisibility(R.id.habit_icon_image, View.GONE)
      views.setViewVisibility(R.id.habit_icon, View.VISIBLE)
      views.setTextViewText(R.id.habit_icon, habit.icon)
      return
    }
    views.setViewVisibility(R.id.habit_icon, View.GONE)
    views.setViewVisibility(R.id.habit_icon_image, View.VISIBLE)
    views.setImageViewResource(R.id.habit_icon_image, iconRes)
    views.setInt(R.id.habit_icon_image, "setColorFilter", color)
  }

  override fun getLoadingView(): RemoteViews? = null

  override fun getViewTypeCount(): Int = 1

  override fun getItemId(position: Int): Long = position.toLong()

  override fun hasStableIds(): Boolean = true

  private fun parseHabits(json: String): List<HabitEntry> {
    val array = JSONArray(json)
    return (0 until array.length()).map { i ->
      val obj = array.getJSONObject(i)
      val actionsArray = obj.optJSONArray("actions")
      val actions =
          if (actionsArray == null) {
            emptyList()
          } else {
            (0 until actionsArray.length()).map { actionsArray.getString(it) }
          }
      HabitEntry(
          id = obj.getString("id"),
          name = obj.getString("name"),
          icon = obj.getString("icon"),
          color = obj.optString("color").ifEmpty { null },
          actions = actions,
          isCompleted = obj.optBoolean("isCompleted", false),
      )
    }
  }
}
