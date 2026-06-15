import QtQuick
import Quickshell
import qs.config

Item {
    id: root

    signal requestClose()

    focus: true
    Keys.onEscapePressed: root.requestClose()

    Row {
        anchors.centerIn: parent
        spacing: 20

        Repeater {
            model: [
                { icon: "󰍃", label: "Logout", cmd: ["hyprctl", "dispatch", "exit"] },
                { icon: "󰒲", label: "Suspend", cmd: ["systemctl", "suspend"] },
                { icon: "󰜉", label: "Restart", cmd: ["systemctl", "reboot"] },
                { icon: "󰐥", label: "Shutdown", cmd: ["systemctl", "poweroff"] }
            ]

            Column {
                id: option

                required property var modelData

                spacing: 6

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 58
                    height: 58
                    radius: 16
                    color: optionArea.containsMouse ? Theme.surfaceHover : Theme.surface

                    Text {
                        anchors.centerIn: parent
                        text: option.modelData.icon
                        color: Theme.fg
                        font.family: Theme.iconFont
                        font.pixelSize: 26
                    }

                    MouseArea {
                        id: optionArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.requestClose();
                            Quickshell.execDetached(option.modelData.cmd);
                        }
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: option.modelData.label
                    color: Theme.fgDim
                    font.family: Theme.font
                    font.pixelSize: 11
                }
            }
        }
    }
}
