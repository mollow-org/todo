import 'dart:io';

import 'package:flutter/services.dart';

import 'storage.dart';

/// Implemented in `MainActivity.kt`, and in `WidgetChannel.swift` for iOS and
/// macOS.
const _channel = MethodChannel('todo/widget');

final _hasChannel = Platform.isAndroid || Platform.isIOS || Platform.isMacOS;

Future<Storage> openStorage() async => FileStorage(
  Directory(await _directory())..createSync(recursive: true),
  onWrite: () {
    // The widgets on Windows and Linux notice the change by themselves.
    if (_hasChannel) _channel.invokeMethod<void>('refresh');
  },
);

/// A directory the widget can read too. Keep in step with the widgets.
Future<String> _directory() async {
  if (_hasChannel) return (await _channel.invokeMethod<String>('directory'))!;
  final env = Platform.environment;
  if (Platform.isWindows) return '${env['APPDATA']}\\org.mollow.todo';
  final dataHome = env['XDG_DATA_HOME'] ?? '';
  return '${dataHome.isEmpty ? '${env['HOME']}/.local/share' : dataHome}'
      '/org.mollow.todo';
}

class FileStorage implements Storage {
  FileStorage(this._directory, {this.onWrite});

  final Directory _directory;
  final void Function()? onWrite;

  late final _file = File.fromUri(_directory.uri.resolve('todos.json'));

  @override
  String? read() => _file.existsSync() ? _file.readAsStringSync() : null;

  @override
  void write(String json) {
    // Rename into place, so that a widget never reads a half-written file.
    File('${_file.path}.tmp')
      ..writeAsStringSync(json, flush: true)
      ..renameSync(_file.path);
    onWrite?.call();
  }

  @override
  Stream<void> get changes => FileSystemEntity.isWatchSupported
      ? _directory.watch().where((e) => _isTodos(e))
      : const Stream.empty();

  bool _isTodos(FileSystemEvent event) =>
      event.path.endsWith('todos.json') ||
      event is FileSystemMoveEvent &&
          (event.destination?.endsWith('todos.json') ?? false);
}
