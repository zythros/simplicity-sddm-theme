import QtQuick
import QtQuick.Controls.Basic

// Terminal-style input: green on black, border brightens when focused.
TextField {
    id: control

    readonly property color accent: config.matrixColor || "#00ff41"

    color: accent
    font.family: config.fontFamily || "monospace"
    placeholderTextColor: Qt.darker(accent, 2.2)
    selectionColor: accent
    selectedTextColor: "black"

    background: Rectangle {
        implicitWidth: 100
        implicitHeight: 32
        color: "black"
        border.width: 1
        border.color: control.activeFocus ? control.accent : Qt.darker(control.accent, 2.2)

        Behavior on border.color {
            ColorAnimation { duration: 120 }
        }
    }
}
