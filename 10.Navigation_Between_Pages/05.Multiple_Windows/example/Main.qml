// ============================================================================
// 10.Navigation_Between_Pages / 05.Multiple_Windows / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Navigation — separate OS windows (multi-window flows).
// Goal  : show the three ways to open another window from QML:
//           1. a declarative Window declared in Main.qml, shown/hidden on demand
//           2. dynamic windows created at runtime with Component.createObject()
//           3. a modal window (modality) that blocks the main window
//         Prefer in-window navigation (StackView / tabs) for page flows; use
//         separate windows for inspectors, tools, dialogs and multi-monitor UIs.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
pragma ComponentBehavior: Bound

import QtQuick

// QtQuick.Controls: Button, TextField, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root (main) window of the application.
Window {
    id: root

    width: 980
    height: 800
    visible: true
    minimumWidth: 860
    minimumHeight: 740
    title: qsTr("10.05 — Multiple Windows")

    color: "#12141c"

    // ----------------------------------------------------------------
    // Shared state between the main window and its child windows.
    // ----------------------------------------------------------------
    property string status: "Main window ready"
    property string inspectorNote: "(nothing sent yet)"

    // Dynamic-window bookkeeping: keep references so the windows are not
    // garbage-collected, and count how many are currently open.
    property var dynamicWindows: []
    property int dynamicTotalCreated: 0

    // Create a new Window on every call from the Component below.
    function openDynamicWindow() {
        root.dynamicTotalCreated += 1
        const win = dynamicWindowComponent.createObject(root, {
            windowNumber: root.dynamicTotalCreated
        })
        if (!win) {
            root.status = "Failed to create a dynamic window"
            return
        }
        root.dynamicWindows.push(win)
        root.status = "Opened dynamic window #" + root.dynamicTotalCreated
            + " (open: " + root.dynamicWindows.length + ")"
    }

    // Called by each dynamic window from its onClosing handler.
    function forgetDynamicWindow(win, windowNumber) {
        const idx = root.dynamicWindows.indexOf(win)
        if (idx !== -1)
            root.dynamicWindows.splice(idx, 1)
        root.status = "Closed dynamic window #" + windowNumber
            + " (open: " + root.dynamicWindows.length + ")"
    }

    // Close every dynamic window (each close() triggers forgetDynamicWindow).
    function closeAllDynamicWindows() {
        const open = root.dynamicWindows.slice()
        for (let i = 0; i < open.length; ++i)
            open[i].close()
        if (open.length > 0)
            root.status = "Closed all " + open.length + " dynamic window(s)"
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
            text: "Multiple windows — separate OS windows from QML"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "A Window is a top-level OS window. Declare one in QML and call show() / close(), or create windows at runtime. Bindings between windows still work because they share the same QML engine."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // ROW OF CARDS — declarative child + dynamic windows
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // ================================================================
            // CARD 1 — declarative child Window
            // ================================================================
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

                    Label {
                        text: "1 · Declarative child window"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "inspectorWindow is declared once below in this same file (visible: false). Calling show() and close() only changes its visibility, so it keeps its contents between openings."
                        color: "#9aa5ce"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Button {
                            text: "Open Inspector"
                            onClicked: {
                                inspectorWindow.show()
                                inspectorWindow.raise()
                                root.status = "Inspector window opened"
                            }
                        }

                        Button {
                            text: "Close Inspector"
                            enabled: inspectorWindow.visible
                            onClicked: inspectorWindow.close()
                        }
                    }

                    // Bound directly to the property written by the inspector.
                    Label {
                        Layout.fillWidth: true
                        text: "Main window received: " + root.inspectorNote
                        color: "#7aa2f7"
                        font.pixelSize: 14
                        font.bold: true
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Window properties like visible are also bindable; transientParent keeps the inspector stacked above the main window."
                        color: "#7c86a8"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Item { Layout.fillHeight: true }
                }
            }

            // ================================================================
            // CARD 2 — dynamic windows
            // ================================================================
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

                    Label {
                        text: "2 · Dynamic windows — Component.createObject()"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Each click creates a brand-new Window instance from dynamicWindowComponent. Keep a reference to every created window (here in dynamicWindows) so it is not garbage-collected while open."
                        color: "#9aa5ce"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Button {
                            text: "Open dynamic window"
                            onClicked: root.openDynamicWindow()
                        }

                        Button {
                            text: "Close all dynamic"
                            enabled: root.dynamicWindows.length > 0
                            onClicked: root.closeAllDynamicWindows()
                        }
                    }

                    Label {
                        text: "Open: " + root.dynamicWindows.length
                              + "  ·  created so far: " + root.dynamicTotalCreated
                        color: "#7aa2f7"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Open several at once — each one is independent and carries its own window number."
                        color: "#7c86a8"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Item { Layout.fillHeight: true }
                }
            }
        }

        // --------------------------------------------------------------------
        // CARD 3 — modal window
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 160
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 16

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Label {
                        text: "3 · Modal dialog window"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "modalWindow sets modality: Qt.ApplicationModal, so while it is open the main window ignores input. Use this for confirmations and blocking dialogs; use in-window pages for everything else."
                        color: "#9aa5ce"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }
                }

                ColumnLayout {
                    spacing: 10

                    Button {
                        text: "Open modal window"
                        onClicked: {
                            modalWindow.show()
                            root.status = "Modal window opened"
                        }
                    }

                    Label {
                        text: modalWindow.visible ? "Modal is open" : "Modal is closed"
                        color: modalWindow.visible ? "#7aa2f7" : "#7c86a8"
                        font.pixelSize: 12
                        Layout.alignment: Qt.AlignHCenter
                    }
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
    // DECLARATIVE CHILD WINDOW — created once, hidden until show().
    // ========================================================================
    Window {
        id: inspectorWindow

        width: 440
        height: 300
        visible: false
        title: "Inspector — child window"
        color: "#1c1f2b"

        // Keep this window stacked above the main window.
        transientParent: root

        onClosing: root.status = "Inspector window closed"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 12

            Label {
                text: "Declarative child Window"
                color: "white"
                font.pixelSize: 18
                font.bold: true
            }

            Label {
                Layout.fillWidth: true
                text: "This window is part of Main.qml. Closing it only hides it; the TextField text and the window state are kept for the next time it is opened."
                color: "#9aa5ce"
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }

            TextField {
                id: noteField
                Layout.fillWidth: true
                placeholderText: "Type a note for the main window…"
                color: "white"
                placeholderTextColor: "#7c86a8"
                background: Rectangle {
                    color: "#202433"
                    radius: 8
                    border.color: noteField.activeFocus ? "#7aa2f7" : "#2f3547"
                    border.width: 1
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Button {
                    text: "Send to main window"
                    onClicked: {
                        root.inspectorNote = noteField.text.length > 0
                                ? noteField.text
                                : "(empty note)"
                        root.status = "Note sent from inspector window"
                    }
                }

                Item { Layout.fillWidth: true }

                Button {
                    text: "Close"
                    onClicked: inspectorWindow.close()
                }
            }

            Item { Layout.fillHeight: true }
        }
    }

    // ========================================================================
    // DYNAMIC WINDOW TEMPLATE — used by root.openDynamicWindow().
    // ========================================================================
    Component {
        id: dynamicWindowComponent

        Window {
            id: toolWindow

            // Filled in by createObject({ windowNumber: n }).
            property int windowNumber: 0

            width: 380
            height: 230
            visible: true
            title: "Dynamic tool #" + toolWindow.windowNumber
            color: "#202433"
            transientParent: root

            // Remove this window from the main window's bookkeeping list.
            onClosing: root.forgetDynamicWindow(toolWindow, toolWindow.windowNumber)

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 12

                Label {
                    text: "Dynamic window #" + toolWindow.windowNumber
                    color: "white"
                    font.pixelSize: 18
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "Created at runtime with Component.createObject(). Every click on 'Open dynamic window' creates another independent instance."
                    color: "#9aa5ce"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true

                    Button {
                        text: "Close me"
                        onClicked: toolWindow.close()
                    }

                    Item { Layout.fillWidth: true }

                    Label {
                        text: "transientParent: main"
                        color: "#7c86a8"
                        font.pixelSize: 11
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }
    }

    // ========================================================================
    // MODAL WINDOW — ApplicationModal blocks the main window while open.
    // ========================================================================
    Window {
        id: modalWindow

        width: 420
        height: 220
        visible: false
        title: "Confirm action"
        color: "#202433"

        modality: Qt.ApplicationModal
        flags: Qt.Dialog
        transientParent: root

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 14

            Label {
                text: "Modal window"
                color: "white"
                font.pixelSize: 18
                font.bold: true
            }

            Label {
                Layout.fillWidth: true
                text: "While this window is visible, the main window does not receive input. Confirm or cancel to close it."
                color: "#9aa5ce"
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Item { Layout.fillWidth: true }

                Button {
                    text: "Cancel"
                    onClicked: {
                        root.status = "Modal window: cancelled"
                        modalWindow.close()
                    }
                }

                Button {
                    text: "Confirm"
                    highlighted: true
                    onClicked: {
                        root.status = "Modal window: confirmed"
                        modalWindow.close()
                    }
                }
            }

            Item { Layout.fillHeight: true }
        }
    }
}
