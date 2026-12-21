// ============================================================================
// 09.QuickControls / 09.Slider / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — Slider.
// Goal  : show the single-handle slider:
//           • from / to / value / stepSize
//           • orientation: Qt.Horizontal (default) and Qt.Vertical
//           • live: false → value updates only when the handle is released
//           • pressed / moved / valueChanged signals
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle.
import QtQuick

// QtQuick.Controls: Slider, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 760
    visible: true
    minimumWidth: 860
    minimumHeight: 700
    title: qsTr("09.09 — Slider")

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
            text: "Slider — pick one value along a track"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Slider is the one-handle control. Use `from` and `to` for the limits, `stepSize` for snapping, and `orientation` to lay it out vertically. By default `value` changes live while dragging."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD 1 — horizontal slider
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 230
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            Label {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 16
                text: "1 · Horizontal slider — volume (0 – 100)"
                color: "white"
                font.pixelSize: 16
                font.bold: true
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                anchors.topMargin: 54
                spacing: 12

                Slider {
                    id: volumeSlider
                    Layout.fillWidth: true
                    from: 0
                    to: 100
                    value: 50
                    stepSize: 1

                    // onMoved fires only for user interaction.
                    onMoved: console.log("volume moved to", Math.round(value))
                }

                RowLayout {
                    Layout.fillWidth: true

                    Label {
                        text: "Volume: " + Math.round(volumeSlider.value) + "%"
                        color: "#7aa2f7"
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Item { Layout.fillWidth: true }

                    Label {
                        text: volumeSlider.pressed ? "dragging…" : "released"
                        color: "#7c86a8"
                        font.pixelSize: 12
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // CARD ROW
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 320
            spacing: 16

            // ================================================================
            // CARD 2 — vertical slider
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
                    text: "2 · Vertical slider — brightness (0 – 255)"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 24

                    Slider {
                        id: brightnessSlider
                        Layout.preferredWidth: 70
                        Layout.preferredHeight: 180
                        Layout.alignment: Qt.AlignVCenter

                        orientation: Qt.Vertical
                        from: 0
                        to: 255
                        value: 128
                        stepSize: 1
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 8

                        Label {
                            text: "Brightness: " + Math.round(brightnessSlider.value)
                            color: "#7aa2f7"
                            font.pixelSize: 18
                            font.bold: true
                        }

                        Label {
                            Layout.fillWidth: true
                            text: "With orientation: Qt.Vertical the track runs bottom-to-top."
                            color: "#7c86a8"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }

            // ================================================================
            // CARD 3 — stepSize and live: false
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
                    text: "3 · stepSize: 10 and live: false"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 12

                    // stepSize snaps the value; live: false only updates the
                    // bound value when the user releases the handle.
                    Slider {
                        id: stepSlider
                        Layout.fillWidth: true
                        from: 0
                        to: 100
                        value: 40
                        stepSize: 10
                        live: false
                    }

                    Label {
                        text: "Value: " + stepSlider.value
                        color: "#7aa2f7"
                        font.pixelSize: 18
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Drag the handle and release: the label only updates on release because live is false. Values snap to multiples of 10."
                        color: "#7c86a8"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }

        Item { Layout.fillHeight: true }
    }
}
