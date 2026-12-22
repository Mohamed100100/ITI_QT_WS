// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : multi-screen app structure — screen inventory + Audio Player case study.
// Goal  : count and name the screens first, then let ONE tiny app shell host
//         them in a StackView. Screens never navigate themselves: they emit
//         navigation signals and Main.qml decides how to move.
//
// Screen inventory (3 screens):
//   1. SplashScreen  — boot/branding; emits finished()
//   2. HomeScreen    — the Audio Player layout (the screenshot case study);
//                      emits openInfo()
//   3. InfoScreen    — screen map + project structure; emits back()
//
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// Bound component behavior: lets the inline Components below reference the
// outer `stack` id cleanly (Qt 6 best practice; keeps qmllint quiet).
pragma ComponentBehavior: Bound

// QtQuick: Window.
import QtQuick

// QtQuick.Controls: StackView.
import QtQuick.Controls

// Local qmldir: resolves the Theme singleton when previewing with `qml Main.qml`.
// In the CMake module the type is also registered, so this import is harmless.
import "."

// Directory import so `qml Main.qml` finds SplashScreen, HomeScreen, InfoScreen.
// In the CMake module they are registered by base name as well.
import "screens"

// Root OS window = the app shell. It contains NO screen layout of its own.
Window {
    id: root

    width: 1020
    height: 760
    minimumWidth: 760
    minimumHeight: 640
    visible: true
    title: qsTr("Audio Player")
    color: Theme.bg

    // ------------------------------------------------------------------------
    // Navigation shell: one StackView hosts every screen in the inventory.
    // ------------------------------------------------------------------------
    StackView {
        id: stack
        anchors.fill: parent
        initialItem: splashComponent
    }

    // ------------------------------------------------------------------------
    // Screen 1 — Splash. `replace` swaps it for Home, so Back never returns
    // to the splash screen.
    // ------------------------------------------------------------------------
    Component {
        id: splashComponent

        SplashScreen {
            onFinished: stack.replace(homeComponent)
        }
    }

    // ------------------------------------------------------------------------
    // Screen 2 — Home (Audio Player). It asks to open Info; the shell pushes.
    // ------------------------------------------------------------------------
    Component {
        id: homeComponent

        HomeScreen {
            onOpenInfo: stack.push(infoComponent)
        }
    }

    // ------------------------------------------------------------------------
    // Screen 3 — Info. It asks to go back; the shell pops it.
    // ------------------------------------------------------------------------
    Component {
        id: infoComponent

        InfoScreen {
            onBack: stack.pop()
        }
    }
}
