// ============================================================================
// 12.QML_Code_Organization / 06.Refactoring_and_Shared_Components
// example / components/ProductCard.qml
// ----------------------------------------------------------------------------
// Extracted product card shared by every section of the screen.
//
// BEFORE: each section repeated the same Rectangle + border + ColumnLayout +
//         price row + badge + click handling — four near-identical blocks.
// AFTER : one ProductCard used in every section with different properties,
//         emitting a single `chosen()` signal back to the screen.
//
// Public API:
//   properties : name, price, note, badge, accent, selected
//   signal     : chosen()
// ============================================================================

// QtQuick: Rectangle, MouseArea.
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
    property string name: "Product"
    property string price: "$0.00"
    property string note: ""
    property string badge: ""
    property color accent: "#7aa2f7"
    property bool selected: false

    // Emitted when the user clicks this card. The parent decides who is selected.
    signal chosen()

    // ------------------------------------------------------------------------
    // Styling: highlight the card when selected
    // ------------------------------------------------------------------------
    radius: 14
    color: "#1c1f2b"
    border.color: root.selected ? root.accent : "#2f3547"
    border.width: root.selected ? 2 : 1
    implicitHeight: content.implicitHeight + 32

    // Click + hover handling in one MouseArea.
    MouseArea {
        id: hoverArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.chosen()
    }

    ColumnLayout {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 16
        spacing: 6

        // Top row: badge (if any) + always-visible accent dot
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                visible: root.badge.length > 0
                Layout.preferredWidth: badgeLabel.implicitWidth + 14
                Layout.preferredHeight: 20
                radius: 10
                color: root.accent

                Label {
                    id: badgeLabel
                    anchors.centerIn: parent
                    text: root.badge
                    color: "#12141c"
                    font.pixelSize: 10
                    font.bold: true
                }
            }

            Item { Layout.fillWidth: true }

            // Tiny dot showing this card reacts to hover/selection.
            Rectangle {
                Layout.preferredWidth: 8
                Layout.preferredHeight: 8
                radius: 4
                color: root.selected || hoverArea.containsMouse
                       ? root.accent : "#3a4258"
            }
        }

        // Product name
        Label {
            Layout.fillWidth: true
            text: root.name
            color: "white"
            font.pixelSize: 15
            font.bold: true
            elide: Text.ElideRight
        }

        // Price
        Label {
            Layout.fillWidth: true
            text: root.price
            color: root.accent
            font.pixelSize: 20
            font.bold: true
        }

        // Short description
        Label {
            Layout.fillWidth: true
            visible: root.note.length > 0
            text: root.note
            color: "#7c86a8"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }
}
