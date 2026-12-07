import QtQuick
import QtQuick.Controls.Basic

// Terminal-style dropdown (user and session pickers).
ComboBox {
    id: control

    readonly property color accent: config.matrixColor || "#00ff41"
    readonly property color accentDim: Qt.darker(accent, 2.2)

    font.family: config.fontFamily || "monospace"

    delegate: ItemDelegate {
        id: itemDelegate
        text: model.realName ? model.realName : model.name
        width: control.width
        font: control.font
        highlighted: control.highlightedIndex === index

        contentItem: Text {
            text: itemDelegate.text
            color: itemDelegate.highlighted ? "black" : control.accent
            font: itemDelegate.font
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            color: itemDelegate.highlighted ? control.accent : "black"
        }
    }

    indicator: Canvas {
        id: canvas
        x: control.width - width - control.rightPadding
        y: control.topPadding + (control.availableHeight - height) / 2
        width: 12
        height: 8
        contextType: "2d"

        Connections {
            target: control
            function onPressedChanged() { canvas.requestPaint(); }
        }

        onPaint: {
            context.reset();
            context.moveTo(0, 0);
            context.lineTo(width, 0);
            context.lineTo(width / 2, height);
            context.closePath();
            context.fillStyle = "" + control.accent;
            context.fill();
        }
    }

    contentItem: Text {
        leftPadding: 8
        rightPadding: control.indicator.width + control.spacing

        text: control.displayText ? control.displayText : getValue()
        font: control.font
        color: control.accent
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    background: Rectangle {
        implicitWidth: 120
        implicitHeight: 32
        color: "black"
        border.width: 1
        border.color: (control.activeFocus || control.pressed) ? control.accent : control.accentDim

        Behavior on border.color {
            ColorAnimation { duration: 120 }
        }
    }

    popup: Popup {
        y: control.height - 1
        width: control.width
        implicitHeight: contentItem.implicitHeight + 2
        padding: 1

        contentItem: ListView {
            clip: true
            implicitHeight: contentHeight
            model: control.popup.visible ? control.delegateModel : null
            currentIndex: control.highlightedIndex
            ScrollIndicator.vertical: ScrollIndicator { }
        }

        background: Rectangle {
            color: "black"
            border.color: control.accent
            border.width: 1
        }
    }

    function getValue() {
        var items = control.delegateModel.items
        var index = control.currentIndex
        if (0 <= index && index < items.count) {
            return items.get(index).model.name
        }
        // index error, return last user
        else {
            return userModel.lastUser
        }
    }
}
