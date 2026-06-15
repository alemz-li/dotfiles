import QtQuick
import Quickshell.Widgets
import qs.config
import qs.services

Rectangle {
    id: root

    color: Theme.bgSolid
    radius: Theme.innerRadius

    Item {
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 12
        height: 20

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: "Notifications"
            color: Theme.fgDim
            font.family: Theme.font
            font.pixelSize: Theme.fontSizeSmall
            font.bold: true
        }

        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            visible: Notifs.count > 0
            text: "Clear all"
            color: clearArea.containsMouse ? Theme.fg : Theme.fgMuted
            font.family: Theme.font
            font.pixelSize: 10

            MouseArea {
                id: clearArea
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Notifs.clearAll()
            }
        }
    }

    ListView {
        anchors.top: header.bottom
        anchors.topMargin: 8
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        anchors.bottomMargin: 10
        clip: true
        spacing: 6
        model: [...Notifs.list].reverse()

        delegate: Rectangle {
            id: entry

            required property var modelData

            readonly property string iconSource: Notifs.iconFor(modelData)

            width: ListView.view.width
            height: Math.max(content.implicitHeight + 24, iconSource.length > 0 ? 84 : 0)
            radius: 8
            color: Theme.surface

            ClippingRectangle {
                id: thumb
                visible: entry.iconSource.length > 0
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                width: 56
                height: 56
                radius: 10
                color: "transparent"

                Image {
                    anchors.fill: parent
                    source: entry.iconSource
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }

            Column {
                id: content
                anchors.left: thumb.visible ? thumb.right : parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 12
                spacing: 4

                Item {
                    width: parent.width
                    height: 20

                    Text {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: entry.modelData.appName || "Notification"
                        color: Theme.fgMuted
                        font.family: Theme.font
                        font.pixelSize: 15
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: "󰅖"
                        color: dismissArea.containsMouse ? Theme.fg : Theme.fgMuted
                        font.family: Theme.iconFont
                        font.pixelSize: 14

                        MouseArea {
                            id: dismissArea
                            anchors.fill: parent
                            anchors.margins: -4
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: entry.modelData.dismiss()
                        }
                    }
                }

                Text {
                    width: parent.width
                    text: entry.modelData.summary
                    color: Theme.fg
                    font.family: Theme.font
                    font.pixelSize: 18
                    font.bold: true
                    elide: Text.ElideRight
                }

                Text {
                    width: parent.width
                    visible: entry.modelData.body.length > 0
                    text: entry.modelData.body
                    color: Theme.fgDim
                    font.family: Theme.font
                    font.pixelSize: 16
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }
            }
        }

        Text {
            anchors.centerIn: parent
            visible: Notifs.count === 0
            text: "No notifications"
            color: Theme.fgMuted
            font.family: Theme.font
            font.pixelSize: Theme.fontSizeSmall
        }
    }
}
