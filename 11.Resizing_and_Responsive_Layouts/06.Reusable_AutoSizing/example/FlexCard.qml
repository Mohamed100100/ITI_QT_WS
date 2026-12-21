// ============================================================================
// 11.Resizing_and_Responsive_Layouts / 06.Reusable_AutoSizing
// example / FlexCard.qml
// ----------------------------------------------------------------------------
// Reusable, FLEXIBLE component.
//
// The card gives its consumer a sensible natural size via implicitWidth /
// implicitHeight (240 × 150). The consumer decides whether it stretches:
//   FlexCard { Layout.fillWidth: true; Layout.fillHeight: true }
// stretches with its grid cell; without those attached properties the layout
// uses the implicit size as the preferred size.
//
// Inside, a ColumnLayout anchors to the card's edges, so the title, body and
// footer follow whatever size the parent layout assigns to the card. Long text
// elides (title/footer) or wraps (body) instead of overflowing.
// ============================================================================

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

Rectangle {
    id: card

    // Public API: title, body text, footer line and accent color.
    property string title: "Card title"
    property string body: "Card body text"
    property string footer: ""
    property color accent: "#7aa2f7"

    // Natural (preferred) size when the parent layout has room to spare.
    implicitWidth: 240
    implicitHeight: 150

    radius: 12
    color: "#1c1f2b"
    border.color: "#2f3547"
    border.width: 1

    // The inner layout fills the card, so it follows the size assigned by
    // the parent layout (or by width/height if used outside a layout).
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 6

        // Title row: flexible text (elides) + fixed small accent dot.
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Label {
                Layout.fillWidth: true
                text: card.title
                color: "white"
                font.pixelSize: 15
                font.bold: true
                elide: Text.ElideRight
            }

            // Fixed 10 × 10 dot: fillWidth/fillHeight false + max size.
            Rectangle {
                Layout.fillWidth: false
                Layout.fillHeight: false
                Layout.preferredWidth: 10
                Layout.maximumWidth: 10
                Layout.preferredHeight: 10
                Layout.maximumHeight: 10
                Layout.alignment: Qt.AlignVCenter
                radius: 5
                color: card.accent
            }
        }

        // Body paragraph: takes the card width, wraps when narrow.
        Label {
            Layout.fillWidth: true
            text: card.body
            color: "#9aa5ce"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }

        // Push the footer to the bottom of the card.
        Item { Layout.fillHeight: true }

        // Footer line: flexible width with elide.
        Label {
            Layout.fillWidth: true
            text: card.footer
            color: card.accent
            font.pixelSize: 11
            elide: Text.ElideRight
        }
    }
}
