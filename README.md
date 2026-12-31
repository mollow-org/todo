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

### Trying a build

Each push also gives you builds to download, for 90 days. Click the check mark
next to a commit, or open Checks on a pull request, and follow it to the run.
The files are under Artifacts, and downloading them takes a GitHub account.

- **Android:** open `Todo.apk` on the phone. Uninstall the previous build first,
  as each one is signed with a new key.
- **Windows:** unzip `Todo-windows.zip`, turn on Developer Mode, right-click
  `Install.ps1` and choose Run with PowerShell. To try the app without the
  widget, just run `app\todo.exe`.
- **macOS:** unzip `Todo-macos.zip` and open the app. Then allow it under
  System Settings > Privacy & Security, as it isn't notarized.
- **Linux:** unpack `Todo-linux.tar.gz` and run `Todo/linux/install.sh`.

There is no iOS download, as an iPhone only installs apps signed with an Apple
developer account. The web app needs a server, so it isn't there either.
Vercel builds and hosts it on every push instead, as set up in
[`vercel.json`](vercel.json). Keep its Flutter version in step with the workflow's.
