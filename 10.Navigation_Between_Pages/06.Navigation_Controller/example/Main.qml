// ============================================================================
// 10.Navigation_Between_Pages / 06.Navigation_Controller / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Navigation architecture — a central NavigationController.
// Goal  : show how pages can navigate by ROUTE NAME instead of hardcoding each
//         other's files or components:
//           • NavigationController.qml owns the route table and the StackView
//           • Main.qml registers every page once: nav.register("details", ...)
//           • pages call nav.navigate("details", { itemId: 42 }), nav.back()
//             and nav.reset("home") — they never mention another page's id
//           • the controller guards against unknown route names
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
pragma ComponentBehavior: Bound

import QtQuick

// QtQuick.Controls: StackView, Page, Button, Switch, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 780
    visible: true
    minimumWidth: 860
    minimumHeight: 700
    title: qsTr("10.06 — Navigation Controller")

    color: "#12141c"

    // Last controller message, shown in the footer.
    property string status: "Starting up…"

    // ------------------------------------------------------------------------
    // THE NAVIGATION CONTROLLER — one instance for the whole app.
    // ------------------------------------------------------------------------
    NavigationController {
        id: nav
        stackView: stack
    }

    // React to controller events (toolbar / status updates).
    Connections {
        target: nav

        function onNavigated(route) {
            root.status = "Navigated to route '" + route + "'  ·  depth "
                    + stack.depth
        }

        function onNavigationFailed(route) {
            root.status = "Navigation blocked: unknown route '" + route + "'"
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Navigation controller — pages navigate by route name"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Instead of pushing each other directly, pages ask a central controller to navigate to a named route. The controller resolves the route to a component, owns the StackView and its history, and rejects unknown names. Pages stay decoupled and easy to rename."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD — toolbar + controlled StackView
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

                // Toolbar: asks the controller, never touches the StackView
                // directly except for reading depth.
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "‹ Back"
                        enabled: stack.depth > 1
                        onClicked: nav.back()
                    }

                    Button {
                        text: "Reset to Home"
                        onClicked: nav.reset("home")
                    }

                    // Demonstrates the controller's unknown-route guard.
                    Button {
                        text: "Try unknown route"
                        onClicked: nav.navigate("does-not-exist")
                    }

                    Item { Layout.fillWidth: true }

                    Label {
                        text: "route: '" + nav.currentRoute + "'  ·  depth: " + stack.depth
                        color: "#7aa2f7"
                        font.pixelSize: 13
                        font.bold: true
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: "#2f3547"
                }

                // The StackView stays dumb: only the controller pushes/pops.
                StackView {
                    id: stack
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                }
            }
        }

        // --------------------------------------------------------------------
        // STATUS BAR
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

    // ========================================================================
    // ROUTE TABLE — register every page once, then start at "home".
    // ========================================================================
    Component.onCompleted: {
        nav.register("home", homeComponent)
        nav.register("details", detailsComponent)
        nav.register("settings", settingsComponent)
        nav.reset("home")
    }

    // ========================================================================
    // ROUTE: "home"
    // ========================================================================
    Component {
        id: homeComponent

        Page {
            background: Rectangle {
                color: "#181b26"
                radius: 12
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 14

                Label {
                    text: "Route: home"
                    color: "white"
                    font.pixelSize: 22
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "This page knows only route names: it calls nav.navigate(\"details\", …) and nav.navigate(\"settings\"). It never references another page's id, component or file."
                    color: "#9aa5ce"
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "Open item #42 → details"
                        onClicked: nav.navigate("details", {
                            itemId: 42,
                            itemName: "Mechanical Keyboard"
                        })
                    }

                    Button {
                        text: "Open settings"
                        onClicked: nav.navigate("settings")
                    }
                }

                Label {
                    Layout.fillWidth: true
                    text: "Behind the scenes navigate() pushes routes[\"details\"] onto the StackView, appends \"details\" to history and sets currentRoute. The toolbar and status bar update automatically."
                    color: "#7c86a8"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                Item { Layout.fillHeight: true }
            }
        }
    }

    // ========================================================================
    // ROUTE: "details" — receives params passed to nav.navigate()
    // ========================================================================
    Component {
        id: detailsComponent

        Page {
            id: detailsPage

            property int itemId: 0
            property string itemName: "Unnamed item"

            background: Rectangle {
                color: "#181b26"
                radius: 12
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 14

                Label {
                    text: "Route: details — " + detailsPage.itemName
                    color: "white"
                    font.pixelSize: 22
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "Parameters arrived as page properties: itemId = " + detailsPage.itemId
                          + ", itemName = \"" + detailsPage.itemName + "\""
                    color: "#7aa2f7"
                    font.pixelSize: 15
                    font.bold: true
                    wrapMode: Text.WordWrap
                }

                Label {
                    Layout.fillWidth: true
                    text: "Notice that this page never names Home or Settings either — it simply navigates to route names."
                    color: "#9aa5ce"
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "Drill down → details"
                        onClicked: nav.navigate("details", {
                            itemId: detailsPage.itemId + 1,
                            itemName: "Nested item #" + (detailsPage.itemId + 1)
                        })
                    }

                    Button {
                        text: "Go to settings →"
                        onClicked: nav.navigate("settings")
                    }

                    Button {
                        text: "‹ Back"
                        onClicked: nav.back()
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }
    }

    // ========================================================================
    // ROUTE: "settings"
    // ========================================================================
    Component {
        id: settingsComponent

        Page {
            background: Rectangle {
                color: "#181b26"
                radius: 12
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 14

                Label {
                    text: "Route: settings"
                    color: "white"
                    font.pixelSize: 22
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "This page can go back with nav.back(), or throw away the stack and start fresh at the home route with nav.reset(\"home\")."
                    color: "#9aa5ce"
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }

                Switch {
                    text: "Dark theme (demo setting)"
                    checked: true
                    palette.windowText: "white"
                    palette.text: "white"
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "Save and reset → home"
                        onClicked: nav.reset("home")
                    }

                    Button {
                        text: "‹ Back"
                        enabled: stack.depth > 1
                        onClicked: nav.back()
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }
    }
}
