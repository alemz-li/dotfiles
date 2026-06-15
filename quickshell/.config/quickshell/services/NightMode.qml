pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property bool enabled: false

    // hyprsunset restores normal gamma when the process exits
    Process {
        command: ["hyprsunset", "--temperature", "4000"]
        running: root.enabled
    }
}
