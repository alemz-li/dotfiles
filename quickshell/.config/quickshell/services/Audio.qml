pragma Singleton
import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property var sinks: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)

    // Fired when volume/mute changes from anywhere (keybinds, wpctl, sliders)
    signal changed()

    // Suppress the spurious events fired while pipewire state first loads
    property bool ready: false
    Timer { interval: 1500; running: true; onTriggered: root.ready = true }

    onVolumeChanged: if (ready) changed()
    onMutedChanged: if (ready) changed()

    function setVolume(v: real) {
        if (!sink?.audio) return;
        sink.audio.muted = false;
        sink.audio.volume = Math.max(0, Math.min(1, v));
    }

    function toggleMute() {
        if (sink?.audio) sink.audio.muted = !sink.audio.muted;
    }

    function setSink(node: PwNode) {
        Pipewire.preferredDefaultAudioSink = node;
    }

    function volumeIcon(): string {
        if (muted || volume === 0) return "󰝟"; // 󰝟
        if (volume < 0.33) return "󰕿";         // 󰕿
        if (volume < 0.66) return "󰖀";         // 󰖀
        return "󰕾";                            // 󰕾
    }

    PwObjectTracker { objects: Pipewire.nodes.values }
}
