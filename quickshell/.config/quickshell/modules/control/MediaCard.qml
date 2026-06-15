import QtQuick
import Quickshell.Widgets
import qs.config
import qs.services

ClippingRectangle {
    id: root

    radius: Theme.innerRadius
    color: Theme.surface

    component MediaButton: Rectangle {
        id: btn

        property string glyph: ""

        signal activated()

        width: 32
        height: 32
        radius: 16
        color: btnArea.containsMouse ? Theme.surfaceHover : "transparent"

        Text {
            anchors.centerIn: parent
            text: btn.glyph
            color: Theme.fg
            font.family: Theme.iconFont
            font.pixelSize: 15
        }

        MouseArea {
            id: btnArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.activated()
        }
    }

    Image {
        anchors.fill: parent
        source: Media.artUrl
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: status === Image.Ready
    }

    Rectangle {
        anchors.fill: parent
        color: "#aa000000"
        visible: Media.artUrl.length > 0
    }

    Item {
        anchors.fill: parent
        anchors.margins: 14
        visible: Media.active !== null

        Column {
            anchors.left: parent.left
            anchors.right: controls.left
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Text {
                width: parent.width
                text: Media.title
                color: Theme.fg
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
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

        Row {
            id: controls
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            MediaButton { glyph: "󰒮"; onActivated: Media.previous() }
            MediaButton { glyph: Media.isPlaying ? "󰏤" : "󰐊"; onActivated: Media.togglePlay() }
            MediaButton { glyph: "󰒭"; onActivated: Media.next() }
        }
    }

    Text {
        anchors.centerIn: parent
        visible: Media.active === null
        text: "Nothing playing"
        color: Theme.fgMuted
        font.family: Theme.font
        font.pixelSize: Theme.fontSizeSmall
    }
}
