import QtQuick
import qs.config
import qs.services

Row {
    spacing: 26

    CavaBars {
        anchors.verticalCenter: parent.verticalCenter
        visible: Cava.running
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: Time.time
        color: Theme.fg
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        font.bold: true
    }

    Workspaces {
        anchors.verticalCenter: parent.verticalCenter
    }
}
