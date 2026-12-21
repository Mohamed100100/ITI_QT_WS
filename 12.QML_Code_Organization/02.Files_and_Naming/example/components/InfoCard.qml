// ============================================================================
// 12.QML_Code_Organization / 02.Files_and_Naming
// example / components/InfoCard.qml
// ----------------------------------------------------------------------------
// Shared information card used by both screens.
// Public API: title, body, accent (all with defaults).
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, Layout.* properties.
import QtQuick.Layouts

Rectangle {
    id: root

    // Public API
    property string title: "Card title"
    property string body: "Card body"
    property color accent: "#7aa2f7"

    radius: 14
    color: "#1c1f2b"
    border.color: "#2f3547"
    border.width: 1

    // Natural height comes from the content plus margins.
    implicitHeight: contentColumn.implicitHeight + 36

    // ------------------------------------------------------------------------
    // Content
    // ------------------------------------------------------------------------
    ColumnLayout {
        id: contentColumn
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.margins: 18
        spacing: 6

        // Title row: accent dot + title
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                Layout.preferredWidth: 10
                Layout.preferredHeight: 10
                radius: 5
                color: root.accent
            }

            Label {
                Layout.fillWidth: true
                text: root.title
                color: "white"
                font.pixelSize: 15
                font.bold: true
                elide: Text.ElideRight
            }
        }

        // Body text
        Label {
            Layout.fillWidth: true
            text: root.body
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }
    }
}
