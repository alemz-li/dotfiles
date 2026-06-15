import QtQuick
import qs.config
import qs.services

Column {
    id: root
    spacing: 12

    component SliderLine: Item {
        id: line

        property string icon: ""
        property real value: 0

        signal moved(real v)

        width: parent.width
        height: 24

        Text {
            id: iconText
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: 22
            text: line.icon
            color: Theme.fg
            font.family: Theme.iconFont
            font.pixelSize: Theme.iconSize
        }

        Item {
            id: track
            anchors.left: iconText.right
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            height: parent.height

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 6
                radius: 3
                color: Theme.surface
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(6, parent.width * Math.min(1, line.value))
                height: 6
                radius: 3
                color: Theme.accent

                Behavior on width { NumberAnimation { duration: 80 } }
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                x: Math.max(0, Math.min(parent.width - width,
                    parent.width * line.value - width / 2))
                width: 16
                height: 16
                radius: 8
                color: Theme.accent

                Behavior on x { NumberAnimation { duration: 80 } }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor

                function report(mx: real) {
                    line.moved(Math.max(0, Math.min(1, mx / track.width)));
                }

                onPressed: mouse => report(mouse.x)
                onPositionChanged: mouse => { if (pressed) report(mouse.x); }
            }
        }
    }

    SliderLine {
        icon: {
            Audio.volume; Audio.muted;
            return Audio.volumeIcon();
        }
        value: Audio.muted ? 0 : Audio.volume
        onMoved: v => Audio.setVolume(v)
    }

    SliderLine {
        icon: {
            Brightness.current;
            return Brightness.icon();
        }
        value: Brightness.level
        onMoved: v => Brightness.set(v)
    }
}
