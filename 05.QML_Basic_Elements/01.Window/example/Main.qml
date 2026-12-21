// ============================================================================
// 05.QML_Basic_Elements / 01.Window / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Window — the top-level OS window in Qt Quick.
// Goal  : create a visible 640x480 window with a title and a centered label,
//         and show the lifecycle handlers (Component.onCompleted / onClosing).
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// import QtQuick brings Window, Rectangle, Text, MouseArea, ... into scope.
// In Qt 6, Window lives in QtQuick (in Qt 5 it was in QtQuick.Window).
import QtQuick

// Window is the root object: it creates a real window on the operating system.
// It is NOT an Item, so it has no anchors / border / radius of its own.
Window {
    // Identifier used to reference this window from QML / JavaScript.
    id: root

    // Initial client-area size of the window in pixels.
    width: 640
    height: 480

    // A Window starts hidden; set visible to true to show it.
    visible: true

    // Text displayed in the title bar / task switcher.
    // qsTr() marks the string for translation.
    title: qsTr("05.01 — Window")

    // A Rectangle child fills the window and provides a background color
    // (plus rounded corners / borders if needed, which Window itself lacks).
    Rectangle {
        // anchors.fill: parent stretches this item to cover the window's
        // content area. For a direct child of Window, parent is contentItem.
        anchors.fill: parent
        color: "#1e1e2e"

        // Text displays a greeting, centered inside the background rectangle.
        Text {
            anchors.centerIn: parent
            text: qsTr("Hello from a Qt Quick Window")
            color: "white"
            font.pixelSize: 24
        }
    }

    // Component.onCompleted runs once, after the whole object tree is created.
    // Good place for startup logging or one-time initialisation.
    Component.onCompleted: console.log("Window created:", width, "x", height)

    // onClosing fires when the user / system asks to close the window.
    // The parameter is a QQuickCloseEvent; setting close.accepted = false
    // would cancel the close. Here we log the event and accept it.
    onClosing: (close) => {
        console.log("Window is closing")
        close.accepted = true
    }
}
