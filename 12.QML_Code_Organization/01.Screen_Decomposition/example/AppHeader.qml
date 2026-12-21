// ============================================================================
// 12.QML_Code_Organization / 01.Screen_Decomposition / example / AppHeader.qml
// ----------------------------------------------------------------------------
// The HEADER component: one file, one job — the top bar of the screen.
//
// It exposes a small public API so the screen can configure it and react to it:
//   properties : title, subtitle   (text shown in the bar)
//   signal     : refreshClicked()  (emitted when the Refresh button is clicked)
//
// Everything else (colors, margins, structure) is private implementation.
// ============================================================================

// QtQuick: Rectangle, anchors.
import QtQuick

// QtQuick.Controls: Label, Button.
import QtQuick.Controls

// QtQuick.Layouts: RowLayout, ColumnLayout, Layout.* properties.
import QtQuick.Layouts

// Root item of the component (a plain header bar).
Rectangle {
    id: root

    // Natural height of the header. The parent layout uses it as preferred size.
    implicitHeight: 84
    color: "#171a24"

    // ------------------------------------------------------------------------
    // Public API — set from the screen (or default values)
    // ------------------------------------------------------------------------
    property string title: "Screen title"
    property string subtitle: "Screen subtitle"

    // Emitted when the user clicks the Refresh button.
    signal refreshClicked()

    // ------------------------------------------------------------------------
    // Implementation — bottom divider line
    // ------------------------------------------------------------------------
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: "#2f3547"
    }

    // ------------------------------------------------------------------------
    // Implementation — accent bar, title/subtitle column, action button
    // ------------------------------------------------------------------------
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 24
        anchors.rightMargin: 24
        spacing: 14

        // Small accent bar on the left.
        Rectangle {
            Layout.preferredWidth: 10
            Layout.preferredHeight: 44
            radius: 5
            color: "#7aa2f7"
        }

        // Title + subtitle column takes the remaining width.
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3

            Label {
                Layout.fillWidth: true
                text: root.title
                color: "white"
                font.pixelSize: 22
                font.bold: true
                elide: Text.ElideRight
            }

            Label {
                Layout.fillWidth: true
                text: root.subtitle
                color: "#9aa5ce"
                font.pixelSize: 13
                elide: Text.ElideRight
            }
        }

        // Action button: does not know what refreshing means — it only reports
        // the click through the refreshClicked() signal.
        Button {
            text: "Refresh"
            onClicked: root.refreshClicked()
        }
    }
}
