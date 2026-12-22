package com.test_ui.test_ui

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.io.File

/**
 * Shows a Hatch widget on the launcher. The Flutter app renders each placed
 * widget to a PNG (key "img_<id>") in the Butter Hatch style; this provider
 * only picks which one an instance shows and draws it.
 *
 * Which widget an instance shows is remembered under "appwidget_<instanceId>".
 * A new instance takes the widget the app asked to pin ("pending_<size>"),
 * or else the most recent placed widget of its size.
 */
abstract class HatchWidgetBase : HomeWidgetProvider() {
    abstract val sizeKey: String

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val editor = widgetData.edit()
        val allIds = widgetData.getString("all_ids", "")!!.split(',').filter { it.isNotEmpty() }.toSet()
        val placed = widgetData.getString("placed_$sizeKey", "")!!.split(',').filter { it.isNotEmpty() }

        appWidgetIds.forEach { instanceId ->
            val mapKey = "appwidget_$instanceId"
            var specId = widgetData.getString(mapKey, null)?.takeIf { it in allIds }
            if (specId == null) {
                val pending = widgetData.getString("pending_$sizeKey", null)
                specId = pending?.takeIf { it in allIds } ?: placed.lastOrNull()
                if (pending != null) editor.remove("pending_$sizeKey")
                if (specId != null) editor.putString(mapKey, specId)
            }

            val views = RemoteViews(context.packageName, R.layout.hatch_widget)
            val bitmap = specId?.let { id ->
                if (id in placed) widgetData.getString("img_$id", null)?.let(::loadBitmap) else null
            }
            if (bitmap != null) {
                views.setImageViewBitmap(R.id.widget_image, bitmap)
                views.setViewVisibility(R.id.widget_image, View.VISIBLE)
                views.setViewVisibility(R.id.widget_empty, View.GONE)
            } else {
                views.setViewVisibility(R.id.widget_image, View.GONE)
                views.setViewVisibility(R.id.widget_empty, View.VISIBLE)
            }

            val uri = if (specId != null) Uri.parse("hatch://open?id=$specId") else Uri.parse("hatch://open")
            views.setOnClickPendingIntent(
                R.id.widget_root,
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, uri),
            )
            appWidgetManager.updateAppWidget(instanceId, views)
        }
        editor.apply()
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        super.onDeleted(context, appWidgetIds)
        val editor = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE).edit()
        appWidgetIds.forEach { editor.remove("appwidget_$it") }
        editor.apply()
    }

    private fun loadBitmap(path: String): Bitmap? {
        val file = File(path)
        if (!file.exists()) return null
        return try {
            BitmapFactory.decodeFile(file.absolutePath)
        } catch (e: Exception) {
            null
        }
    }
}

class HatchSmallWidget : HatchWidgetBase() {
    override val sizeKey = "small"
}

class HatchMediumWidget : HatchWidgetBase() {
    override val sizeKey = "medium"
}

class HatchLargeWidget : HatchWidgetBase() {
    override val sizeKey = "large"
}
