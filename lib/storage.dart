export 'storage_io.dart' if (dart.library.js_interop) 'storage_web.dart';

/// Where the todos are kept, as one JSON string.
abstract interface class Storage {
  String? read();
  void write(String json);

  /// Fires when something else, such as a widget, may have changed the todos.
  Stream<void> get changes;
}
