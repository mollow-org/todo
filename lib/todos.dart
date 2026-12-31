import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'storage.dart';

@immutable
class Todo {
  const Todo({required this.id, required this.title, this.done = false});

  Todo.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      title = json['title'] as String,
      done = json['done'] as bool;

  final String id;
  final String title;
  final bool done;

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'done': done};
}

/// The list of todos, kept in [Storage].
///
/// Widgets write to the same storage, so every change starts from what is
/// stored right now rather than from what is on screen.
class TodoList extends ChangeNotifier {
  TodoList(this._storage) {
    reload();
    _storage.changes.listen((_) => reload());
  }

  final Storage _storage;
  List<Todo> _todos = const [];

  Iterable<Todo> get open => _todos.where((t) => !t.done);
  Iterable<Todo> get done => _todos.where((t) => t.done);

  void reload() {
    _todos = _read();
    notifyListeners();
  }

  void add(String title) {
    title = title.trim();
    if (title.isEmpty) return;
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    _change((todos) => [...todos, Todo(id: id, title: title)]);
  }

  void setDone(String id, bool done) => _change(
    (todos) => [
      for (final t in todos)
        t.id == id ? Todo(id: t.id, title: t.title, done: done) : t,
    ],
  );

  void remove(String id) =>
      _change((todos) => todos.where((t) => t.id != id).toList());

  void clearDone() => _change((todos) => todos.where((t) => !t.done).toList());

  void _change(List<Todo> Function(List<Todo> todos) change) {
    _todos = change(_read());
    _storage.write(jsonEncode(_todos));
    notifyListeners();
  }

  List<Todo> _read() {
    final json = _storage.read();
    if (json == null) return const [];
    return [
      for (final todo in jsonDecode(json) as List)
        Todo.fromJson(todo as Map<String, dynamic>),
    ];
  }
}
