pragma Singleton
import Quickshell
import QtQuick

// Relay between IpcHandlers in shell.qml and the per-screen bars;
// each bar acts only when its screen is the focused monitor.
Singleton {
    signal launcherToggle()
    signal controlToggle()
    signal trayMenuRequest(string id)
    signal modeRequest(string mode)
}
