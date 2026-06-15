pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property string device: ""
    property int current: 0
    property int maximum: 1
    readonly property real level: maximum > 0 ? current / maximum : 0

    // Fired when brightness changes from anywhere (keybinds, sliders)
    signal changed()

    property bool ready: false
    Timer { interval: 2000; running: true; onTriggered: root.ready = true }

    Process {
        command: ["sh", "-c", "ls -1 /sys/class/backlight | head -n1"]
        running: true
        stdout: StdioCollector { onStreamFinished: root.device = text.trim() }
    }

    FileView {
        path: root.device ? `/sys/class/backlight/${root.device}/max_brightness` : ""
        onLoaded: root.maximum = parseInt(text()) || 1
    }

    FileView {
        id: brightnessFile
        path: root.device ? `/sys/class/backlight/${root.device}/brightness` : ""
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            const v = parseInt(text());
            if (isNaN(v)) return;
            if (root.ready && v !== root.current) root.changed();
            root.current = v;
        }
    }

    // Throttle writes so slider drags don't spawn a process per mouse-move
    property real pendingLevel: -1

    Timer {
        id: setThrottle
        interval: 100
        onTriggered: root.flushPending()
    }

    function flushPending() {
        if (pendingLevel < 0)
            return;
        const pct = Math.round(pendingLevel * 100);
        pendingLevel = -1;
        Quickshell.execDetached(["brightnessctl", "-d", device, "s", `${pct}%`]);
    }

    function set(level: real) {
        pendingLevel = Math.max(0, Math.min(1, level));
        if (!setThrottle.running) {
            flushPending();
            setThrottle.start();
        }
    }

    function icon(): string {
        if (level < 0.33) return "󰃞"; // 󰃞
        if (level < 0.66) return "󰃟"; // 󰃟
        return "󰃠";                   // 󰃠
    }
}
