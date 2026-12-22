// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / components/InfoCard.qml
// ----------------------------------------------------------------------------
// Reusable info card used by InfoScreen to show the screen inventory, the
// HomeScreen split, the project tree and the navigation flow.
//
// Public API:
//   property string title  : card heading
//   property string body   : wrapped body text
//   property color  accent : dot color
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Parent directory: Theme tokens.
import ".."

Rectangle {
    id: root

    property string title: "Card title"
    property string body: "Card body"
    property color accent: Theme.accent

    radius: Theme.radiusMedium
    color: Theme.surfaceRaised
    border.color: Theme.border
    border.width: 1

    // Content-sized height: content height + top/bottom padding (24 × 2).
    implicitHeight: content.implicitHeight + Theme.spacingLarge * 2

    ColumnLayout {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: Theme.spacingLarge
        anchors.rightMargin: Theme.spacingLarge
        spacing: Theme.spacingSmall

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingSmall

            Rectangle {
                Layout.preferredWidth: 10
                Layout.preferredHeight: 10
                radius: 5
                color: root.accent
            }

            Label {
                Layout.fillWidth: true
                text: root.title
                color: Theme.textPrimary
                font.pixelSize: Theme.fontMedium
                font.bold: true
                elide: Text.ElideRight
            }
        }

        Label {
            Layout.fillWidth: true
            text: root.body
            color: Theme.textSecondary
            font.pixelSize: Theme.fontSmall
            wrapMode: Text.WordWrap
        }
    }
}
