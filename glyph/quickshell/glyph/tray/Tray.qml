import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import qs
import "../components"

// Bandeja del sistema: icono en la barra que abre un panel con las apps
// en segundo plano (Discord, Steam, Telegram, VPN...). Clic en un icono
// lo activa; clic derecho abre su menu si lo tiene.
PanelWindow {
    id: root

    property bool open: false
    function toggle() { open = !open; }
    function close() { open = false; }

    property real t: open ? 1 : 0
    Behavior on t { NumberAnimation { duration: Theme.t; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }

    readonly property int count: SystemTray.items.values.length

    visible: t > 0
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.namespace: "glyph-tray"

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
        width: 320
        height: content.implicitHeight + 44
        opacity: root.t
        radius: 36
        color: Theme.s1
        border { width: 1; color: Theme.s2 }
        focus: true
        Keys.onPressed: e => { if (e.key === Qt.Key_Escape) root.close(); }
        MouseArea { anchors.fill: parent }

        Column {
            id: content
            x: 22
            y: 22
            width: parent.width - 44
            spacing: 14

            Text {
                text: root.count ? "Bandeja · " + root.count : "Bandeja vacia"
                color: Theme.grey
                font.pixelSize: 11
                font.letterSpacing: 1.2
                font.capitalization: Font.AllUppercase
            }

            Flow {
                width: parent.width
                spacing: 12

                Repeater {
                    model: SystemTray.items

                    Rectangle {
                        required property var modelData
                        width: 48
                        height: 48
                        radius: 12
                        color: hover.hovered ? Theme.fg : Theme.s2

                        Image {
                            anchors.centerIn: parent
                            width: 22
                            height: 22
                            source: modelData.icon || ""
                            sourceSize { width: 22; height: 22 }
                            smooth: true
                        }

                        HoverHandler { id: hover }
                        TapHandler {
                            acceptedButtons: Qt.LeftButton
                            onTapped: { modelData.activate(); root.close(); }
                        }
                        TapHandler {
                            acceptedButtons: Qt.RightButton
                            onTapped: if (modelData.hasMenu) modelData.display(root, 0, 0)
                        }
                    }
                }
            }

            Text {
                visible: !root.count
                width: parent.width
                wrapMode: Text.WordWrap
                text: "Ninguna aplicacion esta registrando su icono."
                color: Theme.grey
                font.pixelSize: 12
            }
        }
    }
    }
}
