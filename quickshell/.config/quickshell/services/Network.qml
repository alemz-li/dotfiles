pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property bool wifiEnabled: true
    property string ssid: ""
    property int strength: 0
    // [{ ssid, strength, secured, active, known }]
    property var networks: []
    property var savedConnections: []
    property bool busy: false
    property string connectError: ""

    function refresh() {
        radioProc.running = true;
        savedProc.running = true;
        listProc.running = true;
    }

    function toggleWifi() {
        toggleProc.command = ["nmcli", "radio", "wifi", wifiEnabled ? "off" : "on"];
        toggleProc.running = true;
        wifiEnabled = !wifiEnabled; // optimistic, monitor event re-syncs
    }

    function connect(ssid: string, password: string) {
        connectError = "";
        busy = true;
        connectProc.command = password.length > 0
            ? ["nmcli", "dev", "wifi", "connect", ssid, "password", password]
            : ["nmcli", "dev", "wifi", "connect", ssid];
        connectProc.running = true;
    }

    function disconnect(ssid: string) {
        toggleProc.command = ["nmcli", "connection", "down", ssid];
        toggleProc.running = true;
    }

    // nmcli -t escapes ':' inside values as '\:'
    function splitFields(line: string): var {
        const fields = [];
        let cur = "";
        for (let i = 0; i < line.length; i++) {
            const c = line[i];
            if (c === "\\" && i + 1 < line.length) {
                cur += line[++i];
            } else if (c === ":") {
                fields.push(cur);
                cur = "";
            } else {
                cur += c;
            }
        }
        fields.push(cur);
        return fields;
    }

    function wifiIcon(): string {
        if (!wifiEnabled) return "󰤮";       // 󰤮 off
        if (ssid === "") return "󰤯";        // 󰤯 disconnected
        if (strength < 25) return "󰤟";      // 󰤟
        if (strength < 50) return "󰤢";      // 󰤢
        if (strength < 75) return "󰤥";      // 󰤥
        return "󰤨";                         // 󰤨
    }

    Process {
        id: radioProc
        command: ["nmcli", "-t", "-f", "WIFI", "radio"]
        stdout: StdioCollector { onStreamFinished: root.wifiEnabled = text.trim() === "enabled" }
    }

    Process {
        id: savedProc
        command: ["nmcli", "-t", "-f", "NAME", "connection", "show"]
        stdout: StdioCollector {
            onStreamFinished: root.savedConnections = text.split("\n").filter(l => l.length > 0)
        }
    }

    Process {
        id: listProc
        command: ["nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL,SECURITY", "dev", "wifi", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const nets = [];
                const seen = new Set();
                let activeFound = false;
                for (const line of text.split("\n")) {
                    if (line.length === 0) continue;
                    const f = root.splitFields(line);
                    if (f.length < 4 || f[1].length === 0) continue;
                    const active = f[0] === "*";
                    if (seen.has(f[1]) && !active) continue;
                    seen.add(f[1]);
                    const net = {
                        ssid: f[1],
                        strength: parseInt(f[2]) || 0,
                        secured: f[3].length > 0 && f[3] !== "--",
                        active: active,
                        known: root.savedConnections.includes(f[1])
                    };
                    if (active) {
                        activeFound = true;
                        root.ssid = net.ssid;
                        root.strength = net.strength;
                    }
                    nets.push(net);
                }
                if (!activeFound) {
                    root.ssid = "";
                    root.strength = 0;
                }
                nets.sort((a, b) => (b.active - a.active) || (b.strength - a.strength));
                root.networks = nets;
            }
        }
    }

    Process { id: toggleProc }

    Process {
        id: connectProc
        stderr: StdioCollector { id: connectErr }
        onExited: (code, status) => {
            root.busy = false;
            if (code !== 0)
                root.connectError = connectErr.text.trim() || "Failed to connect";
            root.refresh();
        }
    }

    // Re-sync on any NetworkManager event (debounced)
    Process {
        command: ["nmcli", "monitor"]
        running: true
        stdout: SplitParser { onRead: refreshDebounce.restart() }
    }
    Timer { id: refreshDebounce; interval: 800; onTriggered: root.refresh() }

    Component.onCompleted: refresh()
}
