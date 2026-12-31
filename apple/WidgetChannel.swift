import WidgetKit

#if os(macOS)
  import FlutterMacOS
#else
  import Flutter
#endif

/// The native end of the channel in lib/storage_io.dart.
enum WidgetChannel {
  static func register(with messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "todo/widget", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        switch call.method {
        case "directory":
          result(TodoFile.directory.path)
        case "refresh":
          WidgetCenter.shared.reloadAllTimelines()
          result(nil)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
  }
}
