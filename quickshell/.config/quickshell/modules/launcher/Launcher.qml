import QtQuick
import Quickshell
import qs.config

Item {
    id: root

    signal requestClose()

    property string query: ""
    property int selected: 0

    readonly property var apps: DesktopEntries.applications.values
        .filter(a => !a.noDisplay)
        .sort((a, b) => a.name.localeCompare(b.name))

    readonly property var filtered: {
        const q = query.toLowerCase().trim();
        if (q.length === 0)
            return apps;
        const starts = [];
        const contains = [];
        for (const a of apps) {
            const n = a.name.toLowerCase();
            if (n.startsWith(q))
                starts.push(a);
            else if (n.includes(q) || (a.genericName ?? "").toLowerCase().includes(q))
                contains.push(a);
        }
        return starts.concat(contains);
    }

    onQueryChanged: selected = 0

    function launch(entry: var) {
        if (!entry)
            return;
        entry.execute();
        requestClose();
    }

    Column {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 10

        Rectangle {
            width: parent.width
            height: 40
            radius: Theme.innerRadius
            color: Theme.surface

            Text {
                id: searchIcon
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                text: "󰍉"
                color: Theme.fgDim
                font.family: Theme.iconFont
                font.pixelSize: Theme.iconSize
            }

            TextInput {
                id: input
                anchors.left: searchIcon.right
                anchors.leftMargin: 10
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.fg
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
                clip: true
                focus: true

                onTextChanged: root.query = text

                Keys.onDownPressed: root.selected =
                    Math.min(root.selected + 1, root.filtered.length - 1)
                Keys.onUpPressed: root.selected = Math.max(root.selected - 1, 0)
                Keys.onReturnPressed: root.launch(root.filtered[root.selected])
                Keys.onEnterPressed: root.launch(root.filtered[root.selected])
                Keys.onEscapePressed: root.requestClose()

                Component.onCompleted: forceActiveFocus()

                Text {
                    visible: input.text.length === 0
                    text: "Search apps"
                    color: Theme.fgMuted
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize
                }
            }
        }

        ListView {
            id: list
            width: parent.width
            height: parent.height - y
            clip: true
            spacing: 2
            model: root.filtered
            currentIndex: root.selected
            highlightFollowsCurrentItem: true

            delegate: Rectangle {
                id: entry

                required property var modelData
                required property int index

                width: ListView.view.width
                height: 44
                radius: Theme.innerRadius
                color: index === root.selected ? Theme.surfaceHover : "transparent"

                Image {
                    id: appIcon
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    width: 24
                    height: 24
                    sourceSize.width: 48
                    sourceSize.height: 48
                    asynchronous: true
                    source: Quickshell.iconPath(entry.modelData.icon, true)

                    // Nerd-font fallback for apps without a theme icon
                    Text {
                        anchors.centerIn: parent
                        visible: appIcon.status !== Image.Ready
                        text: "󰣆"
                        color: Theme.fgMuted
                        font.family: Theme.iconFont
                        font.pixelSize: 18
                    }
                }

                Column {
                    anchors.left: appIcon.right
                    anchors.leftMargin: 12
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1

                    Text {
                        width: parent.width
                        text: entry.modelData.name
                        color: Theme.fg
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize
                        elide: Text.ElideRight
                    }

                    Text {
                        width: parent.width
                        visible: (entry.modelData.comment ?? "").length > 0
                        text: entry.modelData.comment ?? ""
                        color: Theme.fgMuted
                        font.family: Theme.font
                        font.pixelSize: 10
                        elide: Text.ElideRight
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: root.selected = entry.index
                    onClicked: root.launch(entry.modelData)
                }
            }
        }
    }
}
