import QtQuick
import QtQuick.Controls

import org.streetpea.chiaking

Popup {
    id: menu
    anchors.centerIn: Overlay.overlay
    width: 420
    height: 270
    padding: 0
    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape

    readonly property bool active: Chiaki.window.veyraColor

    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 180 }
        NumberAnimation { property: "scale"; from: 0.8; to: 1; duration: 320; easing.type: Easing.OutBack }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; to: 0; duration: 140 }
        NumberAnimation { property: "scale"; to: 0.9; duration: 140 }
    }

    // Animated gradient frame
    background: Rectangle {
        radius: 24
        property real shift: 0
        NumberAnimation on shift { from: 0; to: 1; duration: 2400; loops: Animation.Infinite; running: menu.visible }
        function wave(offset) {
            const t = 0.5 + 0.5 * Math.sin((shift + offset) * 2 * Math.PI);
            return Qt.rgba(0.55 + 0.45 * t, 0.05 + 0.45 * t * t, 0.25 * (1 - t) + 0.05, 1);
        }
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: menu.background.wave(0.0) }
            GradientStop { position: 0.5; color: menu.background.wave(0.33) }
            GradientStop { position: 1.0; color: menu.background.wave(0.66) }
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: 3
            radius: 21
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#2a0a10" }
                GradientStop { position: 1.0; color: "#080506" }
            }
        }
    }

    contentItem: Item {
        Column {
            anchors.centerIn: parent
            spacing: 18

            Image {
                anchors.horizontalCenter: parent.horizontalCenter
                source: "qrc:/icons/nlfork.svg"
                sourceSize: Qt.size(84, 84)
            }

            // Modern switch in place of a checkbox
            AbstractButton {
                id: toggleButton
                anchors.horizontalCenter: parent.horizontalCenter
                width: 340
                height: 76
                focus: true
                checkable: true
                checked: menu.active
                onToggled: Chiaki.window.veyraColor = checked
                Keys.onReturnPressed: { toggle(); toggled(); }
                Accessible.name: "GTA VI Realista"

                background: Rectangle {
                    radius: 18
                    color: toggleButton.hovered ? "#2bffffff" : "#18ffffff"
                    border.width: 1
                    border.color: menu.active ? "#ff3b4a" : "#3a2a2d"
                    Behavior on color { ColorAnimation { duration: 150 } }
                }
                contentItem: Item {
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 20
                        anchors.verticalCenter: parent.verticalCenter
                        text: "GTA VI Realista"
                        color: "white"
                        font.pixelSize: 22
                        font.bold: true
                    }
                    Rectangle {
                        anchors.right: parent.right
                        anchors.rightMargin: 18
                        anchors.verticalCenter: parent.verticalCenter
                        width: 68
                        height: 36
                        radius: 18
                        color: menu.active ? "#e8192c" : "#3a3335"
                        Behavior on color { ColorAnimation { duration: 220 } }
                        Rectangle {
                            y: 4
                            x: menu.active ? 36 : 4
                            width: 28
                            height: 28
                            radius: 14
                            color: "white"
                            Behavior on x { NumberAnimation { duration: 260; easing.type: Easing.OutBack } }
                        }
                    }
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: menu.active ? "ACTIVADO" : "DESACTIVADO"
                color: menu.active ? "#ff6a4a" : "#8f777a"
                font.pixelSize: 14
                font.bold: true
                font.letterSpacing: 3
            }
        }
    }
}
