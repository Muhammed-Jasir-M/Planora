package com.example.planora

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject

class PlanoraTodayWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        private const val PREFS_NAME = "PlanoraWidgetPrefs"
        private const val KEY_PAYLOAD = "today_payload"

        fun saveAndRefresh(context: Context, payloadJson: String) {
            context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putString(KEY_PAYLOAD, payloadJson)
                .apply()

            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, PlanoraTodayWidgetProvider::class.java)
            val ids = manager.getAppWidgetIds(component)
            for (id in ids) {
                updateWidget(context, manager, id)
            }
        }

        private fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val views = RemoteViews(context.packageName, R.layout.planora_today_widget)
            val raw = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .getString(KEY_PAYLOAD, null)

            var completed = 0
            var total = 0
            val taskLines = mutableListOf<String>()

            if (!raw.isNullOrBlank()) {
                try {
                    val json = JSONObject(raw)
                    completed = json.optInt("completed", 0)
                    total = json.optInt("total", 0)
                    val tasks = json.optJSONArray("tasks")
                    if (tasks != null) {
                        for (i in 0 until minOf(4, tasks.length())) {
                            val item = tasks.optJSONObject(i) ?: continue
                            val title = item.optString("title", "").trim()
                            val time = item.optString("time", "").trim()
                            if (title.isNotEmpty()) {
                                taskLines.add(if (time.isNotEmpty()) "• $title ($time)" else "• $title")
                            }
                        }
                    }
                } catch (_: Exception) {
                }
            }

            views.setTextViewText(R.id.widget_progress, "$completed of $total done")

            val rowIds = listOf(
                R.id.widget_task_1,
                R.id.widget_task_2,
                R.id.widget_task_3,
                R.id.widget_task_4
            )
            if (taskLines.isEmpty()) {
                views.setViewVisibility(R.id.widget_empty, View.VISIBLE)
                for (id in rowIds) {
                    views.setViewVisibility(id, View.GONE)
                }
            } else {
                views.setViewVisibility(R.id.widget_empty, View.GONE)
                for (i in rowIds.indices) {
                    if (i < taskLines.size) {
                        views.setTextViewText(rowIds[i], taskLines[i])
                        views.setViewVisibility(rowIds[i], View.VISIBLE)
                    } else {
                        views.setViewVisibility(rowIds[i], View.GONE)
                    }
                }
            }

            val openIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val openPending = PendingIntent.getActivity(
                context,
                0,
                openIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, openPending)

            val addIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra("planora_action", "new_task")
            }
            val addPending = PendingIntent.getActivity(
                context,
                1,
                addIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_add_button, addPending)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
