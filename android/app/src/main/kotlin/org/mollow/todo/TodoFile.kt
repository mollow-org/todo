package org.mollow.todo

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

data class Todo(val id: String, val title: String)

/** The todos.json that lib/storage_io.dart keeps the todos in. */
class TodoFile(context: Context) {
    private val file = File(context.filesDir, "todos.json")

    fun open(): List<Todo> = read()
        .filterNot { it.getBoolean("done") }
        .map { Todo(it.getString("id"), it.getString("title")) }

    fun markDone(id: String) {
        val todos = read()
        todos.filter { it.getString("id") == id }.forEach { it.put("done", true) }
        val temp = File(file.path + ".tmp")
        temp.writeText(JSONArray(todos).toString())
        temp.renameTo(file)
    }

    private fun read(): List<JSONObject> {
        if (!file.exists()) return emptyList()
        val json = JSONArray(file.readText())
        return List(json.length()) { json.getJSONObject(it) }
    }
}
