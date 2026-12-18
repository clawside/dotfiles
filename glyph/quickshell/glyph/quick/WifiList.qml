import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.components

// Lista de redes Wi-Fi (nmcli) con scroll: 4 visibles, rueda del ratón para el resto.
Item {
    id: root
    property bool open: false
    property var nets: []
    property string busy: ""
    property string msg: ""

    implicitHeight: open ? Math.min(flick.height + 12, 216) : 0
    visible: open
    clip: true

    function parse(s) {
        const out = []
        const seen = {}
        for (const line of s.split("\n")) {
            if (!line.trim()) continue
            const parts = []
            let cur = ""
            for (let i = 0; i < line.length; i++) {
                if (line[i] === "\\" && line[i + 1] === ":") { cur += ":"; i++; continue }
                if (line[i] === ":") { parts.push(cur); cur = ""; continue }
                cur += line[i]
            }
            parts.push(cur)
            const ssid = (parts[0] || "").trim()
            if (!ssid || seen[ssid]) continue
            seen[ssid] = true
            out.push({ ssid: ssid, signal: parseInt(parts[1] || "0"), secure: parts[2] !== "" && parts[2] !== "--" })
        }
        out.sort((a, b) => b.signal - a.signal)
        return out.slice(0, 14)
    }

    Process {
        id: scan
        command: ["sh", "-c", "nmcli -t -f SSID,SIGNAL,SECURITY device wifi list --rescan no 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: root.nets = root.parse(text)
        }
    }

    Timer {
        interval: 8000
        repeat: true
        running: root.open
        triggeredOnStart: true
        onTriggered: scan.running = true
    }

    onOpenChanged: if (open) { msg = ""; scan.running = true }

    function connect(ssid) {
        busy = ssid
        msg = ""
        Quickshell.execDetached(["systemd-run", "--user", "--collect",
                                 "nmcli", "device", "wifi", "connect", ssid])
        wait.start()
    }

    Timer {
        id: wait
        interval: 5000
        repeat: false
        onTriggered: {
            busy = ""
            msg = "si no conectó, falta la contraseña"
            scan.running = true
        }
    }

    Flickable {
        id: flick
        width: parent.width
        height: Math.min(col.height, 204)
        contentHeight: col.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height

        WheelHandler {
            onWheel: (e) => {
                const max = Math.max(0, flick.contentHeight - flick.height)
                flick.contentY = Math.max(0, Math.min(max, flick.contentY - e.angleDelta.y / 2))
            }
        }

        Column {
            id: col
            width: flick.width
            spacing: 6

            Repeater {
                model: root.nets
                delegate: Rectangle {
                    required property var modelData
                    width: col.width
                    height: 46
                    radius: 23
                    color: rowHover.hovered ? Theme.s3 : Theme.s2

                    HoverHandler { id: rowHover }

                    Text {
                        anchors { left: parent.left; leftMargin: 18; verticalCenter: parent.verticalCenter }
                        width: parent.width - 130
                        elide: Text.ElideRight
                        text: modelData.ssid
                        font { family: Theme.ui; pixelSize: 15; weight: Font.DemiBold }
                        color: Theme.fg
                    }
                    Text {
                        anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
                        text: (modelData.secure ? "\u{F033E}  " : "") + modelData.signal + "%"
                        font { family: Theme.mono; pixelSize: 11 }
                        color: Theme.grey
                    }
                    TapHandler { onTapped: root.connect(modelData.ssid) }
                }
            }

            Text {
                visible: root.nets.length === 0
                text: "sin redes · girando…"
                font { family: Theme.mono; pixelSize: 12 }
                color: Theme.grey
                leftPadding: 8
            }
        }
    }

    Text {
        visible: root.msg !== ""
        anchors { top: flick.bottom; topMargin: 4; left: parent.left; leftMargin: 8 }
        text: root.msg
        font { family: Theme.mono; pixelSize: 11 }
        color: Theme.grey
    }
}
