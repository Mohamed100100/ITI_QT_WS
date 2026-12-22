// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / components/AppHeader.qml
// ----------------------------------------------------------------------------
// Shared top bar used by HomeScreen and InfoScreen.
//
// Public API:
//   properties : title, subtitle, actionText ("" hides the action button),
//                showBack, backText
//   signals    : actionClicked(), backClicked()
//
// The header only reports clicks; the screen decides what they mean.
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Controls: Button, Label.
import QtQuick.Controls

// QtQuick.Layouts: RowLayout, ColumnLayout, Layout.* properties.
import QtQuick.Layouts

// Parent directory: Theme singleton from the local qmldir during `qml` preview.
import ".."

Rectangle {
    id: root

    implicitHeight: 78
    color: Theme.surface

    // ------------------------------------------------------------------------
    // Public API (all with defaults so AppHeader {} is valid on its own)
    // ------------------------------------------------------------------------
    property string title: "Screen title"
    property string subtitle: "Screen subtitle"
    property string actionText: ""       // e.g. "Info"; empty hides the button
    property bool showBack: false
    property string backText: "← Back"

    signal actionClicked()
    signal backClicked()

    // Bottom divider between the header and the screen body.
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: Theme.border
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.spacingLarge
        anchors.rightMargin: Theme.spacingLarge
        spacing: Theme.spacingMedium

        // Optional Back button (used by InfoScreen).
        Button {
            visible: root.showBack
            text: root.backText
            onClicked: root.backClicked()
        }

        // Accent bar.
        Rectangle {
            Layout.preferredWidth: 8
            Layout.preferredHeight: 40
            radius: 4
            color: Theme.accent
        }

        // Title + subtitle column fills the remaining width.
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Label {
                Layout.fillWidth: true
                text: root.title
                color: Theme.textPrimary
                font.pixelSize: Theme.fontLarge + 2
                font.bold: true
                elide: Text.ElideRight
            }

            Label {
                Layout.fillWidth: true
                text: root.subtitle
                color: Theme.textSecondary
                font.pixelSize: Theme.fontSmall
                elide: Text.ElideRight
            }
        }

        // Optional action button (used by HomeScreen for "Info").
        Button {
            visible: root.actionText.length > 0
            text: root.actionText
            onClicked: root.actionClicked()
        }
    }
}
