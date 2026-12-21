// ============================================================================
// 12.QML_Code_Organization / 06.Refactoring_and_Shared_Components
// example / components/SectionTitle.qml
// ----------------------------------------------------------------------------
// Extracted section heading.
//
// BEFORE (copy-pasted in every screen):
//     ColumnLayout {
//         Label { text: "Section"; color: "white"; font.pixelSize: 18; font.bold: true }
//         Label { text: "Subtitle"; color: "#9aa5ce"; font.pixelSize: 12 }
//         Rectangle { Layout.preferredWidth: 40; Layout.preferredHeight: 3; color: "..." }
//     }
//
// AFTER: one shared component with a small API (`text`, `subtitle`, `accent`).
// Changes to the heading style now happen in one place.
// ============================================================================

// QtQuick: Item, Rectangle, anchors.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, Layout.* properties.
import QtQuick.Layouts

Item {
    id: root

    // ------------------------------------------------------------------------
    // Public API
    // ------------------------------------------------------------------------
    property string text: "Section"
    property string subtitle: ""
    property color accent: "#7aa2f7"

    // Let the column decide the height; width is given by the parent layout.
    implicitHeight: column.implicitHeight

    ColumnLayout {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 3

        Label {
            Layout.fillWidth: true
            text: root.text
            color: "white"
            font.pixelSize: 18
            font.bold: true
            elide: Text.ElideRight
        }

        Label {
            Layout.fillWidth: true
            visible: root.subtitle.length > 0
            text: root.subtitle
            color: "#9aa5ce"
            font.pixelSize: 12
            elide: Text.ElideRight
        }

        // Small accent underline.
        Rectangle {
            Layout.preferredWidth: 44
            Layout.preferredHeight: 3
            radius: 2
            color: root.accent
        }
    }
}
