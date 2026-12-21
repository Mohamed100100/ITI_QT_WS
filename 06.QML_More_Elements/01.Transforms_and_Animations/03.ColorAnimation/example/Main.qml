// ============================================================================
// 06.QML_More_Elements / 01.Transforms_and_Animations / 03.ColorAnimation
//   / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : ColorAnimation — animate a colour property between two values.
//
// One explicit ColorAnimation names its target and property. Each button
// changes the target colour, copies the current swatch colour into `from`,
// sets `to`, and restarts the animation.
//
// Run : build with CMake (see example/CMakeLists.txt), or `qml Main.qml`.
// ============================================================================

// QtQuick: Window, Rectangle, ColorAnimation.
import QtQuick

// QtQuick.Controls: Label, Button.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

Window {
    id: root

    // Window size and dark background shared by the chapter examples.
    width: 880
    height: 560
    minimumWidth: 680
    minimumHeight: 480
    visible: true
    title: qsTr("06.03 — ColorAnimation")
    color: "#12141c"

    // Feedback text shown under the swatch.
    property string status: "Idle — pick a palette colour"
    property string targetName: "Accent blue"

    // Stop any running animation, start from the current colour, animate to
    // the requested target colour.
    function animateTo(nextColor, name) {
        root.targetName = name
        colorAnimation.stop()
        colorAnimation.from = swatch.color
        colorAnimation.to = nextColor
        colorAnimation.start()
        root.status = "Animating to " + name + " …"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // Header.
        Label {
            Layout.fillWidth: true
            text: "ColorAnimation — interpolate a color property"
            color: "white"
            font.pixelSize: 22
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "ColorAnimation blends from one colour to another over its duration. Here one explicit animation targets the swatch's color property and is restarted with a new target on every click."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // Preview card: the animated swatch.
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 12

                    Label {
                        text: "Animated swatch"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    // The swatch's `color` property is the animation target.
                    Rectangle {
                        id: swatch
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 12
                        color: "#7aa2f7"
                        border.color: "#2f3547"
                        border.width: 1

                        Label {
                            anchors.centerIn: parent
                            text: root.targetName
                            color: "#12141c"
                            font.pixelSize: 16
                            font.bold: true
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        text: root.status
                        color: "#e79ac4"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }
                }
            }

            // Controls card: choose a target colour.
            Rectangle {
                Layout.preferredWidth: 300
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 10

                    Label {
                        Layout.fillWidth: true
                        text: "Choose the target colour"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Button {
                        Layout.fillWidth: true
                        text: "Accent blue (#7aa2f7)"
                        onClicked: root.animateTo("#7aa2f7", "Accent blue")
                    }

                    Button {
                        Layout.fillWidth: true
                        text: "Success green (#5fd39a)"
                        onClicked: root.animateTo("#5fd39a", "Success green")
                    }

                    Button {
                        Layout.fillWidth: true
                        text: "Amber (#ffd166)"
                        onClicked: root.animateTo("#ffd166", "Amber")
                    }

                    Button {
                        Layout.fillWidth: true
                        text: "Pink (#e79ac4)"
                        onClicked: root.animateTo("#e79ac4", "Pink")
                    }

                    Label {
                        Layout.fillWidth: true
                        Layout.topMargin: 6
                        text: "The animation declares target: swatch and property: \"color\". animateTo() sets from/to and restarts it from the current colour."
                        color: "#9aa5ce"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }

    // Explicit ColorAnimation: it is not attached to a property, so it names
    // its target and property. from/to are assigned in animateTo().
    ColorAnimation {
        id: colorAnimation
        target: swatch
        property: "color"
        duration: 900
        easing.type: Easing.InOutQuad
        onFinished: root.status = "Finished → " + root.targetName
    }
}
