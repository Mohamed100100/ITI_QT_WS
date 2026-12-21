// ============================================================================
// 09.QuickControls / 04.Dial_Knob / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — Dial (also called a "knob").
// Goal  : show the rotary control:
//           • from / to / value / stepSize
//           • wrap: true for a continuous 0–360° rotation
//           • styling the knob with custom `background` and `handle`
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Translate, Rotation.
import QtQuick

// QtQuick.Controls: Dial, Button, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 740
    visible: true
    minimumWidth: 860
    minimumHeight: 680
    title: qsTr("09.04 — Dial / Knob")

    color: "#12141c"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Dial — a rotary control (\"knob\")"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Dial lets the user rotate a handle between `from` and `to`. `stepSize` snaps the value, `wrap` lets it jump from the end back to the start, and the default look can be replaced with your own `background` and `handle`."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD ROW
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 400
            spacing: 16

            // ================================================================
            // CARD 1 — basic dial with from / to / value / stepSize
            // ================================================================
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Label {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 16
                    text: "1 · Basic Dial (0 – 100)"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 10

                    Dial {
                        id: volumeDial
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 150
                        Layout.preferredHeight: 150

                        from: 0
                        to: 100
                        value: 25
                        stepSize: 1
                    }

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Value: " + Math.round(volumeDial.value)
                        color: "#7aa2f7"
                        font.pixelSize: 18
                        font.bold: true
                    }

                    // Small buttons to nudge the value programmatically.
                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 8

                        Button {
                            text: "−10"
                            onClicked: volumeDial.value = Math.max(volumeDial.from,
                                                                    volumeDial.value - 10)
                        }

                        Button {
                            text: "+10"
                            onClicked: volumeDial.value = Math.min(volumeDial.to,
                                                                    volumeDial.value + 10)
                        }
                    }
                }
            }

            // ================================================================
            // CARD 2 — wrap
            // ================================================================
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Label {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 16
                    text: "2 · wrap: true (0 – 360°)"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 10

                    Dial {
                        id: angleDial
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 150
                        Layout.preferredHeight: 150

                        from: 0
                        to: 360
                        value: 90
                        stepSize: 5
                        // wrap allows crossing from 360 back to 0.
                        wrap: true
                    }

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Angle: " + Math.round(angleDial.value) + "°"
                        color: "#7aa2f7"
                        font.pixelSize: 18
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Drag past the end and the value wraps around to the start."
                        color: "#7c86a8"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
            }

            // ================================================================
            // CARD 3 — custom knob look (background + handle)
            // ================================================================
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Label {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 16
                    text: "3 · Custom knob (styled Dial)"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 10

                    // A Dial with custom background and handle: this is the
                    // usual way to build a "knob" look from the stock Dial.
                    Dial {
                        id: knob
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 150
                        Layout.preferredHeight: 150

                        from: 0
                        to: 100
                        value: 60
                        stepSize: 1

                        // Round face.
                        background: Rectangle {
                            implicitWidth: 150
                            implicitHeight: 150
                            x: knob.leftPadding
                            y: knob.topPadding
                            width: knob.availableWidth
                            height: knob.availableHeight
                            radius: width / 2
                            color: "#202433"
                            border.color: knob.activeFocus ? "#7aa2f7" : "#2f3547"
                            border.width: 2
                        }

                        // Small marker that rotates around the centre by
                        // knob.angle (0° points up).
                        handle: Rectangle {
                            x: knob.background.x + knob.background.width / 2 - width / 2
                            y: knob.background.y + knob.background.height / 2 - height / 2
                            width: 16
                            height: 16
                            radius: width / 2
                            color: knob.pressed ? "#7aa2f7" : "white"

                            transform: [
                                Translate {
                                    y: -Math.min(knob.background.width,
                                                 knob.background.height) * 0.4
                                       + (knob.handle ? knob.handle.height / 2 : 0)
                                },
                                Rotation {
                                    angle: knob.angle
                                    origin.x: knob.handle ? knob.handle.width / 2 : 0
                                    origin.y: knob.handle ? knob.handle.height / 2 : 0
                                }
                            ]
                        }
                    }

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Volume: " + Math.round(knob.value) + "%"
                        color: "#7aa2f7"
                        font.pixelSize: 18
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "background and handle are plain items — replace them to build any knob design."
                        color: "#7c86a8"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // FOOTER NOTE
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Dial is the control; \"knob\" is just the common name for its look. The same value API (from, to, value, stepSize, wrap) works in every style."
            color: "#7c86a8"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        Item { Layout.fillHeight: true }
    }
}
