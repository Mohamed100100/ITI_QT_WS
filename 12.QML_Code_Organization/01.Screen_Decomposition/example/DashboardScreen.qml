// ============================================================================
// 12.QML_Code_Organization / 01.Screen_Decomposition
// example / DashboardScreen.qml
// ----------------------------------------------------------------------------
// The SCREEN file: it does not draw the individual regions itself — it
// arranges the three big files that make up the full view:
//
//   ┌──────────────────────────────┐
//   │ AppHeader.qml                │  fixed height (title, subtitle, action)
//   ├──────────────────────────────┤
//   │ DashboardBody.qml            │  fills the remaining height (cards)
//   ├──────────────────────────────┤
//   │ BottomBar.qml                │  fixed height (status line)
//   └──────────────────────────────┘
//
// The screen also owns the small piece of state shared by the regions
// (refreshCount), passes it DOWN as a property, and listens to the header's
// signal coming UP. That keeps header/body/footer independent of each other.
// ============================================================================

// QtQuick: Rectangle, anchors.
import QtQuick

// QtQuick.Layouts: ColumnLayout to stack header/body/footer vertically.
import QtQuick.Layouts

// Root rectangle of the screen — this is what Main.qml places in the Window.
Rectangle {
    id: screen

    // Background color fills the screen.
    color: "#12141c"

    // ------------------------------------------------------------------------
    // Screen-level state (single source of truth for this screen)
    // ------------------------------------------------------------------------
    // Incremented whenever the header's Refresh button is clicked.
    // The body receives it as a property; the bottom bar shows it as text.
    property int refreshCount: 0

    // ------------------------------------------------------------------------
    // The full-view composition: header + body + bottom bar
    // ------------------------------------------------------------------------
    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // 1) HEADER — full width, natural height from AppHeader's implicitHeight
        AppHeader {
            Layout.fillWidth: true

            // Properties passed DOWN into the header component.
            title: "Wireless Control"
            subtitle: "Dashboard overview — composed from three separate files"

            // Signal coming UP from the header.
            onRefreshClicked: {
                screen.refreshCount += 1
            }
        }

        // 2) BODY — takes all space left between header and bottom bar
        DashboardBody {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // Property passed DOWN so the body can display the count.
            refreshCount: screen.refreshCount
        }

        // 3) BOTTOM BAR — full width, fixed height from BottomBar
        BottomBar {
            Layout.fillWidth: true
            statusText: "Ready · refreshed " + screen.refreshCount
                        + " time" + (screen.refreshCount === 1 ? "" : "s")
        }
    }
}
