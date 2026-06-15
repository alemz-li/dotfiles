import QtQuick
import Quickshell.Widgets
import qs.config
import qs.services

// Transient popups stacked below the island
Column {
    id: root

    property bool allowed: true

    spacing: 12
    width: 510

    ListModel { id: popupModel }

    Connections {
        target: Notifs
        function onPopup(data) {
            if (!root.allowed)
                return;
            popupModel.append({
                appName: data.appName ?? "",
                summary: data.summary ?? "",
                body: data.body ?? "",
                image: data.image ?? ""
            });
            if (popupModel.count > 3)
                popupModel.remove(0);
        }
    }

    Repeater {
        model: popupModel

        Rectangle {
            id: popup

            required property string appName
            required property string summary
            required property string body
            required property string image
            required property int index

            width: root.width
            height: Math.max(popupContent.implicitHeight + 30,
                popup.image.length > 0 ? 90 : 0)
            radius: Theme.innerRadius
            color: Theme.bg
            border.width: 1
            border.color: Theme.borderColor

            opacity: 0
            scale: 0.95
            Component.onCompleted: { opacity = 1; scale = 1; }

            Behavior on opacity { NumberAnimation { duration: Theme.animDurationFast } }
            Behavior on scale { NumberAnimation { duration: Theme.animDurationFast; easing.type: Theme.easing } }

            Timer {
                interval: 5000
                running: true
                onTriggered: if (popup.index < popupModel.count) popupModel.remove(popup.index)
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: if (popup.index < popupModel.count) popupModel.remove(popup.index)
            }

            ClippingRectangle {
                id: popupThumb
                visible: popup.image.length > 0
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                width: 60
                height: 60
                radius: 10
                color: "transparent"

                Image {
                    anchors.fill: parent
                    source: popup.image
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }

            Column {
                id: popupContent
                anchors.left: popupThumb.visible ? popupThumb.right : parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 14
                spacing: 4

                Text {
                    width: parent.width
                    text: popup.appName || "Notification"
                    color: Theme.fgMuted
                    font.family: Theme.font
                    font.pixelSize: 15
                }

                Text {
                    width: parent.width
                    text: popup.summary
                    color: Theme.fg
                    font.family: Theme.font
                    font.pixelSize: 18
                    font.bold: true
                    elide: Text.ElideRight
                }

                Text {
                    width: parent.width
                    visible: popup.body.length > 0
                    text: popup.body
                    color: Theme.fgDim
                    font.family: Theme.font
                    font.pixelSize: 16
                    wrapMode: Text.WordWrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                }
            }
        }
    }
}
