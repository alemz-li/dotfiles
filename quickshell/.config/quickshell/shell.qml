import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray
import QtQuick
import qs.modules.bar
import qs.services

ShellRoot {
    Variants {
        model: Quickshell.screens

        Bar {}
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            Ipc.launcherToggle();
        }
    }

    IpcHandler {
        target: "controlcenter"

        function toggle(): void {
            Ipc.controlToggle();
        }
    }

    IpcHandler {
        target: "tray"

        function info(): string {
            return SystemTray.items.values.map(i =>
                `${i.id}: hasMenu=${i.hasMenu} onlyMenu=${i.onlyMenu} status=${i.status}`
            ).join("\n");
        }

        function menu(id: string): void {
            Ipc.trayMenuRequest(id);
        }
    }

    IpcHandler {
        target: "mode"

        function set(mode: string): void {
            Ipc.modeRequest(mode);
        }
    }
}
