// ============================================================================
// 12.QML_Code_Organization / 02.Files_and_Naming
// example / screens/HomeScreen.qml
// ----------------------------------------------------------------------------
// A SCREEN file lives in screens/ and is named after the screen.
//
// It composes shared components from ../components/ (imported below) and
// exposes a signal for navigation intent. It does NOT know about StackView.
// ============================================================================

// QtQuick: Rectangle, Item, anchors.
import QtQuick

// QtQuick.Layouts: ColumnLayout, Layout.* properties.
import QtQuick.Layouts

// Relative directory import: find AppHeader, InfoCard, PrimaryButton.
// In the CMake module the types are also registered globally; the directory
// import keeps `qml Main.qml` previews working from the source tree.
import "../components"

// Root rectangle of the Home screen.
Rectangle {
    id: root

    color: "#12141c"

    // ------------------------------------------------------------------------
    // Public API: navigation intent (handled by Main.qml)
    // ------------------------------------------------------------------------
    signal openSettings()

    // ------------------------------------------------------------------------
    // Layout: header + body + action
    // ------------------------------------------------------------------------
    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Shared header component (components/AppHeader.qml).
        AppHeader {
            Layout.fillWidth: true
            title: "Home"
            subtitle: "screens/HomeScreen.qml — built from components/"
        }

        // Body
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 24
            spacing: 16

            InfoCard {
                Layout.fillWidth: true
                title: "One folder per screen"
                body: "screens/ holds the screens. Each screen file is named <Name>Screen.qml so its role is obvious in the project tree and in CMakeLists.txt."
                accent: "#7aa2f7"
            }

            InfoCard {
                Layout.fillWidth: true
                title: "components/ for pieces shared by screens"
                body: "AppHeader, InfoCard and PrimaryButton live in components/ because more than one screen uses them. A piece used by only one screen can start next to that screen and move to components/ when it is reused."
                accent: "#5fd39a"
            }

            InfoCard {
                Layout.fillWidth: true
                title: "File name = QML type name"
                body: "Every QML file in the module is registered by its base name. Names must be unique across folders (there cannot be two AppHeader.qml files), and they should be PascalCase."
                accent: "#e79ac4"
            }

            // Spacer pushes the action button to the bottom-right.
            Item { Layout.fillHeight: true }

            PrimaryButton {
                Layout.alignment: Qt.AlignRight
                text: "Open Settings →"
                onClicked: root.openSettings()
            }
        }
    }
}
