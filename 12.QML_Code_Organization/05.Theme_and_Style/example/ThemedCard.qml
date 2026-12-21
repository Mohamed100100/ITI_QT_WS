// ============================================================================
// 12.QML_Code_Organization / 05.Theme_and_Style / example / ThemedCard.qml
// ----------------------------------------------------------------------------
// A reusable card styled ONLY with Theme tokens. There is not a single hex
// color or magic spacing number in this file — change Theme.qml and every
// ThemedCard in the application updates at the same time.
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

Rectangle {
    id: root

    // ------------------------------------------------------------------------
    // Public API
    // ------------------------------------------------------------------------
    property string title: "Card"
    property string body: "Card body text"

    // Default property alias: children declared inside a ThemedCard are placed
    // in the card's content column automatically (extra buttons, labels, ...).
    default property alias content: contentColumn.data

    // ------------------------------------------------------------------------
    // Styling from the Theme singleton
    // ------------------------------------------------------------------------
    radius: Theme.radiusMedium
    color: Theme.surfaceRaised
    border.color: Theme.border
    border.width: 1

    // Height follows the content plus padding.
    implicitHeight: contentColumn.implicitHeight + Theme.spacingLarge * 2

    ColumnLayout {
        id: contentColumn
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.spacingLarge
        spacing: Theme.spacingSmall

        // Title row with a small accent dot.
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingSmall

            Rectangle {
                Layout.preferredWidth: 10
                Layout.preferredHeight: 10
                radius: 5
                color: Theme.accent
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

        // Body text.
        Label {
            Layout.fillWidth: true
            text: root.body
            color: Theme.textSecondary
            font.pixelSize: Theme.fontSmall
            wrapMode: Text.WordWrap
        }
    }
}
