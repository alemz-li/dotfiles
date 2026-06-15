import QtQuick
import Quickshell
import Quickshell.Bluetooth
import qs.config

Rectangle {
    id: panel

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var devices: adapter
        ? adapter.devices.values.filter(d => d.paired || d.trusted || d.connected)
        : []

    color: Theme.surface
    radius: Theme.innerRadius

    Text {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 10
        text: "Devices"
        color: Theme.fgDim
        font.family: Theme.font
        font.pixelSize: Theme.fontSizeSmall
    }

    // Opens the full bluetooth manager GUI
    Text {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 10
        text: "󰒓"
        color: btCogArea.containsMouse ? Theme.fg : Theme.fgMuted
        font.family: Theme.iconFont
        font.pixelSize: 14

        MouseArea {
            id: btCogArea
            anchors.fill: parent
            anchors.margins: -6
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Quickshell.execDetached(["blueman-manager"])
        }
    }

    ListView {
        anchors.top: header.bottom
        anchors.topMargin: 6
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 10
        clip: true
        spacing: 2
        model: panel.devices

        delegate: Rectangle {
            id: entry

            required property var modelData

            width: ListView.view.width
            height: 36
            radius: 8
            color: devArea.containsMouse ? Theme.surfaceHover : "transparent"

            Row {
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: entry.modelData.connected ? "󰂱" : "󰂯"
                    color: Theme.fg
                    font.family: Theme.iconFont
                    font.pixelSize: 13
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: entry.modelData.name
                    color: entry.modelData.connected ? Theme.fg : Theme.fgDim
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: entry.modelData.connected
                }
            }

            Text {
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: entry.modelData.state === BluetoothDeviceState.Connecting ? "..."
                    : entry.modelData.connected ? "󰄬" : ""
                color: Theme.fg
                font.family: Theme.iconFont
                font.pixelSize: 12
            }

            MouseArea {
                id: devArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (entry.modelData.connected)
                        entry.modelData.disconnect();
                    else
                        entry.modelData.connect();
                }
            }
        }

        Text {
            anchors.centerIn: parent
            visible: panel.devices.length === 0
            text: !panel.adapter?.enabled ? "Bluetooth is off" : "No paired devices"
            color: Theme.fgMuted
            font.family: Theme.font
            font.pixelSize: Theme.fontSizeSmall
        }
    }
}
