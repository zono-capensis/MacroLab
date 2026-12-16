package com.zonocapensis.macrolab

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Color
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import kotlin.math.abs

class MacroLabWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.macrolab_widget).apply {
                val caloriesRemaining = widgetData.getInt("calories_remaining", 0)
                val caloriesConsumed = widgetData.getInt("calories_consumed", 0)
                val caloriesGoal = widgetData.getInt("calories_goal", 2000)
                val isOverCalories = widgetData.getBoolean("is_over_calories", false)

                val proteinConsumed = widgetData.getInt("protein_consumed", 0)
                val proteinGoal = widgetData.getInt("protein_goal", 150)
                val carbsConsumed = widgetData.getInt("carbs_consumed", 0)
                val carbsGoal = widgetData.getInt("carbs_goal", 200)
                val fatsConsumed = widgetData.getInt("fats_consumed", 0)
                val fatsGoal = widgetData.getInt("fats_goal", 60)

                val kcalDisplay = if (isOverCalories) {
                    "+${abs(caloriesRemaining)} kcal"
                } else {
                    "$caloriesRemaining kcal"
                }
                setTextViewText(R.id.widget_kcal_remaining, kcalDisplay)
                setTextColor(
                    R.id.widget_kcal_remaining,
                    if (isOverCalories) Color.parseColor("#EF4444") else Color.parseColor("#10B981"),
                )
                setTextViewText(
                    R.id.widget_kcal_subtitle,
                    "$caloriesConsumed / $caloriesGoal kcal",
                )

                setTextViewText(R.id.widget_protein_value, "${proteinConsumed}/${proteinGoal}g")
                setTextViewText(R.id.widget_carbs_value, "${carbsConsumed}/${carbsGoal}g")
                setTextViewText(R.id.widget_fats_value, "${fatsConsumed}/${fatsGoal}g")

                setProgressBar(R.id.widget_protein_progress, proteinGoal.coerceAtLeast(1), proteinConsumed.coerceIn(0, proteinGoal.coerceAtLeast(1)), false)
                setProgressBar(R.id.widget_carbs_progress, carbsGoal.coerceAtLeast(1), carbsConsumed.coerceIn(0, carbsGoal.coerceAtLeast(1)), false)
                setProgressBar(R.id.widget_fats_progress, fatsGoal.coerceAtLeast(1), fatsConsumed.coerceIn(0, fatsGoal.coerceAtLeast(1)), false)

                val launchIntent = Intent(context, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                }
                val pendingIntent = PendingIntent.getActivity(
                    context,
                    0,
                    launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )
                setOnClickPendingIntent(R.id.widget_root, pendingIntent)
            }

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
