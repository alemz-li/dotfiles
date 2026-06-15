import QtQuick
import Quickshell.Hyprland
import qs.config

Row {
    id: root
    spacing: 6

    // Occupancy comes from the live toplevel list; the workspace object's own
    // lastIpcObject.windows count is a snapshot that goes stale on focus changes
    readonly property var workspaces: {
        const occupied = new Set();
        for (const t of Hyprland.toplevels.values) {
            if (t.workspace !== null)
                occupied.add(t.workspace.id);
        }
        return Hyprland.workspaces.values
            .filter(w => w.id > 0 && (w.focused || occupied.has(w.id)))
            .sort((a, b) => a.id - b.id);
    }

    Repeater {
        model: root.workspaces

        Rectangle {
            required property var modelData

            anchors.verticalCenter: parent.verticalCenter
            width: modelData.focused ? 26 : 10
            height: 10
            radius: 5
            color: modelData.focused ? Theme.accent : Theme.fgMuted

            Behavior on width { NumberAnimation { duration: Theme.animDurationFast; easing.type: Theme.easing } }
            Behavior on color { ColorAnimation { duration: Theme.animDurationFast } }

            MouseArea {
                anchors.fill: parent
                onClicked: Hyprland.dispatch("workspace " + parent.modelData.id)
            }
        }
    }
}
