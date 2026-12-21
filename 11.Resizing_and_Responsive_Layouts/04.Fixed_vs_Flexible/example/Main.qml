// ============================================================================
// 11.Resizing_and_Responsive_Layouts / 04.Fixed_vs_Flexible / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Resizing — deliberately mixing fixed-size items and flexible items.
// Goal  : decide for every element whether it follows the parent or stays fixed:
//           • fixed-size: tiles, avatar, version badge, action button
//             (implicit size / preferred size + maximum size, fillWidth: false)
//           • flexible: header title, bio, form fields, main card
//             (Layout.fillWidth / Layout.fillHeight / anchors)
//           • capped width: a form column that fills up to 560 px, then stays
//             centered in the remaining space — readable on very wide windows
//           • text that shrinks well: elide for single-line titles, wrapMode
//             for paragraphs
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
import QtQuick

// QtQuick.Controls: Button, CheckBox, Label, TextField.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* attached properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 1000
    height: 760
    visible: true
    minimumWidth: 560
    minimumHeight: 640
    title: qsTr("11.04 — Fixed vs Flexible Sizing")
    color: "#12141c"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 12

        // --------------------------------------------------------------------
        // HEADER — title is flexible (elides), badge and button are fixed size.
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Label {
                Layout.fillWidth: true
                text: "Fixed vs flexible — each element chooses one"
                color: "white"
                font.pixelSize: 22
                font.bold: true
                elide: Text.ElideRight
            }

            // Fixed-size version badge: never stretches, keeps 84 × 30.
            Rectangle {
                Layout.fillWidth: false
                Layout.fillHeight: false
                Layout.preferredWidth: 84
                Layout.maximumWidth: 84
                Layout.preferredHeight: 30
                Layout.maximumHeight: 30
                radius: 15
                color: "#202433"
                border.color: "#2f3547"

                Label {
                    anchors.centerIn: parent
                    text: "v1.0 · fixed"
                    color: "#9aa5ce"
                    font.pixelSize: 11
                }
            }

            // Fixed-width button: width stays 92 px; height is the control's
            // implicit height, which does not grow with the window.
            Button {
                Layout.fillWidth: false
                Layout.preferredWidth: 92
                Layout.maximumWidth: 92
                text: "Reset"
                onClicked: {
                    root.width = 1000
                    root.height = 760
                    nameField.text = ""
                    emailField.text = ""
                }
            }
        }

        // --------------------------------------------------------------------
        // FIXED TILES — three 110 × 66 tiles that keep their size; the spacer
        // takes all the remaining width so the tiles never stretch.
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Rectangle {
                Layout.fillWidth: false
                Layout.fillHeight: false
                Layout.preferredWidth: 110
                Layout.maximumWidth: 110
                Layout.preferredHeight: 66
                Layout.maximumHeight: 66
                radius: 10
                color: "#1f2a44"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 2

                    Label {
                        text: "Fixed tile"
                        color: "#9aa5ce"
                        font.pixelSize: 11
                    }

                    Label {
                        text: "110 × 66"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: false
                Layout.fillHeight: false
                Layout.preferredWidth: 110
                Layout.maximumWidth: 110
                Layout.preferredHeight: 66
                Layout.maximumHeight: 66
                radius: 10
                color: "#203a32"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 2

                    Label {
                        text: "Fixed tile"
                        color: "#9aa5ce"
                        font.pixelSize: 11
                    }

                    Label {
                        text: "110 × 66"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: false
                Layout.fillHeight: false
                Layout.preferredWidth: 110
                Layout.maximumWidth: 110
                Layout.preferredHeight: 66
                Layout.maximumHeight: 66
                radius: 10
                color: "#3a2735"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 2

                    Label {
                        text: "Fixed tile"
                        color: "#9aa5ce"
                        font.pixelSize: 11
                    }

                    Label {
                        text: "110 × 66"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }
                }
            }

            // Spacer with fillWidth: true absorbs all leftover width.
            Item { Layout.fillWidth: true }

            Label {
                Layout.fillWidth: false
                text: "extra space →"
                color: "#7c86a8"
                font.pixelSize: 12
            }
        }

        // --------------------------------------------------------------------
        // MAIN CARD — flexible in both directions (fills the rest of the window).
        // --------------------------------------------------------------------
        Rectangle {
            id: profileCard

            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                // ------------------------------------------------------------
                // PROFILE ROW — fixed avatar, flexible text, fixed button.
                // ------------------------------------------------------------
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    // Fixed 60 × 60 avatar circle.
                    Rectangle {
                        Layout.fillWidth: false
                        Layout.fillHeight: false
                        Layout.preferredWidth: 60
                        Layout.maximumWidth: 60
                        Layout.preferredHeight: 60
                        Layout.maximumHeight: 60
                        radius: 30
                        color: "#2d2a4a"
                        border.color: "#b79cff"

                        Label {
                            anchors.centerIn: parent
                            text: "AC"
                            color: "#b79cff"
                            font.pixelSize: 18
                            font.bold: true
                        }
                    }

                    // Flexible text column: takes all width left by avatar and button.
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        Label {
                            Layout.fillWidth: true
                            text: "Alex Carter — Product Designer"
                            color: "white"
                            font.pixelSize: 17
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        Label {
                            Layout.fillWidth: true
                            text: "This paragraph wraps to whatever width is left between the fixed avatar and the fixed Follow button. Drag the window narrower and watch the text reflow instead of pushing the button off-screen."
                            color: "#9aa5ce"
                            font.pixelSize: 13
                            wrapMode: Text.WordWrap
                        }
                    }

                    // Fixed-width action button, top-aligned with the avatar.
                    Button {
                        Layout.fillWidth: false
                        Layout.preferredWidth: 96
                        Layout.maximumWidth: 96
                        Layout.alignment: Qt.AlignTop
                        text: "Follow"
                    }
                }

                // Divider fills the card width.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: "#2f3547"
                }

                // ------------------------------------------------------------
                // CAPPED FORM — fills the card up to 560 px, then centers
                // itself in the remaining space instead of stretching forever.
                // ------------------------------------------------------------
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    ColumnLayout {
                        id: formColumn

                        // Anchored top/bottom + explicit centered width capped
                        // at 560 px. Math.min keeps it inside narrow windows.
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.min(parent.width, 560)
                        spacing: 10

                        Label {
                            Layout.fillWidth: true
                            text: "Profile form — centered, width capped at 560 px"
                            color: "white"
                            font.pixelSize: 15
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        Label {
                            Layout.fillWidth: true
                            text: "Display name"
                            color: "#9aa5ce"
                            font.pixelSize: 12
                        }

                        TextField {
                            id: nameField
                            Layout.fillWidth: true
                            placeholderText: "Type a name…"
                            color: "white"
                            placeholderTextColor: "#7c86a8"
                            background: Rectangle {
                                color: "#202433"
                                radius: 8
                                border.color: nameField.activeFocus ? "#7aa2f7" : "#2f3547"
                                border.width: 1
                            }
                        }

                        Label {
                            Layout.fillWidth: true
                            text: "Email address"
                            color: "#9aa5ce"
                            font.pixelSize: 12
                        }

                        TextField {
                            id: emailField
                            Layout.fillWidth: true
                            placeholderText: "name@example.com"
                            color: "white"
                            placeholderTextColor: "#7c86a8"
                            background: Rectangle {
                                color: "#202433"
                                radius: 8
                                border.color: emailField.activeFocus ? "#7aa2f7" : "#2f3547"
                                border.width: 1
                            }
                        }

                        // Bottom action row: flexible checkbox + fixed buttons.
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            CheckBox {
                                text: "Public profile"
                                checked: true
                                palette.windowText: "white"
                                palette.text: "white"
                            }

                            Item { Layout.fillWidth: true }

                            Button {
                                Layout.fillWidth: false
                                text: "Cancel"
                                onClicked: {
                                    nameField.text = ""
                                    emailField.text = ""
                                }
                            }

                            Button {
                                Layout.fillWidth: false
                                text: "Save"
                                highlighted: true
                            }
                        }

                        // Live sizes: card fills the window, form is capped at 560.
                        Label {
                            Layout.fillWidth: true
                            text: "card: " + Math.round(profileCard.width) + " × "
                                  + Math.round(profileCard.height)
                                  + "  ·  form: " + Math.round(formColumn.width)
                                  + " (max 560)  ·  avatar: 60 fixed  ·  button: 96 fixed"
                            color: "#7aa2f7"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }

                        Item { Layout.fillHeight: true }
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // FOOTER — the rule of thumb.
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Rule: make an item flexible only when it should use the extra space; everything else should declare its fixed implicit / preferred size and keep fillWidth/fillHeight false."
            color: "#7c86a8"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }
}
