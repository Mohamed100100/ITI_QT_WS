// ============================================================================
// 10.Navigation_Between_Pages / 03.TabBar_StackLayout / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Navigation — TabBar + StackLayout (persistent tabs).
// Goal  : show the persistent-tabs pattern where pages stay alive:
//           • TabBar holds TabButtons and exposes currentIndex
//           • StackLayout shows exactly the child at currentIndex
//           • changing tabs hides a page instead of destroying it, so
//             counters, sliders, typing and scroll positions survive
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item, ListView.
import QtQuick

// QtQuick.Controls: TabBar, TabButton, Button, CheckBox, Slider, TextField,
//                   Switch, ScrollBar, Label.
import QtQuick.Controls

// QtQuick.Layouts: StackLayout, ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 780
    visible: true
    minimumWidth: 860
    minimumHeight: 700
    title: qsTr("10.03 — TabBar + StackLayout")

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
            text: "TabBar + StackLayout — persistent tabs"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "TabBar tracks the selected tab in currentIndex. Bind a StackLayout's currentIndex to it and only one page is shown. Unlike a Loader or a StackView pop, the hidden pages stay alive — so their state is kept."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD — tabs + pages
        // --------------------------------------------------------------------
        Rectangle {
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
                // TAB BAR
                // ------------------------------------------------------------
                // Palette entries make the default Basic-style TabButtons
                // readable on our dark card.
                TabBar {
                    id: tabBar
                    Layout.fillWidth: true
                    palette.windowText: "white"
                    palette.brightText: "#9aa5ce"
                    palette.window: "#252a3a"
                    palette.dark: "#202433"
                    palette.mid: "#2f3547"

                    TabButton { text: "Dashboard" }
                    TabButton { text: "Notes" }
                    TabButton { text: "Profile" }
                }

                // Divider below the tab bar.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: "#2f3547"
                }

                // ------------------------------------------------------------
                // STACK LAYOUT — one child per tab, all kept alive.
                // ------------------------------------------------------------
                StackLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    // The binding is the whole wiring: selecting a tab shows
                    // the page with the same index. No handler needed.
                    currentIndex: tabBar.currentIndex

                    // ========================================================
                    // TAB 0 — Dashboard
                    // ========================================================
                    Rectangle {
                        id: dashboardPage
                        color: "transparent"

                        // Local state that survives tab switches.
                        property int refreshCount: 0

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 14

                            Label {
                                text: "Dashboard"
                                color: "white"
                                font.pixelSize: 22
                                font.bold: true
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "This page is hidden when you switch tabs, not destroyed. Change the counter and the slider, visit the Notes tab, then come back — both keep their values."
                                color: "#9aa5ce"
                                font.pixelSize: 14
                                wrapMode: Text.WordWrap
                            }

                            // Counter state
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 12

                                Button {
                                    text: "Refresh +1"
                                    onClicked: dashboardPage.refreshCount += 1
                                }

                                Label {
                                    text: "Refresh count: " + dashboardPage.refreshCount
                                    color: "#7aa2f7"
                                    font.pixelSize: 16
                                    font.bold: true
                                }

                                Item { Layout.fillWidth: true }
                            }

                            // Slider state
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 12

                                Label {
                                    text: "Items per page: " + Math.round(itemsSlider.value)
                                    color: "#c0caf5"
                                    font.pixelSize: 14
                                    Layout.preferredWidth: 160
                                }

                                Slider {
                                    id: itemsSlider
                                    Layout.fillWidth: true
                                    from: 5
                                    to: 50
                                    value: 20
                                    stepSize: 1
                                }
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "TabBar.currentIndex = " + tabBar.currentIndex
                                      + "  ·  count = " + tabBar.count
                                color: "#7c86a8"
                                font.pixelSize: 12
                            }

                            Item { Layout.fillHeight: true }
                        }
                    }

                    // ========================================================
                    // TAB 1 — Notes (a ListView whose scroll position survives)
                    // ========================================================
                    Rectangle {
                        color: "transparent"

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 10

                            Label {
                                text: "Notes"
                                color: "white"
                                font.pixelSize: 22
                                font.bold: true
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "Scroll the list, switch to another tab and come back — the ListView is still alive, so contentY is preserved."
                                color: "#9aa5ce"
                                font.pixelSize: 14
                                wrapMode: Text.WordWrap
                            }

                            ListView {
                                id: notesList
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                clip: true
                                spacing: 6
                                model: 40

                                delegate: Rectangle {
                                    id: noteDelegate

                                    required property int index

                                    width: ListView.view.width
                                    height: 44
                                    radius: 8
                                    color: noteDelegate.index % 2 === 0 ? "#202433" : "#252a3a"

                                    Label {
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.left: parent.left
                                        anchors.leftMargin: 12
                                        text: "Note " + (noteDelegate.index + 1)
                                              + " — scroll me, switch tabs, come back"
                                        color: "#c0caf5"
                                        font.pixelSize: 13
                                    }
                                }

                                // Attached scroll bar for the notes list.
                                ScrollBar.vertical: ScrollBar {
                                    policy: ScrollBar.AsNeeded
                                }
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "scroll offset: " + Math.round(notesList.contentY)
                                      + " / " + Math.round(Math.max(0, notesList.contentHeight
                                                                    - notesList.height))
                                color: "#7c86a8"
                                font.pixelSize: 12
                            }
                        }
                    }

                    // ========================================================
                    // TAB 2 — Profile (form inputs survive tab switches)
                    // ========================================================
                    Rectangle {
                        color: "transparent"

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 14

                            Label {
                                text: "Profile"
                                color: "white"
                                font.pixelSize: 22
                                font.bold: true
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "Type a name and toggle the switches. Switch to Dashboard and back — the form keeps what you entered because the page was never unloaded."
                                color: "#9aa5ce"
                                font.pixelSize: 14
                                wrapMode: Text.WordWrap
                            }

                            TextField {
                                id: nameField
                                Layout.fillWidth: true
                                placeholderText: "Type your name…"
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
                                text: "Name: " + (nameField.text.length > 0
                                                 ? nameField.text
                                                 : "(not set yet)")
                                color: "#7aa2f7"
                                font.pixelSize: 14
                                font.bold: true
                            }

                            Switch {
                                id: notificationsSwitch
                                text: "Email notifications"
                                checked: true
                                palette.windowText: "white"
                                palette.text: "white"
                            }

                            CheckBox {
                                id: autoSaveCheck
                                text: "Auto-save drafts"
                                checked: true
                                palette.windowText: "white"
                                palette.text: "white"
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "State read-out: notifications="
                                      + (notificationsSwitch.checked ? "on" : "off")
                                      + ", auto-save="
                                      + (autoSaveCheck.checked ? "on" : "off")
                                color: "#7c86a8"
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                            }

                            Item { Layout.fillHeight: true }
                        }
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // FOOTER HINT
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "StackLayout keeps all tabs instantiated. For many heavy pages, consider a Loader or a StackView so unused pages can be freed."
            color: "#7c86a8"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }
    }
}
