import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import qs.config
import qs.services

Item {
    id: root

    // "" | "wifi" | "bluetooth" | "audio"
    property string expanded: ""

    signal requestClose()

    focus: true
    Keys.onEscapePressed: requestClose()

    readonly property var btAdapter: Bluetooth.defaultAdapter
    readonly property var btConnected: btAdapter
        ? btAdapter.devices.values.filter(d => d.connected) : []

    function toggleExpand(section: string) {
        expanded = expanded === section ? "" : section;
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            ToggleButton {
                Layout.fillWidth: true
                icon: {
                    Network.wifiEnabled; Network.ssid; Network.strength;
                    return Network.wifiIcon();
                }
                label: Network.wifiEnabled ? (Network.ssid || "Wi-Fi") : "Wi-Fi off"
                active: Network.wifiEnabled
                expandable: true
                expanded: root.expanded === "wifi"
                onToggled: Network.toggleWifi()
                onExpandClicked: {
                    root.toggleExpand("wifi");
                    Network.refresh();
                }
            }

            ToggleButton {
                Layout.fillWidth: true
                icon: root.btConnected.length > 0 ? "󰂱" : "󰂯"
                label: root.btConnected.length > 0
                    ? root.btConnected[0].name : "Bluetooth"
                active: root.btAdapter?.enabled ?? false
                expandable: true
                expanded: root.expanded === "bluetooth"
                onToggled: if (root.btAdapter) root.btAdapter.enabled = !root.btAdapter.enabled
                onExpandClicked: root.toggleExpand("bluetooth")
            }
        }

        // Expands below the wifi/bluetooth row
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight:
                root.expanded === "wifi" || root.expanded === "bluetooth" ? 180 : 0
            clip: true

            Behavior on Layout.preferredHeight {
                NumberAnimation { duration: Theme.animDuration; easing.type: Theme.easing }
            }

            WifiPanel { anchors.fill: parent; visible: root.expanded === "wifi" }
            BluetoothPanel { anchors.fill: parent; visible: root.expanded === "bluetooth" }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            ToggleButton {
                Layout.fillWidth: true
                icon: "󰖔"
                label: "Night mode"
                active: NightMode.enabled
                onToggled: NightMode.enabled = !NightMode.enabled
            }

            ToggleButton {
                Layout.fillWidth: true
                icon: Notifs.dnd ? "󰂛" : "󰂚"
                label: "Do not disturb"
                active: Notifs.dnd
                onToggled: Notifs.dnd = !Notifs.dnd
            }
        }

        ToggleButton {
            Layout.fillWidth: true
            icon: "󰓃"
            label: Audio.sink?.description || "Audio output"
            active: !Audio.muted
            expandable: true
            expanded: root.expanded === "audio"
            onToggled: Audio.toggleMute()
            onExpandClicked: root.toggleExpand("audio")
        }

        // Expands below the audio output row
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.expanded === "audio" ? 160 : 0
            clip: true

            Behavior on Layout.preferredHeight {
                NumberAnimation { duration: Theme.animDuration; easing.type: Theme.easing }
            }

            AudioOutputs { anchors.fill: parent; visible: root.expanded === "audio" }
        }

        SlidersRow {
            Layout.fillWidth: true
        }

        TrayRow {
            Layout.fillWidth: true
        }

        MediaCard {
            Layout.fillWidth: true
            Layout.preferredHeight: 150
        }

        NotifCenter {
            Layout.fillWidth: true
            Layout.fillHeight: true
        }
    }
}
