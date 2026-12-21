// ============================================================================
// 12.QML_Code_Organization / 01.Screen_Decomposition / example / BottomBar.qml
// ----------------------------------------------------------------------------
// The BOTTOM BAR component: one file, one job — the status strip at the bottom.
//
// Public API:
//   property string statusText : text shown on the left of the bar
//
// It receives the status text from the screen as a property, so the bar does
// not need to know where the number comes from.
// ============================================================================

// QtQuick: Rectangle, anchors.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root item of the component.
Rectangle {
    id: root

    // Natural height of the bar.
    implicitHeight: 56
    color: "#171a24"

    // ------------------------------------------------------------------------
    // Public API
    // ------------------------------------------------------------------------
    property string statusText: "Ready"

    // ------------------------------------------------------------------------
    // Top divider line
    // ------------------------------------------------------------------------
    Rectangle {
        anchors.top: parent.top
        width: parent.width
        height: 1
        color: "#2f3547"
    }

    // ------------------------------------------------------------------------
    // Content: status dot + status text + hint
    // ------------------------------------------------------------------------
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 24
        anchors.rightMargin: 24
        spacing: 10

        // Green status dot
        Rectangle {
            Layout.preferredWidth: 10
            Layout.preferredHeight: 10
            radius: 5
            color: "#5fd39a"
        }

        // Status text fills the remaining width and elides if very narrow.
        Label {
            Layout.fillWidth: true
            text: root.statusText
            color: "#c0caf5"
            font.pixelSize: 13
            elide: Text.ElideRight
        }

        // Static hint showing the three-file decomposition.
        Label {
            text: "Header · Body · Bottom bar"
            color: "#7c86a8"
            font.pixelSize: 12
        }
    }
}
