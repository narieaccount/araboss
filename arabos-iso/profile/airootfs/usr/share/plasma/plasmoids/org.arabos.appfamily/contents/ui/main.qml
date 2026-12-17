import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC3
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    // Each entry: "<path to .desktop>\t<name>\t<icon>"
    readonly property var apps: Plasmoid.configuration.apps
    readonly property string title: Plasmoid.configuration.title
    property var pending: ({})

    preferredRepresentation: compactRepresentation
    switchWidth: Kirigami.Units.gridUnit * 80
    switchHeight: Kirigami.Units.gridUnit * 80
    toolTipMainText: title
    toolTipSubText: apps.length === 0 ? "Перетащи сюда приложения из меню" : apps.length + " прил."

    function field(entry, i) {
        const parts = entry.split("\t");
        return parts.length > i ? parts[i] : "";
    }

    function toPath(url) {
        let s = url.toString();
        if (s.startsWith("applications:")) {
            return "/usr/share/applications/" + s.substring("applications:".length);
        }
        if (s.startsWith("file://")) {
            return decodeURIComponent(s.substring("file://".length));
        }
        return "";
    }

    function addUrl(url) {
        const path = toPath(url);
        if (!path.endsWith(".desktop")) {
            return;
        }
        for (let i = 0; i < apps.length; i++) {
            if (field(apps[i], 0) === path) {
                return;
            }
        }
        const quoted = "'" + path.replace(/'/g, "'\\''") + "'";
        const cmd = "sh -c 'f=\"$1\"; n=$(grep -m1 \"^Name\\[ru\\]=\" \"$f\" | cut -d= -f2-); "
                  + "[ -z \"$n\" ] && n=$(grep -m1 \"^Name=\" \"$f\" | cut -d= -f2-); "
                  + "i=$(grep -m1 \"^Icon=\" \"$f\" | cut -d= -f2-); printf \"%s\\n%s\" \"$n\" \"$i\"' _ " + quoted;
        pending[cmd] = path;
        reader.connectSource(cmd);
    }

    function removeAt(index) {
        const list = apps.slice();
        list.splice(index, 1);
        Plasmoid.configuration.apps = list;
    }

    function launch(index) {
        Qt.openUrlExternally("file://" + field(apps[index], 0));
        root.expanded = false;
    }

    P5Support.DataSource {
        id: reader
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            const path = root.pending[source];
            delete root.pending[source];
            disconnectSource(source);
            if (!path) {
                return;
            }
            const lines = (data["stdout"] || "").split("\n");
            const name = lines[0] || path.split("/").pop().replace(".desktop", "");
            const icon = lines[1] || "application-x-executable";
            const list = root.apps.slice();
            list.push(path + "\t" + name + "\t" + icon);
            Plasmoid.configuration.apps = list;
        }
    }

    compactRepresentation: MouseArea {
        id: compact
        Layout.minimumWidth: Kirigami.Units.gridUnit * 4
        Layout.minimumHeight: Kirigami.Units.gridUnit * 5
        hoverEnabled: true
        onClicked: root.expanded = !root.expanded

        DropArea {
            anchors.fill: parent
            onDropped: drop => {
                for (let i = 0; i < drop.urls.length; i++) {
                    root.addUrl(drop.urls[i]);
                }
                drop.accept();
            }
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: Kirigami.Units.smallSpacing

            Rectangle {
                id: tile
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: Math.min(compact.width, compact.height - label.height) - Kirigami.Units.smallSpacing
                Layout.preferredHeight: Layout.preferredWidth
                radius: width * 0.24
                color: Qt.rgba(1, 1, 1, compact.containsMouse ? 0.30 : 0.20)
                border.color: Qt.rgba(1, 1, 1, 0.25)
                scale: compact.pressed ? 0.92 : 1
                Behavior on scale { NumberAnimation { duration: 120 } }
                Behavior on color { ColorAnimation { duration: 120 } }

                Grid {
                    anchors.centerIn: parent
                    columns: 2
                    spacing: tile.width * 0.08
                    Repeater {
                        model: Math.min(root.apps.length, 4)
                        Kirigami.Icon {
                            width: tile.width * 0.34
                            height: width
                            source: root.field(root.apps[index], 2)
                        }
                    }
                }

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: parent.width * 0.45
                    height: width
                    visible: root.apps.length === 0
                    source: "list-add"
                    opacity: 0.8
                }
            }

            PC3.Label {
                id: label
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: root.title
                elide: Text.ElideRight
                color: "white"
                style: Text.Outline
                styleColor: Qt.rgba(0, 0, 0, 0.5)
            }
        }
    }

    fullRepresentation: Item {
        id: full
        Layout.preferredWidth: Kirigami.Units.gridUnit * 22
        Layout.preferredHeight: Kirigami.Units.gridUnit * 18
        Layout.minimumWidth: Kirigami.Units.gridUnit * 16
        Layout.minimumHeight: Kirigami.Units.gridUnit * 12

        // Pop-in animation when the folder opens; the Plasma dialog behind it is blurred by KWin.
        opacity: root.expanded ? 1 : 0
        scale: root.expanded ? 1 : 0.85
        Behavior on opacity { NumberAnimation { duration: 160 } }
        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }

        DropArea {
            anchors.fill: parent
            onDropped: drop => {
                for (let i = 0; i < drop.urls.length; i++) {
                    root.addUrl(drop.urls[i]);
                }
                drop.accept();
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.largeSpacing

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: titleEdit.implicitHeight

                Kirigami.Heading {
                    anchors.centerIn: parent
                    visible: !titleEdit.visible
                    text: root.title
                    level: 2
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.IBeamCursor
                        onClicked: {
                            titleEdit.text = root.title;
                            titleEdit.visible = true;
                            titleEdit.forceActiveFocus();
                            titleEdit.selectAll();
                        }
                    }
                }

                PC3.TextField {
                    id: titleEdit
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width * 0.7
                    visible: false
                    horizontalAlignment: Text.AlignHCenter
                    placeholderText: "Название"
                    onAccepted: {
                        if (text.trim().length > 0) {
                            Plasmoid.configuration.title = text.trim();
                        }
                        visible = false;
                    }
                    onActiveFocusChanged: if (!activeFocus) visible = false
                    Keys.onEscapePressed: visible = false
                }
            }

            GridView {
                id: grid
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                cellWidth: Math.floor(width / 4)
                cellHeight: Kirigami.Units.gridUnit * 5
                model: root.apps

                delegate: MouseArea {
                    id: cell
                    width: grid.cellWidth
                    height: grid.cellHeight
                    hoverEnabled: true
                    onClicked: root.launch(index)

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: Kirigami.Units.smallSpacing
                        spacing: Kirigami.Units.smallSpacing
                        scale: cell.pressed ? 0.9 : (cell.containsMouse ? 1.06 : 1)
                        Behavior on scale { NumberAnimation { duration: 110 } }

                        Kirigami.Icon {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: Kirigami.Units.iconSizes.large
                            Layout.preferredHeight: Kirigami.Units.iconSizes.large
                            source: root.field(modelData, 2)
                        }
                        PC3.Label {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: root.field(modelData, 1)
                            elide: Text.ElideRight
                            maximumLineCount: 2
                            wrapMode: Text.Wrap
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                        }
                    }

                    PC3.ToolButton {
                        anchors.top: parent.top
                        anchors.right: parent.right
                        visible: cell.containsMouse
                        icon.name: "edit-delete-remove"
                        display: PC3.AbstractButton.IconOnly
                        text: "Убрать"
                        PC3.ToolTip.text: "Убрать из семьи"
                        PC3.ToolTip.visible: hovered
                        onClicked: root.removeAt(index)
                    }
                }

                PC3.Label {
                    anchors.centerIn: parent
                    width: parent.width * 0.8
                    visible: root.apps.length === 0
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    opacity: 0.7
                    text: "Перетащи сюда приложения из меню или из Dolphin"
                }
            }
        }
    }
}
