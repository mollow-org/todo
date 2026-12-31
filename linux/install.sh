#!/bin/sh
# Installs the built app, and its widget if this is KDE Plasma, for this user.
# Run `flutter build linux` first.
set -eu
cd "$(dirname "$0")/.."

data="${XDG_DATA_HOME:-$HOME/.local/share}"
bundle=$(ls -d build/linux/*/release/bundle)

rm -rf "$data/org.mollow.todo/app"
mkdir -p "$data/org.mollow.todo" "$data/applications" "$data/icons/hicolor/512x512/apps"
cp -r "$bundle" "$data/org.mollow.todo/app"
cp web/icons/Icon-512.png "$data/icons/hicolor/512x512/apps/org.mollow.todo.png"
sed "s|^Exec=.*|Exec=\"$data/org.mollow.todo/app/todo\"|" linux/org.mollow.todo.desktop \
  > "$data/applications/org.mollow.todo.desktop"
echo "Installed Todo. You'll find it in your app launcher."

if command -v kpackagetool6 > /dev/null; then
  kpackagetool6 -t Plasma/Applet -u linux/plasmoid 2> /dev/null ||
    kpackagetool6 -t Plasma/Applet -i linux/plasmoid
  echo "Installed the widget. Right-click the desktop and choose Add Widgets."
fi
