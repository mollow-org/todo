# Todo

A simple todo app for web, Android, iOS, macOS, Windows and Linux, with a native
widget on each platform that has them. The app is written in Flutter.

| Platform | Run or install | Widget | Widget code |
| --- | --- | --- | --- |
| Web | `flutter run -d chrome` | None, browsers don't have widgets | |
| Android | `flutter run` | Home screen | [`TodoWidget.kt`](android/app/src/main/kotlin/org/mollow/todo/TodoWidget.kt) |
| iOS 17+ | `flutter run` | Home screen (WidgetKit) | [`TodoWidget.swift`](apple/TodoWidget/TodoWidget.swift) |
| macOS 14+ | `flutter run -d macos` | Desktop and Notification Centre (WidgetKit) | the same file |
| Windows 11 | `windows\install.ps1` | Widgets board | [`TodoWidgetProvider.cs`](windows/widget/TodoWidgetProvider.cs) |
| Linux | `flutter build linux && linux/install.sh` | KDE Plasma 6 | [`main.qml`](linux/plasmoid/contents/ui/main.qml) |

The app itself also runs on older versions: iOS 15, macOS 12 and Windows 10. On
Linux it runs on any desktop, but only KDE Plasma has widgets.

Every widget lists the open todos and lets you tick them off.

## Setting up

- **iOS and macOS:** open `ios/Runner.xcworkspace` or `macos/Runner.xcworkspace`
  in Xcode and choose your team under Signing & Capabilities, for both the
  `Runner` and the `TodoWidget` target. The app and the widget share todos
  through an app group, which needs a signed build.
- **Windows:** turn on Developer Mode, and install the .NET 10 SDK. Windows only
  allows widgets from packaged apps, so `flutter run` gives you the app without
  the widget.

## How it works

The app keeps the todos in one file, `todos.json`, in a folder the widget can read:

```json
[{ "id": "1767190000000000", "title": "Buy milk", "done": false }]
```

Ticking a todo in a widget writes to that file, and the app picks up the change.
The app tells the Android and Apple widgets when to refresh, and the Windows and
Linux widgets check the file while they are showing. On the web, the todos are in
local storage. Nothing is synced between devices.

## Development

```sh
flutter test
flutter analyze
```

Every push is built for all six platforms by
[GitHub Actions](.github/workflows/build.yml).
