import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts

import SddmComponents

import "SimpleControls" as Simple

// Green "Matrix" look: digital rain on black, a terminal-style login box.
// Tunables live in theme.conf (matrixColor, fontFamily, rain, rainSpeed).
Rectangle {
    id: root

    readonly property color accent: config.matrixColor || "#00ff41"
    readonly property color accentDim: Qt.darker(accent, 2.2)
    readonly property string monoFont: config.fontFamily || "monospace"
    readonly property bool rainEnabled: config.rain !== "false"

    color: "black"
    width: 640
    height: 480

    LayoutMirroring.enabled: Qt.locale().textDirection == Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    TextConstants { id: textConstants }

    Connections {
        target: sddm

        function onLoginSucceeded() {}

        function onLoginFailed() {
            pw_entry.clear()
            pw_entry.focus = true

            errorMsgContainer.visible = true
        }
    }

    // ── Digital rain ─────────────────────────────────────────────────────
    // Each column has one falling "head". Every frame the whole canvas is
    // dimmed a little, so older characters fade into a trail behind it.
    Canvas {
        id: rain

        anchors.fill: parent
        visible: root.rainEnabled
        renderStrategy: Canvas.Cooperative

        readonly property int cell: 18
        readonly property string glyphs:
            "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ@#$%&*+=<>:;|/\\"
        readonly property string headColor: "" + Qt.lighter(root.accent, 1.8)
        readonly property string bodyColor: "" + root.accent
        property var drops: []
        property var heads: []

        function glyph() {
            return glyphs.charAt(Math.floor(Math.random() * glyphs.length))
        }

        function resetDrops() {
            var cols = Math.ceil(width / cell)
            var rows = Math.ceil(height / cell)
            var d = []
            for (var i = 0; i < cols; i++)
                d.push(-Math.floor(Math.random() * rows))   // staggered start
            drops = d
            heads = []
            if (available) {
                var ctx = getContext("2d")
                ctx.fillStyle = "black"
                ctx.fillRect(0, 0, width, height)
            }
        }

        onWidthChanged: resetDrops()
        onHeightChanged: resetDrops()
        onAvailableChanged: resetDrops()

        onPaint: {
            var ctx = getContext("2d")
            var rows = Math.ceil(height / cell)

            ctx.fillStyle = "rgba(0, 0, 0, 0.07)"
            ctx.fillRect(0, 0, width, height)
            ctx.font = "bold " + (cell - 4) + "px '" + root.monoFont + "'"
            ctx.textBaseline = "top"

            // Last frame's bright heads become normal green characters.
            for (var h = 0; h < heads.length; h++) {
                ctx.fillStyle = "black"
                ctx.fillRect(heads[h].x, heads[h].y, cell, cell)
                ctx.fillStyle = bodyColor
                ctx.fillText(glyph(), heads[h].x + 2, heads[h].y + 1)
            }

            var newHeads = []
            ctx.fillStyle = headColor
            for (var i = 0; i < drops.length; i++) {
                var y = drops[i]
                if (y >= 0) {
                    ctx.fillText(glyph(), i * cell + 2, y * cell + 1)
                    newHeads.push({ x: i * cell, y: y * cell })
                }
                drops[i] = (y > rows && Math.random() > 0.975) ? 0 : y + 1
            }
            heads = newHeads
        }

        Timer {
            interval: parseInt(config.rainSpeed) || 50
            repeat: true
            running: rain.visible
            onTriggered: rain.requestPaint()
        }
    }

    // ── Login box ────────────────────────────────────────────────────────
    RectangularShadow {
        anchors.fill: container
        color: root.accent
        opacity: 0.45
        blur: 30
        spread: 2
    }

    Rectangle {
        id: container

        anchors.centerIn: parent
        color: Qt.rgba(0, 0, 0, 0.88)
        border.color: root.accent
        border.width: 1

        width: 360
        height: loginColumnLayout.implicitHeight + 50

        ColumnLayout {
            id: loginColumnLayout

            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 25
            }
            spacing: 8

            Text {
                id: timelb
                color: root.accent
                font.family: root.monoFont
                font.pointSize: 30
                font.bold: true
                text: Qt.formatTime(new Date(), "HH:mm:ss")
                Layout.alignment: Qt.AlignHCenter

                layer.enabled: true
                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowColor: root.accent
                    shadowBlur: 0.6
                    shadowHorizontalOffset: 0
                    shadowVerticalOffset: 0
                }
            }

            Text {
                id: datelb
                color: root.accentDim
                font.family: root.monoFont
                font.pointSize: 10
                text: Qt.formatDate(new Date(), "yyyy-MM-dd  dddd").toUpperCase()
                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: 10
            }

            // "> wake up, <user>..." typed out one letter at a time.
            Text {
                id: wakeup
                // Same name the user dropdown shows (realName, else login name).
                property string full: {
                    user_entry.currentIndex     // re-evaluate when the user changes
                    var name = user_entry.currentText || user_entry.getValue() || ""
                    return "> wake up, " + name.toLowerCase() + "..."
                }
                property int shown: 0
                property bool cursorOn: true

                color: root.accent
                font.family: root.monoFont
                font.pointSize: 11
                text: full.substring(0, shown) + (cursorOn ? "█" : " ")
                Layout.fillWidth: true
                Layout.bottomMargin: 4

                onFullChanged: shown = 0

                Timer {
                    interval: 70
                    repeat: true
                    running: wakeup.shown < wakeup.full.length
                    onTriggered: wakeup.shown++
                }
                Timer {
                    interval: 530
                    repeat: true
                    running: true
                    onTriggered: wakeup.cursorOn = !wakeup.cursorOn
                }
            }

            Simple.ComboBox {
                id: user_entry
                model: userModel
                currentIndex: userModel.lastIndex
                textRole: "realName"
                KeyNavigation.backtab: session
                KeyNavigation.tab: pw_entry
                Layout.fillWidth: true
            }

            Simple.TextField {
                id: pw_entry
                echoMode: TextInput.Password
                passwordCharacter: "*"
                focus: true
                placeholderText: "password"
                onAccepted: sddm.login(user_entry.getValue(), pw_entry.text, session.currentIndex)
                KeyNavigation.backtab: user_entry
                KeyNavigation.tab: session
                Layout.fillWidth: true
            }

            Simple.ComboBox {
                id: session
                currentIndex: sessionModel.lastIndex
                model: sessionModel
                textRole: "name"
                visible: sessionModel.count > 1
                Layout.fillWidth: true
                KeyNavigation.backtab: pw_entry
                KeyNavigation.tab: suspend
            }

            Rectangle {
                id: errorMsgContainer
                color: "transparent"
                border.color: "#ff3b3b"
                border.width: 1
                clip: true
                visible: false
                implicitHeight: 30
                Layout.fillWidth: true

                Label {
                    anchors.centerIn: parent
                    text: "ACCESS DENIED"
                    color: "#ff3b3b"
                    font.family: root.monoFont
                    font.bold: true
                    font.letterSpacing: 3
                    horizontalAlignment: Qt.AlignHCenter
                }
            }
        }
    }

    // ── Power buttons ────────────────────────────────────────────────────
    RowLayout {
        id: powerRowLayout
        anchors {
            bottom: parent.bottom
            bottomMargin: 25
            horizontalCenter: parent.horizontalCenter
        }
        spacing: 10

        Simple.Button {
            id: suspend
            text: textConstants.suspend
            onClicked: sddm.suspend()
            visible: sddm.canSuspend
            KeyNavigation.backtab: session
            KeyNavigation.tab: hibernate
        }

        Simple.Button {
            id: hibernate
            text: textConstants.hibernate
            onClicked: sddm.hibernate()
            visible: sddm.canHibernate
            KeyNavigation.backtab: suspend
            KeyNavigation.tab: restart
        }

        Simple.Button {
            id: restart
            text: textConstants.reboot
            onClicked: sddm.reboot()
            visible: sddm.canReboot
            KeyNavigation.backtab: suspend; KeyNavigation.tab: shutdown
        }

        Simple.Button {
            id: shutdown
            text: textConstants.shutdown
            onClicked: sddm.powerOff()
            visible: sddm.canPowerOff
            KeyNavigation.backtab: restart; KeyNavigation.tab: user_entry
        }
    }

    Timer {
        interval: 500
        repeat: true
        running: true
        onTriggered: {
            var now = new Date()
            timelb.text = Qt.formatTime(now, "HH:mm:ss")
            datelb.text = Qt.formatDate(now, "yyyy-MM-dd  dddd").toUpperCase()
        }
    }
}
