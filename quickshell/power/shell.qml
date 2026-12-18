// Menú de apagado, a juego con el OSD y el widget de música
// Se lanza con: qs -c power  (se cierra solo al elegir, con Esc o con clic fuera)
import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

ShellRoot {
    id: root

    readonly property color dimBg: Qt.rgba(10 / 255, 11 / 255, 13 / 255, 0.55)
    readonly property color cardBg: Qt.rgba(20 / 255, 22 / 255, 25 / 255, 0.72)
    readonly property color cardBorder: Qt.rgba(1, 1, 1, 0.08)
    readonly property color selBg: "#3a414b"
    readonly property color fgColor: "#d4d7dc"
    readonly property color labelColor: "#9aa3ad"

    // Suspender bloquea solo: hypridle tiene before_sleep_cmd = loginctl lock-session
    readonly property var actions: [
        { icon: "󰌾", label: "Bloquear",  cmd: "hyprlock" },
        { icon: "󰤄", label: "Suspender", cmd: "systemctl suspend" },
        { icon: "󰍃", label: "Salir",     cmd: "systemctl --user stop hyprland-session.target; hyprctl dispatch 'hl.dsp.exit()'" },
        { icon: "󰜉", label: "Reiniciar", cmd: "systemctl reboot" },
        { icon: "󰐥", label: "Apagar",    cmd: "systemctl poweroff" }
    ]

    property int selected: 0

    function run(i) {
        Quickshell.execDetached(["sh", "-c", actions[i].cmd]);
        Qt.quit();
    }

    PanelWindow {
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "power-menu"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: root.dimBg

        // Clic fuera de los botones cierra el menú
        MouseArea {
            anchors.fill: parent
            onClicked: Qt.quit()
        }

        Item {
            anchors.fill: parent
            focus: true
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Escape)
                    Qt.quit();
                else if (event.key === Qt.Key_Left || event.key === Qt.Key_H)
                    root.selected = (root.selected + root.actions.length - 1) % root.actions.length;
                else if (event.key === Qt.Key_Right || event.key === Qt.Key_L || event.key === Qt.Key_Tab)
                    root.selected = (root.selected + 1) % root.actions.length;
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
                    root.run(root.selected);
                else
                    return;
                event.accepted = true;
            }
        }

        Rectangle {
            anchors.centerIn: parent
            implicitWidth: row.implicitWidth + 28
            implicitHeight: row.implicitHeight + 28
            radius: 22
            color: root.cardBg
            border.color: root.cardBorder
            border.width: 1

            // Que los clics dentro de la tarjeta no la cierren
            MouseArea { anchors.fill: parent }

            RowLayout {
                id: row
                anchors.centerIn: parent
                spacing: 10

                Repeater {
                    model: root.actions

                    Rectangle {
                        required property var modelData
                        required property int index
                        readonly property bool active: root.selected === index

                        implicitWidth: 104
                        implicitHeight: 104
                        radius: 16
                        color: active ? root.selBg : "transparent"
                        Behavior on color { ColorAnimation { duration: 120 } }

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 8

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: modelData.icon
                                color: root.fgColor
                                font.family: "Maple Mono NF"
                                font.pixelSize: 32
                            }
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: modelData.label
                                color: active ? root.fgColor : root.labelColor
                                font.family: "Inter"
                                font.pixelSize: 13
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: root.selected = index
                            onClicked: root.run(index)
                        }
                    }
                }
            }
        }
    }
}
