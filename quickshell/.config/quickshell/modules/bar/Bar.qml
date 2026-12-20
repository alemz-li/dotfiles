import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Hyprland
import QtQuick
import qs.config
import qs.services
import qs.modules.control
import qs.modules.launcher
import qs.modules.notifications

PanelWindow {
    id: win

    required property var modelData
    screen: modelData

    // "minimal" | "hover" | "osd" | "control" | "launcher" | "power"
    property string mode: "minimal"
    property string osdKind: "volume"

    readonly property bool focusedScreen:
        !Hyprland.focusedMonitor || Hyprland.focusedMonitor.name === screen.name

    anchors {
        top: true
        left: true
        right: true
    }
    margins.top: 8
    implicitHeight: Theme.controlHeight + 160
    exclusiveZone: Theme.minimalHeight + 14
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "qs-island"
    WlrLayershell.keyboardFocus: mode === "launcher" || mode === "control" || mode === "power"
                               ? WlrKeyboardFocus.OnDemand
                               : WlrKeyboardFocus.None

    // Only the island receives input; clicks elsewhere pass through
    mask: Region {
        item: island
    }

    function showOsd(kind: string) {
        if (mode === "control" || mode === "launcher" || mode === "power")
            return;
        osdKind = kind;
        mode = "osd";
        osdTimer.restart();
    }

    // Show an incoming notification inline by expanding the island. A newer
    // notification replaces (swaps) the current one rather than stacking.
    function showNotif(data) {
        if (!focusedScreen)
            return;
        if (mode === "control" || mode === "launcher" || mode === "power")
            return;
        notifBanner.setData(data);
        mode = "notif";
        notifTimer.restart();
    }

    function dismissNotif() {
        if (mode === "notif")
            mode = islandHover.hovered ? "hover" : "minimal";
    }

    Connections {
        target: Notifs
        function onPopup(data) { win.showNotif(data); }
    }

    Timer {
        id: notifTimer
        interval: 5000
        onTriggered: win.dismissNotif()
    }

    Connections {
        target: Audio
        function onChanged() { win.showOsd("volume"); }
    }

    Connections {
        target: Brightness
        function onChanged() { win.showOsd("brightness"); }
    }

    Connections {
        target: Ipc
        function onLauncherToggle() {
            if (win.focusedScreen)
                win.mode = win.mode === "launcher" ? "minimal" : "launcher";
        }
        function onControlToggle() {
            if (win.focusedScreen)
                win.mode = win.mode === "control" ? "minimal" : "control";
        }
        function onModeRequest(m) {
            if (win.focusedScreen)
                win.mode = m;
        }
    }

    Timer {
        id: osdTimer
        interval: 1400
        onTriggered: {
            if (win.mode === "osd")
                win.mode = islandHover.hovered ? "hover" : "minimal";
        }
    }

    HyprlandFocusGrab {
        active: win.mode === "control" || win.mode === "launcher" || win.mode === "power"
        windows: [win]
        onCleared: win.mode = "minimal"
    }

    Rectangle {
        id: island

        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter

        width: {
            switch (win.mode) {
            case "hover": return Theme.hoverWidth;
            case "osd": return Theme.osdWidth;
            case "control": return Theme.controlWidth;
            case "launcher": return Theme.launcherWidth;
            case "power": return Theme.powerWidth;
            case "notif": return Theme.notifWidth;
            default: return minimalView.implicitWidth + 64;
            }
        }
        height: {
            switch (win.mode) {
            case "hover": return Theme.hoverHeight;
            case "osd": return Theme.osdHeight;
            case "control": return Theme.controlHeight;
            case "launcher": return Theme.launcherHeight;
            case "power": return Theme.powerHeight;
            case "notif": return Theme.minimalHeight + notifBanner.contentHeight;
            default: return Theme.minimalHeight;
            }
        }
        radius: {
            switch (win.mode) {
            case "hover":
            case "power": return 24;
            case "control":
            case "launcher":
            case "notif": return Theme.radius;
            default: return height / 2;
            }
        }

        color: Theme.bg
        clip: true

        Behavior on width { NumberAnimation { duration: Theme.animDuration; easing.type: Theme.easing } }
        Behavior on height { NumberAnimation { duration: Theme.animDuration; easing.type: Theme.easing } }
        Behavior on radius { NumberAnimation { duration: Theme.animDuration; easing.type: Theme.easing } }

        // Album art / thumbnail backdrop behind the media section (left side)
        // of the hover state, fading out before the centered clock
        ClippingRectangle {
            anchors.fill: parent
            radius: island.radius
            color: "transparent"
            opacity: win.mode === "hover" && Media.artUrl.length > 0 ? 1 : 0
            visible: opacity > 0

            Behavior on opacity { NumberAnimation { duration: Theme.animDuration } }

            Item {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: parent.width * 0.38

                Image {
                    anchors.fill: parent
                    source: Media.artUrl
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }

                Rectangle {
                    anchors.fill: parent
                    color: "#b3000000"
                }

                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.5; color: "transparent" }
                        GradientStop { position: 1.0; color: Theme.bgSolid }
                    }
                }
            }
        }

        HoverHandler {
            id: islandHover
            onHoveredChanged: {
                if (win.mode === "notif") {
                    // Keep the notification up while it's being read
                    if (hovered)
                        notifTimer.stop();
                    else
                        notifTimer.restart();
                } else if (hovered && win.mode === "minimal") {
                    win.mode = "hover";
                } else if (!hovered && win.mode === "hover") {
                    win.mode = "minimal";
                }
            }
        }

        TapHandler {
            acceptedButtons: Qt.LeftButton
            onTapped: {
                if (win.mode === "minimal" || win.mode === "hover"
                    || win.mode === "osd" || win.mode === "notif")
                    win.mode = "control";
            }
        }

        TapHandler {
            acceptedButtons: Qt.RightButton
            onTapped: {
                if (win.mode === "minimal" || win.mode === "hover" || win.mode === "osd")
                    win.mode = "power";
            }
        }

        MinimalView {
            id: minimalView
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            height: Theme.minimalHeight
            opacity: win.mode === "minimal" || win.mode === "notif" ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.animDurationFast } }
        }

        NotifBanner {
            id: notifBanner
            anchors.top: parent.top
            anchors.topMargin: Theme.minimalHeight
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            opacity: win.mode === "notif" ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.animDurationFast } }
        }

        HoverView {
            anchors.fill: parent
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            opacity: win.mode === "hover" ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.animDurationFast } }
        }

        OsdView {
            anchors.fill: parent
            kind: win.osdKind
            opacity: win.mode === "osd" ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.animDurationFast } }
        }

        Item {
            id: controlWrap
            anchors.fill: parent
            opacity: win.mode === "control" ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.animDurationFast } }

            Loader {
                anchors.fill: parent
                active: controlWrap.opacity > 0
                onLoaded: item.forceActiveFocus()
                sourceComponent: ControlCenter {
                    onRequestClose: win.mode = "minimal"
                }
            }
        }

        Item {
            id: powerWrap
            anchors.fill: parent
            opacity: win.mode === "power" ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.animDurationFast } }

            Loader {
                anchors.fill: parent
                active: powerWrap.opacity > 0
                onLoaded: item.forceActiveFocus()
                sourceComponent: PowerView {
                    onRequestClose: win.mode = "minimal"
                }
            }
        }

        Item {
            id: launcherWrap
            anchors.fill: parent
            opacity: win.mode === "launcher" ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Theme.animDurationFast } }

            Loader {
                anchors.fill: parent
                active: launcherWrap.opacity > 0
                sourceComponent: Launcher {
                    onRequestClose: win.mode = "minimal"
                }
            }
        }
    }
}
