#!/usr/bin/env bash
set -e

echo "==> 1. Disabling XDG autostart locally..."
mkdir -p ~/.config/autostart
cp /etc/xdg/autostart/org.kde.kdeconnect.daemon.desktop ~/.config/autostart/
if ! grep -q "^Hidden=true" ~/.config/autostart/org.kde.kdeconnect.daemon.desktop; then
    echo "Hidden=true" >> ~/.config/autostart/org.kde.kdeconnect.daemon.desktop
fi

echo "==> 2. Overriding D-Bus auto-activation..."
mkdir -p ~/.local/share/dbus-1/services
cp /usr/share/dbus-1/services/org.kde.kdeconnect.service ~/.local/share/dbus-1/services/
sed -i 's|^Exec=.*|Exec=/usr/bin/false|' ~/.local/share/dbus-1/services/org.kde.kdeconnect.service

echo "==> 3. Creating custom Plasma 6 System Tray widget..."
PLASMOID_DIR="$HOME/.local/share/plasma/plasmoids/org.local.kdeconnect.toggle"
mkdir -p "$PLASMOID_DIR/contents/ui" "$PLASMOID_DIR/contents/icons"

cat << 'EOF' > "$PLASMOID_DIR/contents/icons/kdeconnect-custom.svg"
<svg xmlns="http://w3.org" viewBox="0 0 22 22">
  <path fill="#ffffff" d="M7 2C5.892 2 5 2.892 5 4v14c0 1.108.892 2 2 2h8c1.108 0 2-.892 2-2V4c0-1.108-.892-2-2-2H7zm0 2h8v12H7V4zm4 13a1 1 0 1 1 0 2 1 1 0 0 1 0-2zm-1.5-9.5L13 10l-3.5 2.5V11L11 10 9.5 9V7.5z"/>
</svg>
EOF

cat << 'EOF' > "$PLASMOID_DIR/metadata.json"
{
    "KPackageStructure": "Plasma/Applet",
    "KPlugin": {
        "Authors": [
            {
                "Name": "Local User"
            }
        ],
        "Category": "System Information",
        "Description": "Start or stop the KDE Connect daemon with visual status",
        "Icon": "kdeconnect",
        "Id": "org.local.kdeconnect.toggle",
        "Name": "KDE Connect Toggle",
        "Version": "1.1"
    },
    "X-Plasma-API-Minimum-Version": "6.0",
    "X-Plasma-NotificationArea": "true",
    "X-Plasma-NotificationAreaCategory": "SystemServices"
}
EOF

cat << 'EOF' > "$PLASMOID_DIR/contents/ui/main.qml"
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

    toolTipMainText: "KDE Connect"
    toolTipSubText: root.isRunning ? "Active (Click for controls)" : "Inactive (Click for controls)"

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
EOF

echo "==> 4. Stopping any currently running kdeconnectd process..."
pkill -x kdeconnectd 2>/dev/null || true

echo "==> 5. Restarting Plasma Shell..."
systemctl --user restart plasma-plasmashell

echo ""
echo "Done! Next steps:"
echo "1. Right-click your System Tray arrow -> Configure System Tray -> Entries"
echo "2. Set 'KDE Connect Toggle' to 'Always shown' (and optionally set the stock 'KDE Connect' to 'Disabled')."
