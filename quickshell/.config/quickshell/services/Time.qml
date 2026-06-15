pragma Singleton
import Quickshell
import QtQuick

Singleton {
    readonly property SystemClock clock: SystemClock { precision: SystemClock.Minutes }
    readonly property string time: Qt.formatDateTime(clock.date, "HH:mm")
    readonly property string time12: Qt.formatDateTime(clock.date, "h:mm AP")
    readonly property string date: Qt.formatDateTime(clock.date, "dddd, MMM d")
    readonly property string dateFull: Qt.formatDateTime(clock.date, "dddd, MMM d yyyy")
}
