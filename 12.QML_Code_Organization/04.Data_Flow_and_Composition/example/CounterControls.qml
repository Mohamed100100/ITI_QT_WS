// ============================================================================
// 12.QML_Code_Organization / 04.Data_Flow_and_Composition
// example / CounterControls.qml
// ----------------------------------------------------------------------------
// A STATELESS control component: it has no `count` property and stores nothing.
// It only knows which actions are currently allowed and reports user intent
// through signals. The parent screen decides what to do with them.
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Controls: Button, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, Layout.* properties.
import QtQuick.Layouts

Rectangle {
    id: root

    radius: 14
    color: "#1c1f2b"
    border.color: "#2f3547"
    border.width: 1

    // ------------------------------------------------------------------------
    // Public inputs (props down) — only what the buttons need to know
    // ------------------------------------------------------------------------
    property bool canDecrement: true
    property bool canReset: true

    // ------------------------------------------------------------------------
    // Public outputs (signals up) — the component says WHAT happened, not WHY
    // ------------------------------------------------------------------------
    signal increment()
    signal decrement()
    signal reset()

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 10

        Label {
            Layout.fillWidth: true
            text: "CounterControls.qml"
            color: "#7c86a8"
            font.pixelSize: 12
        }

        Button {
            Layout.fillWidth: true
            text: "+  Increment"
            onClicked: root.increment()
        }

        Button {
            Layout.fillWidth: true
            text: "−  Decrement"
            enabled: root.canDecrement
            onClicked: root.decrement()
        }

        Button {
            Layout.fillWidth: true
            text: "Reset"
            enabled: root.canReset
            onClicked: root.reset()
        }

        // Spacer so the explanation sits at the bottom of the panel.
        Item { Layout.fillHeight: true }

        Label {
            Layout.fillWidth: true
            text: "Stateless: emits signals up. The screen mutates `count`."
            color: "#9aa5ce"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }
}
