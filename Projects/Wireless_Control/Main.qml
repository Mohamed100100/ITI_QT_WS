import QtQuick
import QtQuick.Controls

Window {
    id: mainWindow
    width: Screen.width
    height: Screen.height
    visible: true
    title: qsTr("Wireless Control")

    // ═══════════════════════════════════════════
    // STACK VIEW - Navigation Container
    // ═══════════════════════════════════════════
    // This StackView will manage all screen transitions
    // It allows push/pop navigation between screens
    StackView {
        id: stackView
        anchors.fill: parent

        // Set Splash screen as the initial/first screen
        // the Splash is the name of the .qml file without the extension
        initialItem: Splash {}
    }
}
