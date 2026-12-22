// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / components/StatusBar.qml
// ----------------------------------------------------------------------------
// Shared status strip at the bottom of HomeScreen and InfoScreen.
//
// Public API:
//   property string message  : left status text
//   property string hint     : optional right-side hint; hidden when empty
//   property color  dotColor : status dot color
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: RowLayout, Layout.* properties.
import QtQuick.Layouts

// Parent directory: Theme tokens.
import ".."

Rectangle {
    id: root

    implicitHeight: 46
    color: Theme.surface

    property string message: "Ready"
    property string hint: ""
    property color dotColor: Theme.success

    // Top divider line.
    Rectangle {
        anchors.top: parent.top
        width: parent.width
        height: 1
        color: Theme.border
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.spacingLarge
        anchors.rightMargin: Theme.spacingLarge
        spacing: Theme.spacingSmall

        Rectangle {
            Layout.preferredWidth: 10
            Layout.preferredHeight: 10
            radius: 5
            color: root.dotColor
        }

        Label {
            Layout.fillWidth: true
            text: root.message
            color: Theme.textSecondary
            font.pixelSize: Theme.fontSmall
            elide: Text.ElideRight
        }

        Label {
            visible: root.hint.length > 0
            text: root.hint
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
        }
    }
}
