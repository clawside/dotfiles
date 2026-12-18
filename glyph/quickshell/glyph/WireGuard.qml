pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// WireGuard (wg-vps) via NetworkManager. El tile del panel rapido
// y el icono de la barra leen de aqui.
Singleton {
    id: root

    readonly property string conn: "wg-vps"
    property bool up: false
    property bool busy: false

    function refresh() { state.running = true; }

    function toggle() {
        if (busy) return;
        busy = true;
        action.command = ["nmcli", "connection", up ? "down" : "up", conn];
        action.running = true;
    }

    Component.onCompleted: refresh()

    // relee el estado cada 3 s y al arrancar
    Timer { interval: 3000; running: true; repeat: true; onTriggered: root.refresh() }

    Process {
        id: state
        command: ["nmcli", "-t", "-f", "GENERAL.STATE", "connection", "show", root.conn]
        stdout: StdioCollector {
            onStreamFinished: root.up = (this.text || "").indexOf("activated") >= 0
        }
    }

    Process {
        id: action
        onExited: { root.busy = false; root.refresh(); }
    }
}
