import QtQuick
import QtQuick.Controls.Basic

TextField {
    id: control
    color: "#efefef"
    placeholderTextColor: "gray"
    background: Rectangle {
        implicitWidth: 100
        implicitHeight: 30
        color: activeFocus ? Qt.rgba(0, 0, 0, 0.7) : Qt.rgba(0, 0, 0, 0.5)
        radius: 5

        Behavior on color {
            PropertyAnimation { duration: 150 }
        }
    }
}
