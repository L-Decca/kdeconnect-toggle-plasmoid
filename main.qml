import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root
    property bool isRunning: false

    // 1. System Tray Icon (Bright Cyan when active, darkened when dead)
    compactRepresentation: MouseArea {
        id: trayMouse
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        onClicked: root.expanded = !root.expanded

        Kirigami.Icon {
            anchors.fill: parent
            source: Qt.resolvedUrl("../icons/kdeconnect-custom.svg")
            isMask: true
            color: root.isRunning ? "#00FFFF" : "#004D4D"
            opacity: root.isRunning ? 1.0 : 0.6

            Behavior on color {
                ColorAnimation { duration: 200 }
            }
        }
    }

    // 2. Popup Card with Sliding Toggle Switch (opens on left-click)
    fullRepresentation: Item {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 14
        Layout.minimumHeight: Kirigami.Units.gridUnit * 6
        Layout.preferredWidth: Kirigami.Units.gridUnit * 15
        Layout.preferredHeight: Kirigami.Units.gridUnit * 6

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.mediumSpacing

            RowLayout {
                Layout.fillWidth: true

                Kirigami.Icon {
                    source: Qt.resolvedUrl("../icons/kdeconnect-custom.svg")
                    isMask: true
                    color: root.isRunning ? "#00FFFF" : "#004D4D"
                    Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                }

                PlasmaComponents.Label {
                    text: "KDE Connect"
                    font.bold: true
                    Layout.fillWidth: true
                }

                // Sliding Left/Right Toggle Switch
                PlasmaComponents.Switch {
                    id: serviceSwitch
                    checked: root.isRunning
                    onToggled: root.setDaemonState(checked)
                }
            }

            PlasmaComponents.Label {
                text: root.isRunning ? "Status: Active (Listening)" : "Status: Stopped"
                opacity: 0.7
                font.pointSize: Kirigami.Theme.smallFont.pointSize
            }

            PlasmaComponents.Button {
                text: "Open KDE Connect GUI"
                icon.name: "kdeconnect"
                Layout.fillWidth: true
                onClicked: {
                    root.openGui();
                    root.expanded = false;
                }
            }
        }
    }

    // Tooltip on hover
    toolTipMainText: "KDE Connect"
    toolTipSubText: root.isRunning ? "Active (Click for controls)" : "Inactive (Click for controls)"

    // 3. Right-Click Context Menu Options
    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: root.isRunning ? "Turn KDE Connect Off" : "Turn KDE Connect On"
            icon.name: root.isRunning ? "process-stop" : "media-playback-start"
            onTriggered: root.setDaemonState(!root.isRunning)
        },
        PlasmaCore.Action {
            text: "Open KDE Connect GUI"
            icon.name: "kdeconnect"
            onTriggered: root.openGui()
        }
    ]

    // Shell execution engine
    Plasma5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            if (sourceName === "pgrep -x kdeconnectd") {
                root.isRunning = (data["exit code"] === 0);
            }
            disconnectSource(sourceName);
        }
    }

    // Polls every 2 seconds so switch and icon always reflect actual process state
    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: executable.connectSource("pgrep -x kdeconnectd")
    }

    function setDaemonState(enable) {
        if (!enable) {
            executable.connectSource("pkill -x kdeconnectd && notify-send 'KDE Connect' 'Stopped' -i kdeconnect");
            root.isRunning = false;
        } else {
            executable.connectSource("kdeconnectd & sleep 0.5 && kdeconnect-app &");
            root.isRunning = true;
        }
    }

    function openGui() {
        if (!root.isRunning) {
            executable.connectSource("kdeconnectd & sleep 0.5 && kdeconnect-app &");
            root.isRunning = true;
        } else {
            executable.connectSource("kdeconnect-app &");
        }
    }
}
