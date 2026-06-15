pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.services

Singleton {
    id: root

    readonly property int bars: 16
    property var values: new Array(bars).fill(0)
    readonly property bool running: Media.isPlaying

    Process {
        running: root.running
        command: ["cava", "-p", Quickshell.shellDir + "/assets/cava.conf"]
        stdout: SplitParser {
            onRead: data => {
                const v = data.split(";").filter(s => s.length > 0).map(s => (parseInt(s) || 0) / 100);
                if (v.length > 0) root.values = v;
            }
        }
        onRunningChanged: if (!running) root.values = new Array(root.bars).fill(0)
    }
}
