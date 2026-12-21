// ============================================================================
// 12.QML_Code_Organization / 01.Screen_Decomposition / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Screen decomposition — the application entry point.
// Goal  : show how the root file stays tiny while the screen itself is split
//         into smaller, single-purpose QML files.
//
// The app window only hosts ONE screen. Everything about the screen's layout
// lives in DashboardScreen.qml, which in turn composes AppHeader,
// DashboardBody and BottomBar.
//
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
import QtQuick

// Root OS window of the example.
Window {
    id: root

    // Initial window size; it is resizable (see chapter 11 for resizing rules).
    width: 980
    height: 640
    minimumWidth: 680
    minimumHeight: 480
    visible: true

    title: qsTr("12.01 — Screen Decomposition")
    color: "#12141c"

    // The window hosts one screen. The screen fills the whole content area.
    DashboardScreen {
        anchors.fill: parent
    }
}
