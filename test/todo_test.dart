import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todo/main.dart';
import 'package:todo/storage_io.dart';
import 'package:todo/todos.dart';

void main() {
  late Directory dir;
  late File file;
  late TodoList todos;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('todo_test');
    file = File('${dir.path}/todos.json');
    todos = TodoList(FileStorage(dir));
  });
  tearDown(() => dir.deleteSync(recursive: true));

  /// Marks every todo done in the file, the way a widget does.
  void tickAllInWidget() => file.writeAsStringSync(
    jsonEncode([
      for (final t in jsonDecode(file.readAsStringSync()) as List)
        {...t as Map<String, dynamic>, 'done': true},
    ]),
  );

  test('writes the format the widgets read', () {
    todos.add('  Buy milk ');
    todos.add('   ');
    final stored = jsonDecode(file.readAsStringSync()) as List;
    expect(stored, [
      {'id': isA<String>(), 'title': 'Buy milk', 'done': false},
    ]);
    expect(TodoList(FileStorage(dir)).open.single.title, 'Buy milk');
  });

  test('a change in the app keeps a change made in the widget', () {
    todos.add('Buy milk');
    tickAllInWidget();
    todos.add('Walk the dog');
    expect(todos.done.single.title, 'Buy milk');
    expect(todos.open.single.title, 'Walk the dog');
  });

  test('picks up a change made in the widget', () async {
    todos.add('Buy milk');
    // Let the watcher start, and get past the events for our own write.
    await Future<void>.delayed(const Duration(milliseconds: 200));
    tickAllInWidget();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(todos.done.single.title, 'Buy milk');
  });

  testWidgets('add, tick, delete and clear', (tester) async {
    await tester.pumpWidget(TodoApp(todos: todos));
    expect(find.text('Nothing to do'), findsOneWidget);

    for (final title in ['Buy milk', 'Walk the dog', 'Call mum']) {
      await tester.enterText(find.byType(TextField), title);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
    }
    expect(todos.open.length, 3);

    await tester.tap(find.text('Buy milk'));
    await tester.pump();
    expect(todos.done.single.title, 'Buy milk');

    await tester.tap(find.byTooltip('Delete').first);
    await tester.pump();
    expect(find.text('Walk the dog'), findsNothing);

    await tester.tap(find.text('Clear'));
    await tester.pump();
    expect(find.text('Buy milk'), findsNothing);
    expect(todos.open.single.title, 'Call mum');
  });
}
