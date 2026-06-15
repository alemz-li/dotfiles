import QtQuick
import qs.config

// Split pill: left area toggles, right chevron area expands a sub-panel
Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property bool active: false
    property bool expandable: false
    property bool expanded: false

    signal toggled()
    signal expandClicked()

    readonly property color contentColor: active ? Theme.accentText : Theme.fg
    readonly property color dimColor: active ? "#80101010" : Theme.fgDim

    implicitHeight: 56
    radius: Theme.innerRadius
    color: active ? Theme.surfaceActive : Theme.surface

    Behavior on color { ColorAnimation { duration: Theme.animDurationFast } }

    MouseArea {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: expandZone.visible ? expandZone.left : parent.right
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }

    Text {
        id: iconText
        anchors.left: parent.left
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        text: root.icon
        color: root.contentColor
        font.family: Theme.iconFont
        font.pixelSize: Theme.iconSize + 1
    }

    Text {
        anchors.left: iconText.right
        anchors.leftMargin: 10
        anchors.right: expandZone.visible ? expandZone.left : parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        color: root.contentColor
        font.family: Theme.font
        font.pixelSize: Theme.fontSizeSmall
        elide: Text.ElideRight
    }

    Item {
        id: expandZone
        visible: root.expandable
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 32

        Rectangle {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: parent.height - 20
            color: root.dimColor
            opacity: 0.4
        }

        Text {
            anchors.centerIn: parent
            text: "󰅀"
            color: root.dimColor
            font.family: Theme.iconFont
            font.pixelSize: 12
            rotation: root.expanded ? 180 : 0

            Behavior on rotation { NumberAnimation { duration: Theme.animDurationFast } }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.expandClicked()
        }
    }
}
