// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / screens/InfoScreen.qml
// ----------------------------------------------------------------------------
// SCREEN 3 of 3 — Info.
//
// Structure:
//   ┌─────────────────────────────────────────────────────┐
//   │ AppHeader      "Track & App Info" + ← Back           │
//   ├─────────────────────────────────────────────────────┤
//   │ GridLayout (2 columns) of InfoCard components:       │
//   │   1. Screen inventory — 3 screens                    │
//   │   2. HomeScreen regions — the Audio Player split     │
//   │   3. Project structure — shell/screens/components    │
//   │   4. Navigation flow — signals handled by Main.qml   │
//   ├─────────────────────────────────────────────────────┤
//   │ StatusBar                                            │
//   └─────────────────────────────────────────────────────┘
//
// A read-only screen: it owns no application state. It reuses AppHeader,
// InfoCard and StatusBar, and emits back() so the shell can pop it.
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Layouts: ColumnLayout, GridLayout, Layout.* properties.
import QtQuick.Layouts

// Parent directory: Theme singleton (local qmldir for preview).
import ".."

// Shared components.
import "../components"

Rectangle {
    id: root

    color: Theme.bg

    // ------------------------------------------------------------------------
    // Public API: navigation intent (handled by Main.qml)
    // ------------------------------------------------------------------------
    signal back()

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        AppHeader {
            Layout.fillWidth: true
            title: "Track & App Info"
            subtitle: "InfoScreen — read-only screen map and project structure"
            showBack: true
            backText: "← Back to Player"
            onBackClicked: root.back()
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: Theme.spacingLarge
            spacing: Theme.spacingMedium

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: Theme.spacingMedium
                rowSpacing: Theme.spacingMedium

                InfoCard {
                    Layout.fillWidth: true
                    title: "1 · Screen inventory — 3 screens"
                    body: "SplashScreen → boot, branding and progress.\nHomeScreen → Audio Player (the screenshot layout).\nInfoScreen → this screen map and project structure.\nDialogs, popups and error banners are overlays — not screens in the count."
                    accent: Theme.accent
                }

                InfoCard {
                    Layout.fillWidth: true
                    title: "2 · HomeScreen regions (Audio Player)"
                    body: "AppHeader · PlayerArtwork · TrackInfo · SeekBar · TransportControls · VolumeControl · StatusBar.\nEach region is one file in components/ and only HomeScreen knows the playback state."
                    accent: Theme.success
                }

                InfoCard {
                    Layout.fillWidth: true
                    title: "3 · Project structure"
                    body: "Main.qml = app shell (Window + StackView).\nscreens/ = one file per navigable screen.\ncomponents/ = reusable pieces shared by screens.\nTheme.qml = design tokens singleton.\nCMakeLists.txt lists every QML path in QML_FILES."
                    accent: Theme.accentAlt
                }

                InfoCard {
                    Layout.fillWidth: true
                    title: "4 · Navigation flow"
                    body: "SplashScreen --finished()--> stack.replace(HomeScreen)\nHomeScreen --openInfo()--> stack.push(InfoScreen)\nInfoScreen --back()--> stack.pop()\nScreens emit signals; only Main.qml calls StackView."
                    accent: Theme.accent
                }
            }

            Item { Layout.fillHeight: true }
        }

        StatusBar {
            Layout.fillWidth: true
            message: "Info screen — no playback state, only shared header/cards/footer"
            hint: "3 screens · StackView"
            dotColor: Theme.accent
        }
    }
}
