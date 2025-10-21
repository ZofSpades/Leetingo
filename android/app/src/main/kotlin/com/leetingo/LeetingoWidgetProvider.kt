package com.leetingo

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import android.app.PendingIntent
import android.content.Intent

class LeetingoWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    private fun updateAppWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int
    ) {
        // Get data from shared preferences
        val widgetData = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
        val views = RemoteViews(context.packageName, R.layout.leetingo_widget_layout)

        // Get data from shared preferences
        val streak = widgetData.getInt("streak", 0)
        val isCompleted = widgetData.getBoolean("isCompleted", false)
        val totalSolved = widgetData.getInt("totalSolved", 0)
        val username = widgetData.getString("username", "User") ?: "User"

        // Update widget UI with dynamic emoji
        val emoji = if (isCompleted) "✅" else "⚠️"
        val streakText = if (streak == 1) "$streak day streak" else "$streak days streak"
        
        views.setTextViewText(R.id.widget_emoji, emoji)
        views.setTextViewText(R.id.widget_username, username)
        views.setTextViewText(R.id.widget_streak, streakText)

        // Set up pending intent to launch app when widget is clicked
        val intent = Intent(context, MainActivity::class.java)
        intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
        val pendingIntent = PendingIntent.getActivity(
            context,
            0,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(R.id.widget_container, pendingIntent)

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }
}
