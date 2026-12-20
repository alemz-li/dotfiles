pragma Singleton
import Quickshell
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: root

    property bool dnd: false
    readonly property var list: server.trackedNotifications.values
    readonly property int count: server.trackedNotifications.values.length

    // Emitted for the inline island banner; payload is a plain object copy so
    // the banner survives the notification being dismissed from elsewhere
    signal popup(var data)

    // Best icon for a notification: its own image (e.g. avatar), then the
    // sending app's icon, then nothing
    function iconFor(n: var): string {
        if (n.image)
            return n.image;
        const icon = n.appIcon ?? "";
        if (icon.length === 0)
            return "";
        if (icon.startsWith("/"))
            return "file://" + icon;
        if (icon.includes("://"))
            return icon;
        return Quickshell.iconPath(icon, true);
    }

    readonly property NotificationServer server: NotificationServer {
        keepOnReload: false
        actionsSupported: true
        bodySupported: true
        imageSupported: true
        persistenceSupported: true
        onNotification: notif => {
            notif.tracked = true;
            if (!root.dnd)
                root.popup({
                    appName: notif.appName,
                    summary: notif.summary,
                    body: notif.body,
                    image: root.iconFor(notif)
                });
        }
    }

    function clearAll() {
        const all = [...server.trackedNotifications.values];
        for (const n of all) n.dismiss();
    }
}
