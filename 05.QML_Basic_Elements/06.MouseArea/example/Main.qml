// ============================================================================
// 05.QML_Basic_Elements / 06.MouseArea / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : MouseArea — an invisible item that handles mouse input.
// Goal  : make a rounded rectangle react to left click, right click, double
//         click, hover enter/exit, and change the cursor shape while pressed.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// Brings Window, Rectangle, Text, MouseArea into scope.
import QtQuick

// Root OS window of the example.
Window {
    width: 640
    height: 480
    visible: true
    title: qsTr("05.06 — MouseArea")

    // State properties updated by the MouseArea handlers.
    // Keeping state here (instead of overwriting visual properties) keeps the
    // color binding below intact (see 05 — Property Bindings).
    property bool active: false
    property string lastEvent: "No mouse event yet"

    // The clickable visual rectangle.
    Rectangle {
        anchors.centerIn: parent
        width: 380
        height: 260
        radius: 16

        // Binding: the fill color derives from `active`.
        // Toggling `active` in the handler updates this color automatically.
        color: active ? "#f7768e" : "#3b4261"
        border.color: "white"
        border.width: 2

        // Label inside the rectangle: instruction + last mouse event.
        Text {
            anchors.centerIn: parent
            width: parent.width - 48
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            color: "white"
            font.pixelSize: 18
            text: "Click, double-click, or right-click me\n\n" + lastEvent
        }

        // --------------------------------------------------------------------
        // MouseArea fills the rectangle and receives all mouse events.
        // It is declared last so it sits on top of the visual siblings.
        // --------------------------------------------------------------------
        MouseArea {
            id: mouseArea

            // Cover the whole parent rectangle (MouseArea is invisible).
            anchors.fill: parent

            // Receive hover events so onEntered / onExited work.
            hoverEnabled: true

            // Accept both left and right buttons (default is left only).
            acceptedButtons: Qt.LeftButton | Qt.RightButton

            // Cursor shape over the area: closed hand while pressed, pointer else.
            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.PointingHandCursor

            // Left click toggles `active`; right click resets it.
            // `mouse` is the MouseEvent; x / y are relative to the MouseArea.
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton) {
                    active = false
                    lastEvent = "Right-click at " + mouse.x + ", " + mouse.y
                } else {
                    active = !active
                    lastEvent = "Left-click at " + mouse.x + ", " + mouse.y
                }
            }

            // Double click reports its position.
            onDoubleClicked: (mouse) => {
                lastEvent = "Double-click at " + mouse.x + ", " + mouse.y
            }

            // Hover enter / exit signals (enabled by hoverEnabled: true).
            onEntered: console.log("Mouse entered the rectangle")
            onExited: console.log("Mouse exited the rectangle")
        }
    }
}
