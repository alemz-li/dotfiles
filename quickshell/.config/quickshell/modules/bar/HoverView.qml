import QtQuick
import Quickshell.Services.UPower
import qs.config
import qs.services

Item {
    id: root

    function batteryIcon(p: real, charging: bool): string {
        if (charging) return "󰂄";
        if (p < 0.1) return "󰁺";
        if (p < 0.3) return "󰁼";
        if (p < 0.5) return "󰁾";
        if (p < 0.7) return "󰂀";
        if (p < 0.9) return "󰂂";
        return "󰁹";
    }

    // Left: media (kept narrow so it doesn't crowd the centered clock)
    Column {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width * 0.25
        spacing: 2

        Text {
            width: parent.width
            text: Media.title || "Nothing playing"
            color: Media.title ? Theme.fg : Theme.fgMuted
            font.family: Theme.font
            font.pixelSize: Theme.fontSizeSmall
            font.bold: true
            elide: Text.ElideRight
        }

        Text {
            width: parent.width
            visible: Media.artist.length > 0
            text: Media.artist
            color: Theme.fgDim
            font.family: Theme.font
            font.pixelSize: Theme.fontSizeSmall
            elide: Text.ElideRight
        }
    }

    // Center: 12h time, 24h time, date with year
    Column {
        anchors.centerIn: parent
        spacing: 2

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Time.time12
            color: Theme.fg
            font.family: Theme.font
            font.pixelSize: 22
            font.bold: true
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Time.time
            color: Theme.fgDim
            font.family: Theme.font
            font.pixelSize: Theme.fontSizeSmall
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Time.dateFull
            color: Theme.fgDim
            font.family: Theme.font
            font.pixelSize: Theme.fontSizeSmall
        }
    }

    // Right: wifi + battery
    Row {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 14

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: {
                Network.wifiEnabled; Network.ssid; Network.strength;
                return Network.wifiIcon();
            }
            color: Theme.fg
            font.family: Theme.iconFont
            font.pixelSize: Theme.iconSize
        }

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            visible: UPower.displayDevice?.isLaptopBattery ?? false

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.batteryIcon(
                    UPower.displayDevice?.percentage ?? 0,
                    UPower.displayDevice?.state === UPowerDeviceState.Charging)
                color: Theme.fg
                font.family: Theme.iconFont
                font.pixelSize: Theme.iconSize
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Math.round((UPower.displayDevice?.percentage ?? 0) * 100) + "%"
                color: Theme.fgDim
                font.family: Theme.font
                font.pixelSize: Theme.fontSizeSmall
            }
        }
    }
}
