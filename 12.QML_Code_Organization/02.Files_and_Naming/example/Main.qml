// ============================================================================
// 12.QML_Code_Organization / 02.Files_and_Naming / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : files, folders and naming.
// Goal  : show a small, conventional source layout:
//
//   example/
//   ├── Main.qml                     ← window + StackView (app shell)
//   ├── screens/
//   │   ├── HomeScreen.qml           ← one folder per screen, file = screen name
//   │   └── SettingsScreen.qml
//   └── components/
//       ├── AppHeader.qml            ← shared pieces used by more than one screen
//       ├── InfoCard.qml
//       └── PrimaryButton.qml
//
// Main.qml is the only file that knows about navigation (the StackView).
// Screens ask for navigation through signals; they never push/pop directly.
// ============================================================================

// Bound component behavior: lets the inline Component below reference the
// Main.qml ids (stack) cleanly (Qt 6 best practice, keeps qmllint quiet).
pragma ComponentBehavior: Bound

// QtQuick: Window.
import QtQuick

// QtQuick.Controls: StackView.
import QtQuick.Controls

// Directory import of screens/: makes HomeScreen and SettingsScreen visible
// when previewing with `qml Main.qml`. In the CMake build the files are also
// registered in the QML module, so the types resolve there too.
import "screens"

// Root OS window.
Window {
    id: root

    width: 920
    height: 620
    minimumWidth: 620
    minimumHeight: 480
    visible: true
    title: qsTr("12.02 — Files, Folders and Naming")
    color: "#12141c"

    // ------------------------------------------------------------------------
    // Navigation shell
    // ------------------------------------------------------------------------
    StackView {
        id: stack
        anchors.fill: parent

        // Initial screen: Home. It reports navigation intent via a signal.
        initialItem: HomeScreen {
            onOpenSettings: stack.push(settingsComponent)
        }
    }

    // The Settings screen is a Component so it is created only when pushed.
    Component {
        id: settingsComponent

        SettingsScreen {
            onBack: stack.pop()
        }
    }
}
