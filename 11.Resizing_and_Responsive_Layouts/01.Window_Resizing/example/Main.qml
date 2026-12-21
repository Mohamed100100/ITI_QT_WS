// ============================================================================
// 11.Resizing_and_Responsive_Layouts / 01.Window_Resizing / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Resizing — the window itself and its content area.
// Goal  : show how a resizable Window and its content behave:
//           • width / height set the initial size
//           • minimumWidth / minimumHeight / maximumWidth / maximumHeight
//             constrain how far the user can drag the window edges
//           • the content root uses anchors.fill: parent, so it follows the
//             window automatically — no manual resize handling is needed
//           • changing the window size from code (buttons) or by dragging
//             updates bindings instantly (live width/height read-outs)
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
import QtQuick

// QtQuick.Controls: Button, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    // Initial window size. The user (and the buttons below) can change it.
    width: 960
    height: 720
    visible: true

    // Size limits enforced by the platform window manager / user drag.
    minimumWidth: 520
    minimumHeight: 440
    maximumWidth: 1600
    maximumHeight: 1100

    title: qsTr("11.01 — Window Resizing")
    color: "#12141c"

    // Human-readable visibility state for the read-out.
    readonly property string visibilityName: {
        if (root.visibility === Window.Maximized) return "Maximized"
        if (root.visibility === Window.FullScreen) return "FullScreen"
        if (root.visibility === Window.Minimized) return "Minimized"
        return "Windowed"
    }

    // Background fills the window's content area; it resizes with the window.
    Rectangle {
        anchors.fill: parent
        color: "#12141c"
    }

    // Main layout fills the content area and adds consistent outer margins.
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 14

        // --------------------------------------------------------------------
        // HEADER — live read-out of the window size
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Label {
                Layout.fillWidth: true
                text: "Window resizing — drag an edge or use the buttons"
                color: "white"
                font.pixelSize: 24
                font.bold: true
                elide: Text.ElideRight
            }

            Label {
                text: "Window: " + root.width + " × " + root.height
                color: "#7aa2f7"
                font.pixelSize: 14
                font.bold: true
            }
        }

        Label {
            Layout.fillWidth: true
            text: "The window starts at 960 × 720 and can be resized between 520 × 440 and 1600 × 1100. Everything inside is anchored or laid out relative to the window, so it reflows as you drag — no resize event handler is required."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // STAGE — a card whose child fills it; both follow the window
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            // This inner "frame" fills the card with a margin. Because the card
            // fills the stage and the stage fills the window, this rectangle's
            // size is always (window content size - margins).
            Rectangle {
                id: elastic

                anchors.fill: parent
                anchors.margins: 16
                radius: 12
                color: "#181b26"
                border.color: "#2f3547"
                border.width: 1

                // A gradient header strip: anchored left/right/top, fixed height.
                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 12
                    height: 42
                    radius: 8
                    color: "#202433"

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        text: "My width follows the window (left + right anchors); height stays 42 px"
                        color: "#7aa2f7"
                        font.pixelSize: 13
                    }
                }

                // Centered message: only anchors.centerIn, so it stays centered
                // at every window size. Text wraps when the space gets narrow.
                Label {
                    anchors.centerIn: parent
                    width: Math.min(parent.width - 64, 460)
                    horizontalAlignment: Text.AlignHCenter
                    text: "This card is anchored to all four sides of the stage.\nResize the window and watch it stretch and shrink."
                    color: "#c0caf5"
                    font.pixelSize: 16
                    wrapMode: Text.WordWrap
                }

                // Fixed-size corner badge: anchored to the bottom-right corner,
                // its width/height never change with the window.
                Rectangle {
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: 12
                    width: 190
                    height: 34
                    radius: 8
                    color: "#202433"
                    border.color: "#2f3547"

                    Label {
                        anchors.centerIn: parent
                        text: "card: " + Math.round(elastic.width)
                              + " × " + Math.round(elastic.height)
                        color: "#5fd39a"
                        font.pixelSize: 12
                        font.bold: true
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // CONTROLS — resize the window from code and observe the constraints
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Button {
                text: "Compact 560 × 480"
                onClicked: {
                    root.width = 560
                    root.height = 480
                }
            }

            Button {
                text: "Wide 1150 × 760"
                onClicked: {
                    root.width = 1150
                    root.height = 760
                }
            }

            // Toggle between windowed and maximized states.
            Button {
                text: root.visibility === Window.Maximized
                      ? "Restore window"
                      : "Maximize"
                onClicked: {
                    root.visibility = root.visibility === Window.Maximized
                            ? Window.Windowed
                            : Window.Maximized
                }
            }

            Item { Layout.fillWidth: true }

            Label {
                text: root.visibilityName
                color: "#7c86a8"
                font.pixelSize: 12
            }
        }

        // --------------------------------------------------------------------
        // FOOTER — constraints and why the content follows automatically
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Limits: min " + root.minimumWidth + " × " + root.minimumHeight
                  + "  ·  max " + root.maximumWidth + " × " + root.maximumHeight
                  + "  ·  content root anchors.fill: parent"
            color: "#7c86a8"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }
}
