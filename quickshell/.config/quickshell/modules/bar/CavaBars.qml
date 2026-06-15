import QtQuick
import qs.config
import qs.services

Row {
    spacing: 2
    height: 22

    Repeater {
        model: Cava.bars

        Rectangle {
            required property int index

            anchors.verticalCenter: parent.verticalCenter
            width: 4
            height: 3 + (Cava.values[index] ?? 0) * 18
            radius: 1
            color: Theme.fgDim

            Behavior on height { NumberAnimation { duration: 60 } }
        }
    }
}
