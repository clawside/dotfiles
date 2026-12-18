pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

// Acceso a la bandeja para Bar.qml
Singleton {
    readonly property var items: SystemTray.items
}
