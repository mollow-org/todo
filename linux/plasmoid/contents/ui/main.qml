import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    // The todos.json that lib/storage_io.dart keeps the todos in.
    readonly property string file: '"${XDG_DATA_HOME:-$HOME/.local/share}/org.mollow.todo/todos.json"'
    readonly property string readCommand: `cat ${file}`

    property var todos: []
    readonly property var openTodos: todos.filter(todo => !todo.done)

    // The list itself on the desktop, an icon that opens it in a panel.
    preferredRepresentation: Plasmoid.formFactor === PlasmaCore.Types.Planar ? fullRepresentation : null
    toolTipSubText: openTodos.length > 0 ? i18np("%1 open todo", "%1 open todos", openTodos.length)
                                         : i18n("Nothing to do")

    function parse(json) {
        return json.trim() ? JSON.parse(json) : [];
    }

    function markDone(id) {
        // Start from what the file says now, in case the app just changed it.
        shell.run(readCommand, json => {
            todos = parse(json).map(todo => todo.id === id ? Object.assign(todo, { done: true }) : todo);
            // Base64, so that no title can be taken for shell syntax.
            const data = Qt.btoa(JSON.stringify(todos));
            shell.run(`echo ${data} | base64 -d > ${file}.tmp && mv ${file}.tmp ${file}`);
        });
    }

    // QML can't read files itself, so ask the shell.
    Plasma5Support.DataSource {
        id: shell

        property var callbacks: ({})
        property int runs: 0

        function run(command, callback) {
            // Numbered, as the engine takes two equal commands for the same one.
            const source = `${command} # ${++runs}`;
            callbacks[source] = callback;
            connectSource(source);
        }

        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source);
            const callback = callbacks[source];
            delete callbacks[source];
            if (callback) callback(data.stdout);
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: shell.run(root.readCommand, json => {
            const todos = root.parse(json);
            // Leave the list alone, and its scroll position, if nothing changed.
            if (JSON.stringify(todos) !== JSON.stringify(root.todos)) root.todos = todos;
        })
    }

    fullRepresentation: PlasmaComponents.ScrollView {
        Layout.preferredWidth: Kirigami.Units.gridUnit * 14
        Layout.preferredHeight: Kirigami.Units.gridUnit * 14

        ListView {
            model: root.openTodos
            clip: true
            delegate: PlasmaComponents.CheckBox {
                required property var modelData

                width: ListView.view.width
                padding: Kirigami.Units.smallSpacing
                text: modelData.title
                onToggled: root.markDone(modelData.id)
            }

            PlasmaExtras.PlaceholderMessage {
                anchors.centerIn: parent
                width: parent.width - Kirigami.Units.gridUnit * 2
                visible: root.openTodos.length === 0
                text: i18n("Nothing to do")
            }
        }
    }
}
