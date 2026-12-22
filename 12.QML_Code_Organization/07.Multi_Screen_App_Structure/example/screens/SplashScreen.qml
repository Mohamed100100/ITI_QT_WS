// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / screens/SplashScreen.qml
// ----------------------------------------------------------------------------
// SCREEN 1 of 3 — Splash.
//
// Structure:
//   ┌──────────────────────────────────────────────┐
//   │ centered hero: logo + app title + tagline    │
//   │ animated progress bar + percentage           │
//   │ Skip button                                  │
//   │ footer: "Screen 1 of 3 · SplashScreen.qml"   │
//   └──────────────────────────────────────────────┘
//
// A splash screen is simple, so it stays ONE file with no shared components.
// It owns only its boot progress and emits finished() when it is done; the app
// shell (Main.qml) listens and replaces it with HomeScreen.
// ============================================================================

// QtQuick: Rectangle, Timer, NumberAnimation, anchors.
import QtQuick

// QtQuick.Controls: Button, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, Layout.* properties.
import QtQuick.Layouts

// Parent directory: Theme tokens.
import ".."

Rectangle {
    id: root

    color: Theme.bg

    // ------------------------------------------------------------------------
    // Public API: navigation intent only. The splash never touches StackView.
    // ------------------------------------------------------------------------
    signal finished()

    // Guards against emitting finished() twice (timer + Skip button).
    property bool _booted: false
    property real bootProgress: 0

    function finish() {
        if (_booted)
            return
        _booted = true
        root.finished()
    }

    // Auto-finish after a short boot delay and animate the progress bar.
    Timer {
        interval: 2000
        running: true
        repeat: false
        onTriggered: root.finish()
    }

    NumberAnimation {
        target: root
        property: "bootProgress"
        from: 0
        to: 1
        duration: 1700
        easing.type: Easing.InOutQuad
        running: true
    }

    // Decorative backdrop disc (purely visual, private).
    Rectangle {
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height) * 0.72
        height: width
        radius: width / 2
        color: Theme.surface
        opacity: 0.45
    }

    ColumnLayout {
        anchors.centerIn: parent
        width: Math.min(parent.width - 120, 460)
        spacing: Theme.spacingMedium

        // Logo: rounded disc + music note (no external image asset needed).
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 112
            Layout.preferredHeight: 112
            radius: 56
            color: Theme.surfaceRaised
            border.color: Theme.accent
            border.width: 2

            Label {
                anchors.centerIn: parent
                text: "♪"
                color: Theme.accent
                font.pixelSize: 52
                font.bold: true
            }
        }

        Label {
            Layout.fillWidth: true
            text: "Audio Player"
            color: Theme.textPrimary
            font.pixelSize: Theme.fontHero
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
        }

        Label {
            Layout.fillWidth: true
            text: "Multi-screen QML app · Splash → Home → Info"
            color: Theme.textSecondary
            font.pixelSize: Theme.fontMedium
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
        }

        Item { Layout.preferredHeight: Theme.spacingSmall }

        // Progress bar drawn from rectangles so it works with every style.
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 8
            radius: 4
            color: Theme.surfaceRaised
            border.color: Theme.border
            border.width: 1

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: parent.width * root.bootProgress
                radius: 4
                color: Theme.accent
            }
        }

        Label {
            Layout.fillWidth: true
            text: Math.round(root.bootProgress * 100) + "%"
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
            horizontalAlignment: Text.AlignHCenter
        }

        Button {
            Layout.alignment: Qt.AlignHCenter
            text: "Skip →"
            onClicked: root.finish()
        }
    }

    // Footer labels (private implementation).
    Label {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: Theme.spacingLarge
        text: "Screen 1 of 3 · SplashScreen.qml"
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
    }

    Label {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Theme.spacingLarge
        text: "Simple screen: one file, no header/components"
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
    }
}
