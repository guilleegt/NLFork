import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import org.streetpea.chiaking

Popup {
    id: menu
    anchors.centerIn: Overlay.overlay
    width: 380
    padding: 24
    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape

    background: Rectangle {
        radius: 16
        color: "#f0141a24"
        border.color: "#334a63"
    }

    contentItem: ColumnLayout {
        spacing: 14

        Label {
            text: qsTr("Color")
            font.pixelSize: 24
            font.weight: Font.DemiBold
            color: "white"
        }
        CheckBox {
            id: check
            focus: true
            text: qsTr("Color de Veyra")
            checked: Chiaki.window.veyraColor
            onToggled: Chiaki.window.veyraColor = checked
            Keys.onReturnPressed: { toggle(); toggled(); }
        }
        Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            color: "#aab7c8"
            text: check.checked
                  ? qsTr("Exposición +1,00 · Contraste +6 · Luces -12 · Sombras +18 · Blancos +4 · Negros -2 · Intensidad +50 · Saturación +8 · Textura +100 · Eliminar neblina +100")
                  : qsTr("Color original de NLFork.")
        }
        Label {
            text: qsTr("Insert o Esc para cerrar")
            font.pixelSize: 12
            color: "#6f7f94"
        }
    }
}
