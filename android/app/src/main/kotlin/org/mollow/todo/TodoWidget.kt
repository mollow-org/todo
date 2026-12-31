package org.mollow.todo

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.widget.RemoteViews

/** Home screen widget that lists the open todos. Tapping a circle ticks one. */
class TodoWidget : AppWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ACTION_DONE) {
            TodoFile(context).markDone(intent.data!!.schemeSpecificPart)
            refreshAll(context)
        } else {
            super.onReceive(context, intent)
        }
    }

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) =
        ids.forEach { refresh(context, manager, it) }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        options: Bundle,
    ) = refresh(context, manager, id)

    companion object {
        private const val ACTION_DONE = "org.mollow.todo.DONE"
        private const val ROW_HEIGHT = 40
        private const val PADDING = 16

        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            manager.getAppWidgetIds(ComponentName(context, TodoWidget::class.java))
                .forEach { refresh(context, manager, it) }
        }

        private fun refresh(context: Context, manager: AppWidgetManager, id: Int) {
            // In portrait, the widget is as tall as its maximum height.
            val height = manager.getAppWidgetOptions(id)
                .getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
            val fits = ((height - PADDING) / ROW_HEIGHT).coerceAtLeast(1)
            manager.updateAppWidget(id, build(context, TodoFile(context).open(), fits))
        }

        private fun build(context: Context, todos: List<Todo>, fits: Int): RemoteViews {
            // The last row makes way for the "+2 more" note.
            val shown = if (todos.size > fits) todos.take((fits - 1).coerceAtLeast(1)) else todos
            val views = RemoteViews(context.packageName, R.layout.todo_widget)
            views.removeAllViews(R.id.rows)
            shown.forEach { views.addView(R.id.rows, row(context, it)) }
            views.setTextViewText(
                R.id.note,
                when {
                    todos.isEmpty() -> context.getString(R.string.widget_empty)
                    todos.size > shown.size ->
                        context.getString(R.string.widget_more, todos.size - shown.size)
                    else -> ""
                },
            )
            val openApp = Intent(context, MainActivity::class.java)
            views.setOnClickPendingIntent(
                android.R.id.background,
                PendingIntent.getActivity(context, 0, openApp, PendingIntent.FLAG_IMMUTABLE),
            )
            return views
        }

        private fun row(context: Context, todo: Todo): RemoteViews {
            // The id goes in the data so that each todo gets its own PendingIntent.
            val done = Intent(context, TodoWidget::class.java)
                .setAction(ACTION_DONE)
                .setData(Uri.fromParts("todo", todo.id, null))
            return RemoteViews(context.packageName, R.layout.todo_widget_row).apply {
                setTextViewText(R.id.title, todo.title)
                setContentDescription(
                    R.id.circle,
                    context.getString(R.string.widget_mark_done, todo.title),
                )
                setOnClickPendingIntent(
                    R.id.circle,
                    PendingIntent.getBroadcast(context, 0, done, PendingIntent.FLAG_IMMUTABLE),
                )
            }
        }
    }
}
