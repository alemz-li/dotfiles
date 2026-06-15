import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs.config
import qs.services

// System tray apps; hidden entirely when none are running.
// Right-clicking an icon (or left-click for menu-only items) expands the
// app's menu inline below the icon row, rendered with the shell theme.
Rectangle {
    id: root

    readonly property var items: SystemTray.items.values
    property var menuTarget: null
    property var expandedEntry: null

    visible: items.length > 0
    implicitHeight: visible
        ? 52 + (menuTarget !== null ? menuPanel.implicitHeight + 10 : 0)
        : 0
    radius: Theme.innerRadius
    color: Theme.surface
    clip: true

    Behavior on implicitHeight {
        NumberAnimation { duration: Theme.animDurationFast; easing.type: Theme.easing }
    }

    function toggleMenu(item: var) {
        expandedEntry = null;
        menuTarget = menuTarget === item ? null : item;
    }

    onVisibleChanged: if (!visible) menuTarget = null

    QsMenuOpener {
        id: opener
        menu: root.menuTarget?.menu ?? null
    }

    Connections {
        target: Ipc
        function onTrayMenuRequest(id) {
            const it = root.items.find(i =>
                (i.id ?? "").toLowerCase().includes(id.toLowerCase()));
            if (it)
                root.toggleMenu(it);
        }
    }

    Row {
        id: iconsRow
        anchors.top: parent.top
        anchors.topMargin: 8
        anchors.left: parent.left
        anchors.leftMargin: 10
        spacing: 8

        Repeater {
            model: root.items

            Rectangle {
                id: slot

                required property var modelData

                width: 36
                height: 36
                radius: 10
                color: root.menuTarget === modelData || slotArea.containsMouse
                    ? Theme.surfaceHover : "transparent"

                Image {
                    anchors.centerIn: parent
                    width: 20
                    height: 20
                    sourceSize.width: 40
                    sourceSize.height: 40
                    asynchronous: true
                    source: slot.modelData.icon
                }

                MouseArea {
                    id: slotArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    onClicked: mouse => {
                        if (mouse.button === Qt.LeftButton) {
                            if (slot.modelData.onlyMenu)
                                root.toggleMenu(slot.modelData);
                            else
                                slot.modelData.activate();
                        } else if (mouse.button === Qt.RightButton) {
                            if (slot.modelData.hasMenu)
                                root.toggleMenu(slot.modelData);
                        } else {
                            slot.modelData.secondaryActivate();
                        }
                    }
                }
            }
        }
    }

    component MenuEntryRow: Item {
        id: row

        property var entry
        property bool inSubmenu: false

        signal entryClicked()

        width: parent.width
        height: entry?.isSeparator ? 7 : 30

        Rectangle {
            visible: row.entry?.isSeparator ?? false
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            height: 1
            color: Theme.borderColor
        }

        Rectangle {
            visible: !(row.entry?.isSeparator ?? false)
            anchors.fill: parent
            radius: 8
            color: entryArea.containsMouse ? Theme.surfaceHover : "transparent"

            Text {
                anchors.left: parent.left
                anchors.leftMargin: row.inSubmenu ? 26 : 10
                anchors.right: stateText.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: (row.entry?.text ?? "").replace(/_/g, "")
                color: row.entry?.enabled ? Theme.fg : Theme.fgMuted
                font.family: Theme.font
                font.pixelSize: Theme.fontSizeSmall
                elide: Text.ElideRight
            }

            Text {
                id: stateText
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: row.entry?.checkState === Qt.Checked ? "󰄬"
                    : row.entry?.hasChildren ? "󰅀" : ""
                color: Theme.fgDim
                font.family: Theme.iconFont
                font.pixelSize: 11
                rotation: row.entry?.hasChildren && root.expandedEntry === row.entry ? 180 : 0
            }

            MouseArea {
                id: entryArea
                anchors.fill: parent
                hoverEnabled: true
                enabled: row.entry?.enabled ?? false
                cursorShape: Qt.PointingHandCursor
                onClicked: row.entryClicked()
            }
        }
    }

    Column {
        id: menuPanel
        visible: root.menuTarget !== null
        anchors.top: iconsRow.bottom
        anchors.topMargin: 8
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        spacing: 1

        Repeater {
            model: opener.children

            Column {
                id: entryWrap

                required property var modelData

                width: parent.width
                spacing: 1

                MenuEntryRow {
                    entry: entryWrap.modelData
                    onEntryClicked: {
                        if (entryWrap.modelData.hasChildren) {
                            root.expandedEntry = root.expandedEntry === entryWrap.modelData
                                ? null : entryWrap.modelData;
                        } else {
                            entryWrap.modelData.triggered();
                            root.menuTarget = null;
                        }
                    }
                }

                Column {
                    width: parent.width
                    visible: root.expandedEntry === entryWrap.modelData
                    spacing: 1

                    QsMenuOpener {
                        id: subOpener
                        menu: root.expandedEntry === entryWrap.modelData
                            ? entryWrap.modelData : null
                    }

                    Repeater {
                        model: subOpener.children

                        MenuEntryRow {
                            required property var modelData

                            entry: modelData
                            inSubmenu: true
                            onEntryClicked: {
                                if (!modelData.hasChildren) {
                                    modelData.triggered();
                                    root.menuTarget = null;
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
