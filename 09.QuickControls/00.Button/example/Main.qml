// ============================================================================
// 09.QuickControls / 00.Button / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — Button (and RoundButton).
// Goal  : show the button's variants and signals:
//           • text, highlighted, flat, enabled
//           • checkable / checked / toggled
//           • RoundButton
//           • pressed → released → clicked lifecycle
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item, property bindings.
import QtQuick

// QtQuick.Controls: Button, RoundButton, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout and the Layout.* attached properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 760
    visible: true
    minimumWidth: 860
    minimumHeight: 700
    title: qsTr("09.00 — Button")

    // Window background color.
    color: "#12141c"

    // Status line text, updated by the buttons below.
    property string status: "Ready — click a button"
    // Counter for the RoundButton demo.
    property int count: 0

    // Outer page stack.
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Button — a clickable control"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Button is Qt Quick Controls' push button. It comes with text, visual variants (highlighted, flat, disabled), an optional checkable mode and signals for every stage of a click."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD 1 — the visual variants
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 220
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            Label {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 16
                text: "Variants — standard, highlighted, flat, disabled"
                color: "white"
                font.pixelSize: 16
                font.bold: true
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 16
                anchors.topMargin: 54
                spacing: 12

                // Normal button: uses the style's accent color on press.
                Button {
                    text: "Standard"
                    onClicked: root.status = "Standard clicked"
                }

                // highlighted: true gives the button the style's accent color.
                Button {
                    text: "Highlighted"
                    highlighted: true
                    onClicked: root.status = "Highlighted clicked"
                }

                // flat: true removes the background until hovered/pressed.
                Button {
                    text: "Flat"
                    flat: true
                    onClicked: root.status = "Flat clicked"
                }

                // enabled: false greys the button and blocks all input.
                Button {
                    text: "Disabled"
                    enabled: false
                }

                // Spacer: pushes the buttons to the left.
                Item { Layout.fillWidth: true }
            }
        }

        // --------------------------------------------------------------------
        // CARD ROW — checkable buttons and RoundButton
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 280
            spacing: 16

            // ================================================================
            // CARD 2 — checkable buttons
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
                    text: "Checkable buttons — toggle on/off"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 10

                    // checkable: true turns the button into a two-state button.
                    // `checked` holds the state and `toggled` fires on change.
                    Button {
                        text: "Bold"
                        checkable: true
                        Layout.fillWidth: true
                        onToggled: root.status = "Bold: " + (checked ? "ON" : "OFF")
                    }

                    Button {
                        text: "Italic"
                        checkable: true
                        Layout.fillWidth: true
                        onToggled: root.status = "Italic: " + (checked ? "ON" : "OFF")
                    }

                    Button {
                        text: "Underline"
                        checkable: true
                        checked: true
                        Layout.fillWidth: true
                        onToggled: root.status = "Underline: " + (checked ? "ON" : "OFF")
                    }
                }
            }

            // ================================================================
            // CARD 3 — RoundButton and the click lifecycle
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
                    text: "RoundButton and click signals"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 12

                    // RoundButton is a circular Button — good for + / − / icons.
                    RowLayout {
                        spacing: 12

                        RoundButton {
                            text: "+"
                            onClicked: {
                                root.count += 1
                                root.status = "RoundButton + → count " + root.count
                            }
                        }

                        Label {
                            text: "Count: " + root.count
                            color: "white"
                            font.pixelSize: 18
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                        }

                        RoundButton {
                            text: "−"
                            onClicked: {
                                root.count = Math.max(0, root.count - 1)
                                root.status = "RoundButton − → count " + root.count
                            }
                        }
                    }

                    // Shows the three main signals in order.
                    Button {
                        text: "Watch pressed / released / clicked"
                        Layout.fillWidth: true
                        onPressed: root.status = "pressed"
                        onReleased: root.status = "released"
                        onClicked: root.status = "clicked (after released)"
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Tip: `clicked` fires only after a press and a release inside the button."
                        color: "#7c86a8"
                        font.pixelSize: 11
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // STATUS BAR — reflects the last action.
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 52
            radius: 10
            color: "#202433"
            border.color: "#2f3547"

            Label {
                anchors.fill: parent
                anchors.leftMargin: 16
                verticalAlignment: Text.AlignVCenter
                text: root.status
                color: "#c0caf5"
                font.pixelSize: 14
                elide: Text.ElideRight
            }
        }
    }
}
