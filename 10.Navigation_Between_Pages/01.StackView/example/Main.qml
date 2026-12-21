// ============================================================================
// 10.Navigation_Between_Pages / 01.StackView / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Navigation — StackView (push / pop history).
// Goal  : show how StackView behaves like a navigation stack:
//           • initialItem / push() / pop() / replace() / pop(null)
//           • passing parameters to a pushed page: push(component, { ... })
//           • depth and currentItem change as the stack grows and shrinks
//           • recursive drill-down pages (a details page pushing another)
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
pragma ComponentBehavior: Bound

import QtQuick

// QtQuick.Controls: StackView, Page, Button, Label.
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
    title: qsTr("10.01 — StackView")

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
            text: "StackView — push, pop and replace pages"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "StackView keeps a history stack of pages. push() adds a page on top, pop() goes back, replace() swaps the current page, and pop(null) returns to the root. Use it for wizards, settings sub-pages and drill-down flows."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD — the navigation stack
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

                // Toolbar above the stack: controls driven from the outside.
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    // Back is only meaningful when something is below the top.
                    Button {
                        text: "‹ Pop back"
                        enabled: stack.depth > 1
                        onClicked: stack.pop()
                    }

                    // pop(null) unwinds the whole history back to the root page.
                    Button {
                        text: "Pop to root"
                        enabled: stack.depth > 1
                        onClicked: stack.pop(null)
                    }

                    Item { Layout.fillWidth: true }

                    Label {
                        text: "depth: " + stack.depth
                              + (stack.depth > 1 ? "  ·  can go back" : "  ·  root page")
                        color: "#7aa2f7"
                        font.pixelSize: 13
                        font.bold: true
                    }
                }

                // Thin divider between toolbar and pages.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: "#2f3547"
                }

                // ------------------------------------------------------------------
                // THE STACK VIEW
                // ------------------------------------------------------------------
                // initialItem is the page shown first; the stack starts at depth 1.
                StackView {
                    id: stack
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    initialItem: homeComponent

                    // Fires whenever the top page changes (push, pop, replace).
                    onCurrentItemChanged: console.log("StackView currentItem changed, depth =", depth)
                }
            }
        }

        // --------------------------------------------------------------------
        // FOOTER HINT
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Pages are Components here: push(detailsComponent, { itemId: 42 }) creates a fresh page and applies the properties before it is shown."
            color: "#7c86a8"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }
    }

    // ========================================================================
    // PAGE 1 — Home (the root page)
    // ========================================================================
    Component {
        id: homeComponent

        Page {
            id: homePage

            // Every page paints its own dark card background.
            background: Rectangle {
                color: "#181b26"
                radius: 12
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 14

                Label {
                    text: "Home — the root page"
                    color: "white"
                    font.pixelSize: 22
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "This page is the initialItem of the StackView. The buttons below push new pages on top of it; the stack keeps this Home page alive underneath, so returning to it restores it unchanged."
                    color: "#9aa5ce"
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    // push(component, properties) creates a Details page and
                    // passes two values: itemId and itemName.
                    Button {
                        text: "Open item #42"
                        onClicked: stack.push(detailsComponent, {
                            itemId: 42,
                            itemName: "Mechanical Keyboard"
                        })
                    }

                    Button {
                        text: "Open item #7"
                        onClicked: stack.push(detailsComponent, {
                            itemId: 7,
                            itemName: "USB-C Hub"
                        })
                    }

                    // A multi-step wizard pushes a fresh page per step.
                    Button {
                        text: "Start wizard"
                        onClicked: stack.push(wizardComponent, { step: 1 })
                    }

                    // replace() swaps the top page instead of growing the stack.
                    Button {
                        text: "Replace with Settings"
                        onClicked: stack.replace(settingsComponent)
                    }
                }

                Label {
                    Layout.fillWidth: true
                    text: "Tip: click 'Open item #42', then push another detail from that page — depth grows to 3 and Pop back unwinds one level at a time."
                    color: "#7c86a8"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                Item { Layout.fillHeight: true }
            }
        }
    }

    // ========================================================================
    // PAGE 2 — Details (receives itemId and itemName via push())
    // ========================================================================
    Component {
        id: detailsComponent

        Page {
            id: detailsPage

            // Properties declared on the page become the properties that
            // push(component, { itemId: 42, ... }) sets before the page appears.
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
                    text: "Details — " + detailsPage.itemName
                    color: "white"
                    font.pixelSize: 22
                    font.bold: true
                }

                // Shows the parameter values passed through push().
                Label {
                    Layout.fillWidth: true
                    text: "Received through push(): itemId = " + detailsPage.itemId
                          + ", itemName = \"" + detailsPage.itemName + "\""
                    color: "#7aa2f7"
                    font.pixelSize: 15
                    font.bold: true
                    wrapMode: Text.WordWrap
                }

                Label {
                    Layout.fillWidth: true
                    text: "Each push(detailsComponent, …) creates a new instance of this page. Pushing again from here nests another Details page on top — a typical drill-down flow."
                    color: "#9aa5ce"
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    // Recursive drill-down: push the same component with new
                    // parameters. The previous page stays on the stack below.
                    Button {
                        text: "Drill down (" + (detailsPage.itemId + 1) + ")"
                        onClicked: stack.push(detailsComponent, {
                            itemId: detailsPage.itemId + 1,
                            itemName: "Nested item #" + (detailsPage.itemId + 1)
                        })
                    }

                    Button {
                        text: "‹ Pop back"
                        onClicked: stack.pop()
                    }

                    Button {
                        text: "Replace with Settings"
                        onClicked: stack.replace(settingsComponent)
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }
    }

    // ========================================================================
    // PAGE 3 — Wizard (one pushed page per step)
    // ========================================================================
    Component {
        id: wizardComponent

        Page {
            id: wizardPage

            // Which step this instance represents. push(..., { step: n })
            // sets it before the page is created for display.
            property int step: 1

            background: Rectangle {
                color: "#181b26"
                radius: 12
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 14

                Label {
                    text: "Wizard — step " + wizardPage.step + " of 3"
                    color: "white"
                    font.pixelSize: 22
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: wizardPage.step === 1
                          ? "Step 1: choose an account type. Press Next to push step 2."
                          : wizardPage.step === 2
                            ? "Step 2: fill in your details. Press Next to push step 3."
                            : "Step 3: review and finish. Finish pops all the way back to Home."
                    color: "#9aa5ce"
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }

                // Each wizard step is a separate stack entry, so Back / Pop
                // moves one step at a time and keeps the earlier steps alive.
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "‹ Back one step"
                        enabled: stack.depth > 1
                        onClicked: stack.pop()
                    }

                    Button {
                        text: "Next step ›"
                        visible: wizardPage.step < 3
                        onClicked: stack.push(wizardComponent, {
                            step: wizardPage.step + 1
                        })
                    }

                    Button {
                        text: "Finish — back to root"
                        visible: wizardPage.step === 3
                        onClicked: stack.pop(null)
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }
    }

    // ========================================================================
    // PAGE 4 — Settings (reached with replace(), not push())
    // ========================================================================
    Component {
        id: settingsComponent

        Page {
            id: settingsPage

            background: Rectangle {
                color: "#181b26"
                radius: 12
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 14

                Label {
                    text: "Settings — swapped in with replace()"
                    color: "white"
                    font.pixelSize: 22
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "replace() destroyed the page that was on top and put this Settings page in its place. The stack depth did not change, so Pop back returns to whatever was below the replaced page."
                    color: "#9aa5ce"
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "‹ Pop back"
                        enabled: stack.depth > 1
                        onClicked: stack.pop()
                    }

                    Button {
                        text: "Pop to root"
                        enabled: stack.depth > 1
                        onClicked: stack.pop(null)
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }
    }
}
