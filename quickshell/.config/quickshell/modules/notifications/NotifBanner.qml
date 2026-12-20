import QtQuick
import Quickshell.Widgets
import qs.config

// Single most-recent notification rendered inside the island, below the
// minimal band. Replacing the content (a newer notification) animates a
// quick swap rather than stacking a second card.
Item {
    id: root

    property string appName: ""
    property string summary: ""
    property string body: ""
    property string image: ""

    // Height required for the current content (the island adds the minimal
    // band height on top of this). Width is fixed, so the body wraps to a
    // stable implicit height.
    readonly property int contentHeight:
        Math.max(content.implicitHeight, image.length > 0 ? 54 : 0) + 20

    // Swap to a newer notification, animating the content in.
    function setData(d) {
        appName = d.appName ?? "";
        summary = d.summary ?? "";
        body = d.body ?? "";
        image = d.image ?? "";
        swap.restart();
    }

    // Divider between the minimal band and the notification body
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        height: 1
        color: Theme.borderColor
    }

    Item {
        id: contentWrap
        anchors.fill: parent
        anchors.topMargin: 6
        transform: Translate { id: slide }

        ClippingRectangle {
            id: thumb
            visible: root.image.length > 0
            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            width: 54
            height: 54
            radius: 10
            color: "transparent"

            Image {
                anchors.fill: parent
                source: root.image
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }

        Column {
            id: content
            anchors.left: thumb.visible ? thumb.right : parent.left
            anchors.leftMargin: thumb.visible ? 14 : 20
            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3

            Text {
                width: parent.width
                text: root.appName || "Notification"
                color: Theme.fgMuted
                font.family: Theme.font
                font.pixelSize: 14
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                text: root.summary
                color: Theme.fg
                font.family: Theme.font
                font.pixelSize: 17
                font.bold: true
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                visible: root.body.length > 0
                text: root.body
                color: Theme.fgDim
                font.family: Theme.font
                font.pixelSize: 15
                wrapMode: Text.WordWrap
                maximumLineCount: 3
                elide: Text.ElideRight
            }
        }
    }

    SequentialAnimation {
        id: swap
        PropertyAction { target: contentWrap; property: "opacity"; value: 0 }
        PropertyAction { target: slide; property: "y"; value: -8 }
        ParallelAnimation {
            NumberAnimation {
                target: contentWrap; property: "opacity"
                to: 1; duration: Theme.animDurationFast
            }
            NumberAnimation {
                target: slide; property: "y"
                to: 0; duration: Theme.animDurationFast; easing.type: Theme.easing
            }
        }
    }
}
