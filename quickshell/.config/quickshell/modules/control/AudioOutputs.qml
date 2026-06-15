import QtQuick
import Quickshell
import qs.config
import qs.services

Rectangle {
    id: panel

    color: Theme.surface
    radius: Theme.innerRadius

    Text {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 10
        text: "Output device"
        color: Theme.fgDim
        font.family: Theme.font
        font.pixelSize: Theme.fontSizeSmall
    }

    // Opens the full mixer GUI
    Text {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 10
        text: "󰒓"
        color: audioCogArea.containsMouse ? Theme.fg : Theme.fgMuted
        font.family: Theme.iconFont
        font.pixelSize: 14

        MouseArea {
            id: audioCogArea
            anchors.fill: parent
            anchors.margins: -6
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Quickshell.execDetached(["pavucontrol"])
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
        model: Audio.sinks

        delegate: Rectangle {
            id: entry

            required property var modelData

            readonly property bool current: Audio.sink?.id === modelData.id

            width: ListView.view.width
            height: 36
            radius: 8
            color: sinkArea.containsMouse ? Theme.surfaceHover : "transparent"

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.right: check.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: entry.modelData.description || entry.modelData.name
                color: entry.current ? Theme.fg : Theme.fgDim
                font.family: Theme.font
                font.pixelSize: Theme.fontSizeSmall
                font.bold: entry.current
                elide: Text.ElideRight
            }

            Text {
                id: check
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: entry.current ? "󰄬" : ""
                color: Theme.fg
                font.family: Theme.iconFont
                font.pixelSize: 12
            }

            MouseArea {
                id: sinkArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Audio.setSink(entry.modelData)
            }
        }
    }
}
