import QtQuick
import qs.config
import qs.services

Item {
    id: root

    property string kind: "volume"
    readonly property real value: kind === "volume" ? (Audio.muted ? 0 : Audio.volume) : Brightness.level
    readonly property string icon: {
        Audio.volume; Audio.muted; Brightness.current;
        return kind === "volume" ? Audio.volumeIcon() : Brightness.icon();
    }

    Row {
        anchors.centerIn: parent
        spacing: 12

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            color: Theme.fg
            font.family: Theme.iconFont
            font.pixelSize: Theme.iconSize
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 150
            height: 6
            radius: 3
            color: Theme.surface

            Rectangle {
                width: parent.width * Math.min(1, root.value)
                height: parent.height
                radius: 3
                color: Theme.accent

                Behavior on width { NumberAnimation { duration: 100 } }
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Math.round(root.value * 100) + "%"
            color: Theme.fgDim
            font.family: Theme.font
            font.pixelSize: Theme.fontSizeSmall
        }
    }
}
