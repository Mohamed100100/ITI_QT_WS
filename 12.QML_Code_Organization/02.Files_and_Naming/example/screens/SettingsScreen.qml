// ============================================================================
// 12.QML_Code_Organization / 02.Files_and_Naming
// example / screens/SettingsScreen.qml
// ----------------------------------------------------------------------------
// A second screen in the same screens/ folder. It reuses the same shared
// components (AppHeader, InfoCard, PrimaryButton) but has its own content and
// its own navigation signal (back).
// ============================================================================

// QtQuick: Rectangle, Item, anchors.
import QtQuick

// QtQuick.Layouts: ColumnLayout, Layout.* properties.
import QtQuick.Layouts

// Shared components from ../components/.
import "../components"

// Root rectangle of the Settings screen.
Rectangle {
    id: root

    color: "#12141c"

    // ------------------------------------------------------------------------
    // Public API: navigation intent (handled by Main.qml)
    // ------------------------------------------------------------------------
    signal back()

    // ------------------------------------------------------------------------
    // Layout
    // ------------------------------------------------------------------------
    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        AppHeader {
            Layout.fillWidth: true
            title: "Settings"
            subtitle: "screens/SettingsScreen.qml — same shared components"
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 24
            spacing: 16

            InfoCard {
                Layout.fillWidth: true
                title: "Why screens/ and components/ are separate"
                body: "A screen is a page the user navigates to; a component is a reusable piece. Keeping them in separate folders makes ownership clear and prevents a screen from turning into a folder of unrelated widgets."
                accent: "#7aa2f7"
            }

            InfoCard {
                Layout.fillWidth: true
                title: "List every file in QML_FILES"
                body: "CMake can only embed files that are listed in qt_add_qml_module(... QML_FILES ...). Forgetting a nested file (like components/InfoCard.qml) makes it available in `qml Main.qml` previews but missing from the compiled app."
                accent: "#e79ac4"
            }

            Item { Layout.fillHeight: true }

            // Back button on the left this time (same shared component).
            PrimaryButton {
                Layout.alignment: Qt.AlignLeft
                text: "← Back to Home"
                onClicked: root.back()
            }
        }
    }
}
