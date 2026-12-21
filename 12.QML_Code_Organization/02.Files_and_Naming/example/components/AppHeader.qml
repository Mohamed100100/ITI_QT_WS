// ============================================================================
// 12.QML_Code_Organization / 02.Files_and_Naming
// example / components/AppHeader.qml
// ----------------------------------------------------------------------------
// Shared header used by every screen in the example.
// Public API: title, subtitle.
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: RowLayout, ColumnLayout, Layout.* properties.
import QtQuick.Layouts

Rectangle {
    id: root

    implicitHeight: 76
    color: "#171a24"

    property string title: "Screen title"
    property string subtitle: "Screen subtitle"

    // Bottom divider line.
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: "#2f3547"
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 24
        anchors.rightMargin: 24
        spacing: 14

        // Accent bar
        Rectangle {
            Layout.preferredWidth: 8
            Layout.preferredHeight: 38
            radius: 4
            color: "#7aa2f7"
        }

        // Title + subtitle column
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Label {
                Layout.fillWidth: true
                text: root.title
                color: "white"
                font.pixelSize: 21
                font.bold: true
                elide: Text.ElideRight
            }

            Label {
                Layout.fillWidth: true
                text: root.subtitle
                color: "#9aa5ce"
                font.pixelSize: 12
                elide: Text.ElideRight
            }
        }
    }
}
