import 'package:web/web.dart';

import 'storage.dart' as todo;

Future<todo.Storage> openStorage() async => _LocalStorage();

class _LocalStorage implements todo.Storage {
  static const _key = 'todos';

  @override
  String? read() => window.localStorage.getItem(_key);

  @override
  void write(String json) => window.localStorage.setItem(_key, json);

  // Fires for changes made in other tabs.
  @override
  Stream<void> get changes =>
      const EventStreamProvider<StorageEvent>('storage').forTarget(window);
}
