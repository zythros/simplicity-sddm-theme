import QtQuick
import QtQuick.Controls.Basic

// Outlined green button; fills solid green on hover/focus/press.
Button {
    id: control

    readonly property color accent: config.matrixColor || "#00ff41"
    readonly property bool lit: control.down || control.hovered || control.activeFocus

    font.family: config.fontFamily || "monospace"
    hoverEnabled: true

    contentItem: Text {
        text: control.text.toUpperCase()
        font: control.font
        color: control.lit ? "black" : control.accent
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    background: Rectangle {
        implicitWidth: 110
        implicitHeight: 30
        color: control.lit ? control.accent : Qt.rgba(0, 0, 0, 0.8)
        border.color: control.accent
        border.width: 1

        Behavior on color {
            ColorAnimation { duration: 120 }
        }
    }
}
