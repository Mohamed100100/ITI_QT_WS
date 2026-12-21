// ============================================================================
// 11.Resizing_and_Responsive_Layouts / 06.Reusable_AutoSizing
// example / Pill.qml
// ----------------------------------------------------------------------------
// Reusable, CONTENT-SIZED component.
//
// A pill should be as big as its text plus padding — never tied to the parent's
// width. We express that with implicitWidth / implicitHeight:
//   • implicitWidth  = label's natural width + horizontal padding
//   • implicitHeight = fixed 30 px
//   • width / height copy the implicit size so the pill also works in
//     positioners like Flow (which use width/height rather than implicit size)
//
// If this component is placed inside a Layout, set Layout.fillWidth: false
// (the default) and the layout will use its implicit size as the preferred size.
// ============================================================================

import QtQuick

import QtQuick.Controls

Rectangle {
    id: pill

    // Public API: the text to show and the accent/border/text color.
    property string text: ""
    property color accent: "#7aa2f7"

    // Natural (content-driven) size.
    implicitWidth: label.implicitWidth + 24
    implicitHeight: 30

    // In a positioner (Flow/Row/Column) the item's width/height are used,
    // so keep them equal to the implicit size. This is a size derived from
    // the content, NOT from the parent.
    width: implicitWidth
    height: implicitHeight

    radius: height / 2
    color: "#202433"
    border.color: pill.accent
    border.width: 1

    Label {
        id: label
        anchors.centerIn: parent
        text: pill.text
        color: pill.accent
        font.pixelSize: 12
        font.bold: true
    }
}
