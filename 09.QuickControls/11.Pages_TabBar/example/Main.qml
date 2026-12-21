// ============================================================================
// 09.QuickControls / 11.Pages_TabBar / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — Pages, TabBar and StackView.
// Goal  : show the two common navigation patterns:
//           • TabBar + StackLayout: switch between tabs with the same index
//           • StackView + Page: push / pop a page stack (back navigation)
//           • TabButton: one tab button inside a TabBar
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
import QtQuick

// QtQuick.Controls: TabBar, TabButton, StackView, Page, Button, Switch, Label.
import QtQuick.Controls

// QtQuick.Layouts: StackLayout, ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 760
    visible: true
    minimumWidth: 860
    minimumHeight: 700
    title: qsTr("09.11 — Pages + TabBar")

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
            text: "TabBar + Pages — tabbed navigation and a page stack"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "TabBar holds TabButtons and reports currentIndex. Bind a StackLayout's currentIndex to it and exactly one page is shown. Inside a tab, a StackView + Page gives you push/pop navigation."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // TABS
        // --------------------------------------------------------------------
        TabBar {
            id: tabBar
            Layout.fillWidth: true

            TabButton { text: "Home" }
            TabButton { text: "Profile" }
            TabButton { text: "Settings" }
        }

        // --------------------------------------------------------------------
        // PAGES — one per tab, shown by currentIndex
        // --------------------------------------------------------------------
        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // The StackLayout shows the child whose index matches the tab.
            currentIndex: tabBar.currentIndex

            // ================================================================
            // TAB 0 — Home: a StackView with two Pages
            // ================================================================
            Rectangle {
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1
                radius: 14

                StackView {
                    id: stackView
                    anchors.fill: parent
                    anchors.margins: 12

                    // The first Page shown when the StackView appears.
                    initialItem: pageAComponent

                    // Simple depth indicator, bound to the stack.
                    Label {
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 8
                        text: "stack depth: " + stackView.depth
                        color: "#7c86a8"
                        font.pixelSize: 11
                    }
                }
            }

            // ================================================================
            // TAB 1 — Profile
            // ================================================================
            Rectangle {
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1
                radius: 14

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 10

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Profile"
                        color: "white"
                        font.pixelSize: 24
                        font.bold: true
                    }

                    Label {
                        text: "This page is shown when TabBar.currentIndex is 1."
                        color: "#9aa5ce"
                        font.pixelSize: 14
                    }
                }
            }

            // ================================================================
            // TAB 2 — Settings
            // ================================================================
            Rectangle {
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1
                radius: 14

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 8

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Settings"
                        color: "white"
                        font.pixelSize: 24
                        font.bold: true
                    }

                    Switch { text: "Dark mode" }
                    Switch { text: "Notifications"; checked: true }
                }
            }
        }
    }

    // ------------------------------------------------------------------------
    // The two Pages used by the StackView in the Home tab.
    // They are declared as Components so StackView creates a fresh page each
    // time push() is called.
    // ------------------------------------------------------------------------

    Component {
        id: pageAComponent

        Page {
            background: Rectangle { color: "#202433"; radius: 10 }

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 14

                Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Home · StackView page A"
                    color: "white"
                    font.pixelSize: 22
                    font.bold: true
                }

                Label {
                    text: "This is a Page inside a StackView."
                    color: "#9aa5ce"
                    font.pixelSize: 13
                }

                Button {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Go to page B"
                    onClicked: stackView.push(pageBComponent)
                }
            }
        }
    }

    Component {
        id: pageBComponent

        Page {
            background: Rectangle { color: "#252a3a"; radius: 10 }

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 14

                Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Home · StackView page B"
                    color: "white"
                    font.pixelSize: 22
                    font.bold: true
                }

                Label {
                    text: "Pushed on top of page A. Pop to go back."
                    color: "#9aa5ce"
                    font.pixelSize: 13
                }

                Button {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Go back"
                    onClicked: stackView.pop()
                }
            }
        }
    }
}
