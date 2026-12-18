import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import "../components"

// Uso de IA: pastilla compacta con el % de la ventana mas apretada
// (semana/mes de opencode-go), igual que la barra del rice de Sergio.
// Lee el JSON que publica el VPS y lo cachea.
PanelWindow {
    id: root

    property bool open: false
    function toggle() { open = !open; }
    function close() { open = false; }

    property real t: open ? 1 : 0
    Behavior on t { NumberAnimation { duration: Theme.t; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }

    readonly property string url: "https://inversionesjorrod.store/k/14f29f90665dd58b788d76ee/ai-usage.json"
    property var providers: []
    property string refreshed: ""
    property bool failed: false

    function refresh() {
        const xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            if (xhr.status === 200) {
                try {
                    const data = JSON.parse(xhr.responseText);
                    root.providers = (data.aiUsage && data.aiUsage.providers) || [];
                    root.refreshed = (data.aiUsage && data.aiUsage.refreshedAt) || "";
                    root.failed = false;
                } catch (e) { root.failed = true; }
            } else { root.failed = true; }
        };
        xhr.open("GET", root.url);
        xhr.send();
    }

    Component.onCompleted: refresh()
    Timer { interval: 120000; running: true; repeat: true; onTriggered: root.refresh() }

    // ventana mas apretada = menor % restante
    function tightest(provider) {
        let best = null;
        for (const w of provider.windows || []) {
            if (typeof w.usedPercent !== "number" || !isFinite(w.usedPercent)) continue;
            const left = Math.max(0, Math.min(100, 100 - w.usedPercent));
            if (best === null || left < best) best = left;
        }
        return best;
    }

    readonly property var primary: providers.length ? providers[0] : null
    readonly property var left: primary ? tightest(primary) : null
    readonly property color tone: left === null ? Theme.grey : left <= 10 ? Theme.red : left <= 30 ? Theme.grey : Theme.fg

    // --- Pastilla para la barra (se lee desde Bar.qml) ---
    function barText() { return left === null ? "--" : left + "%"; }

    visible: t > 0
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.namespace: "glyph-ai"

    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: 0.28 * root.t
        MouseArea { anchors.fill: parent; onClicked: root.close() }
    }

    Stage {
    Rectangle {
        id: card
        x: 92 - 24 * (1 - root.t)
        anchors.verticalCenter: parent.verticalCenter
        width: 360
        height: body.implicitHeight + 44
        opacity: root.t
        radius: 36
        color: Theme.s1
        border { width: 1; color: Theme.s2 }
        focus: true
        Keys.onPressed: e => { if (e.key === Qt.Key_Escape) root.close(); }
        MouseArea { anchors.fill: parent }

        Column {
            id: body
            x: 22
            y: 22
            width: parent.width - 44
            spacing: 16

            Text {
                text: primary ? primary.name : (root.failed ? "Sin conexion" : "Cargando")
                color: Theme.grey
                font.pixelSize: 11
                font.letterSpacing: 1.2
                font.capitalization: Font.AllUppercase
            }

            Repeater {
                model: primary ? primary.windows : []

                Column {
                    required property var modelData
                    width: body.width
                    spacing: 6

                    Item {
                        width: parent.width
                        height: 18
                        Text {
                            anchors.left: parent.left
                            text: {
                                const l = (modelData.label || "").toLowerCase();
                                if (l === "5 hours") return "Ventana 5h";
                                if (l === "weekly") return "Semana";
                                if (l === "monthly") return "Mes";
                                return modelData.label || "?";
                            }
                            color: Theme.fg
                            font.pixelSize: 13
                        }
                        Text {
                            anchors.right: parent.right
                            text: (typeof modelData.usedPercent === "number"
                                   ? (100 - modelData.usedPercent) + "% libre" : "--")
                            color: Theme.grey
                            font.pixelSize: 13
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 4
                        radius: 2
                        color: Theme.s3
                        Rectangle {
                            height: parent.height
                            radius: 2
                            width: parent.width * Math.max(0, Math.min(1,
                                (typeof modelData.usedPercent === "number"
                                 ? (100 - modelData.usedPercent) / 100 : 0)))
                            color: root.tone
                        }
                    }
                }
            }
        }
    }
    }
}
