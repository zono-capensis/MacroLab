package com.zonocapensis.macrolab

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Color
import android.net.Uri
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

                val waterConsumedMl = widgetData.getInt("water_consumed_ml", 0)
                val waterGoalMl = widgetData.getInt("water_goal_ml", 2500)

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
                setTextViewText(
                    R.id.widget_water_value,
                    "$waterConsumedMl / $waterGoalMl ml",
                )

                setTextViewText(R.id.widget_protein_value, "${proteinConsumed}/${proteinGoal}g")
                setTextViewText(R.id.widget_carbs_value, "${carbsConsumed}/${carbsGoal}g")
                setTextViewText(R.id.widget_fats_value, "${fatsConsumed}/${fatsGoal}g")

                setProgressBar(
                    R.id.widget_protein_progress,
                    proteinGoal.coerceAtLeast(1),
                    proteinConsumed.coerceIn(0, proteinGoal.coerceAtLeast(1)),
                    false,
                )
                setProgressBar(
                    R.id.widget_carbs_progress,
                    carbsGoal.coerceAtLeast(1),
                    carbsConsumed.coerceIn(0, carbsGoal.coerceAtLeast(1)),
                    false,
                )
                setProgressBar(
                    R.id.widget_fats_progress,
                    fatsGoal.coerceAtLeast(1),
                    fatsConsumed.coerceIn(0, fatsGoal.coerceAtLeast(1)),
                    false,
                )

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

                setOnClickPendingIntent(
                    R.id.widget_action_water_250,
                    createQuickLogPendingIntent(
                        context = context,
                        requestCode = 101,
                        uri = "macrolab://quick-log?action=water&ml=250&source=widget",
                    ),
                )
                setOnClickPendingIntent(
                    R.id.widget_action_water_500,
                    createQuickLogPendingIntent(
                        context = context,
                        requestCode = 102,
                        uri = "macrolab://quick-log?action=water&ml=500&source=widget",
                    ),
                )
                setOnClickPendingIntent(
                    R.id.widget_action_quick_kcal,
                    createQuickLogPendingIntent(
                        context = context,
                        requestCode = 103,
                        uri = "macrolab://quick-log?action=calories&source=widget",
                    ),
                )
            }

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }

    private fun createQuickLogPendingIntent(
        context: Context,
        requestCode: Int,
        uri: String,
    ): PendingIntent {
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(uri), context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
