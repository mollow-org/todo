import 'package:material_ui/material_ui.dart';

import 'storage.dart';
import 'todos.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final todos = TodoList(await openStorage());
  // Catches ticks made in the widget where files can't be watched (iOS).
  AppLifecycleListener(onResume: todos.reload);
  runApp(TodoApp(todos: todos));
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key, required this.todos});

  final TodoList todos;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Todo',
    debugShowCheckedModeBanner: false,
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    home: TodoPage(todos: todos),
  );

  static ThemeData _theme(Brightness brightness) {
    final colors = ColorScheme.fromSeed(
      seedColor: const Color(0xFF1F7A5C),
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: colors,
      checkboxTheme: const CheckboxThemeData(shape: CircleBorder()),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colors.surfaceContainerHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class TodoPage extends StatefulWidget {
  const TodoPage({super.key, required this.todos});

  final TodoList todos;

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final _input = TextEditingController();
  final _inputFocus = FocusNode();

  @override
  void dispose() {
    _input.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  void _add() {
    widget.todos.add(_input.text);
    _input.clear();
    _inputFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListenableBuilder(
            listenable: widget.todos,
            builder: (context, _) => _content(context),
          ),
        ),
      ),
    ),
  );

  Widget _content(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final open = widget.todos.open.toList();
    final done = widget.todos.done.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Text('Todo', style: text.headlineMedium),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _input,
            focusNode: _inputFocus,
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (_) => _add(),
            decoration: InputDecoration(
              hintText: 'Add a todo',
              suffixIcon: IconButton(
                tooltip: 'Add',
                icon: const Icon(Icons.add),
                onPressed: _add,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: open.isEmpty && done.isEmpty
              ? Center(
                  child: Text(
                    'Nothing to do',
                    style: text.bodyLarge?.copyWith(color: muted),
                  ),
                )
              : ListView(
                  children: [
                    for (final todo in open) _tile(context, todo),
                    if (done.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Done',
                                style: text.titleSmall?.copyWith(color: muted),
                              ),
                            ),
                            TextButton(
                              onPressed: widget.todos.clearDone,
                              child: const Text('Clear'),
                            ),
                          ],
                        ),
                      ),
                    for (final todo in done) _tile(context, todo),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _tile(BuildContext context, Todo todo) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return CheckboxListTile(
      key: ValueKey(todo.id),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      controlAffinity: ListTileControlAffinity.leading,
      value: todo.done,
      onChanged: (done) => widget.todos.setDone(todo.id, done!),
      title: Text(
        todo.title,
        style: todo.done
            ? TextStyle(color: muted, decoration: TextDecoration.lineThrough)
            : null,
      ),
      secondary: IconButton(
        tooltip: 'Delete',
        icon: Icon(Icons.close, size: 18, color: muted),
        onPressed: () => widget.todos.remove(todo.id),
      ),
    );
  }
}
