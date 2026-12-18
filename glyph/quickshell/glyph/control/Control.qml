import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Panel de control del agente: acceso remoto (túnel SSH) y modelos locales (Ollama).
// Se abre con Super+Alt+C. Esc o clic fuera lo cierra.
PanelWindow {
    id: root

    property bool open: false
    property bool agentUp: false
    property bool modelsUp: false
    property bool busy: false

    readonly property color bg: "#0E1014"
    readonly property color s1: "#15181F"
    readonly property color line: "#252A33"
    readonly property color fg: "#ECEFF4"
    readonly property color mute: "#8B93A1"
    readonly property color acc: "#ADC6FF"
    readonly property color bad: "#FF6B6B"

    function toggle() { open = !open }
    function close() { open = false }

    visible: open
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.namespace: "glyph-control"

    // -------- estado --------
    Process {
        id: poll
        command: ["sh", "-c", "systemctl --user is-active tunnel-vps 2>/dev/null; echo '|'; curl -s --max-time 1 http://127.0.0.1:11434/api/ps 2>/dev/null | tr -d '\\n'"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.split("|")
                root.agentUp = (parts[0] || "").trim() === "active"
                const json = (parts[1] || "").trim()
                root.modelsUp = json.indexOf('"name"') !== -1
            }
        }
    }
    Timer {
        interval: 2000
        repeat: true
        running: root.open
        triggeredOnStart: true
        onTriggered: poll.running = true
    }
    onOpenChanged: if (open) poll.running = true

    // -------- acciones --------
    function toggleAgent() {
        if (busy) return
        busy = true
        const cmd = agentUp ? "systemctl --user stop tunnel-vps" : "systemctl --user start tunnel-vps"
        Quickshell.execDetached(["sh", "-c", cmd])
        refresh.start()
    }

    function toggleModels() {
        if (busy) return
        busy = true
        let cmd
        if (modelsUp) {
            cmd = "for m in $(ollama ps --format '{{.Name}}' 2>/dev/null | cut -d: -f1); do curl -s --max-time 5 http://127.0.0.1:11434/api/generate -d '{\"model\":\"'\"$m\"'\",\"keep_alive\":0}' >/dev/null; done"
        } else {
            cmd = "curl -s --max-time 20 http://127.0.0.1:11434/api/generate -d '{\"model\":\"personal\",\"keep_alive\":\"30m\",\"prompt\":\"\"}' >/dev/null"
        }
        Quickshell.execDetached(["sh", "-c", cmd])
        refresh.start()
    }

    Timer { id: refresh; interval: 1600; repeat: false; onTriggered: { poll.running = true; busy = false } }
    Timer { id: unbusy; interval: 4000; repeat: false; onTriggered: { root.busy = false; poll.running = true } }

    // -------- fondo: clic fuera cierra --------
    MouseArea {
        anchors.fill: parent
        onClicked: root.close()
    }

    Rectangle {
        id: card
        width: 440
        height: 268
        anchors.centerIn: parent
        color: root.bg
        radius: 8
        border.width: 1
        border.color: root.line

        MouseArea { anchors.fill: parent }   // no cerrar al clicar dentro

        Column {
            anchors.fill: parent
            anchors.margins: 22
            spacing: 16

            Row {
                spacing: 10
                Rectangle { width: 6; height: 6; radius: 3; color: root.acc; anchors.verticalCenter: parent.verticalCenter }
                Text {
                    text: "SISTEMA"
                    color: root.fg
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 15
                    font.letterSpacing: 1.5
                    font.bold: true
                }
            }

            Rectangle { width: parent.width; height: 1; color: root.line }

            Repeater {
                model: [
                    { t: "AGENTE", d: "acceso remoto de Hermes", up: root.agentUp, act: "agent" },
                    { t: "MODELOS", d: "modelos locales en memoria", up: root.modelsUp, act: "models" }
                ]
                delegate: Item {
                    width: card.width - 44
                    height: 62

                    Column {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 3
                        Text {
                            text: modelData.t
                            color: root.fg
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 12
                            font.letterSpacing: 1.2
                        }
                        Text {
                            text: modelData.up ? "encendido" : "apagado"
                            color: modelData.up ? root.acc : root.mute
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 10
                        }
                        Text {
                            text: modelData.d
                            color: root.mute
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 9
                        }
                    }

                    Rectangle {
                        id: sw
                        width: 52; height: 26; radius: 13
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        color: modelData.up ? root.acc : "#2A2F3A"
                        border.width: 1
                        border.color: modelData.up ? root.acc : root.line

                        Rectangle {
                            width: 18; height: 18; radius: 9
                            y: 3
                            x: modelData.up ? sw.width - 22 : 4
                            color: modelData.up ? root.bg : root.mute
                            Behavior on x { NumberAnimation { duration: 120 } }
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: modelData.act === "agent" ? root.toggleAgent() : root.toggleModels()
                        }
                    }
                }
            }

            Rectangle { width: parent.width; height: 1; color: root.line }

            Text {
                width: parent.width
                text: root.busy ? "aplicando…" : (root.agentUp ? "te estoy viendo la máquina" : "sin acceso remoto")
                color: root.busy ? root.acc : root.mute
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 9
                horizontalAlignment: Text.AlignRight
            }
        }
    }

    Item {
        anchors.fill: parent
        focus: root.open
        Keys.onEscapePressed: root.close()
    }
}
