// ============================================================================
// 12.QML_Code_Organization / 04.Data_Flow_and_Composition
// example / CounterDisplay.qml
// ----------------------------------------------------------------------------
// A PRESENTATIONAL component: it receives data through its public property and
// draws it. It has no buttons and never changes `count` itself.
//
// A presentational component is easy to reason about because it only depends
// on the values passed into it.
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Controls: Label.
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
    // Public input (data comes DOWN from CounterScreen)
    // ------------------------------------------------------------------------
    property int count: 0

    // Derived value computed locally from the input; still read-only.
    readonly property string parity: count % 2 === 0 ? "even" : "odd"

    ColumnLayout {
        anchors.centerIn: parent
        width: parent.width - 40
        spacing: 8

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: "CounterDisplay.qml"
            color: "#7c86a8"
            font.pixelSize: 12
        }

        // The number: given a small bounce whenever `count` changes.
        Label {
            id: numberLabel
            Layout.alignment: Qt.AlignHCenter
            text: String(root.count)
            color: "white"
            font.pixelSize: 76
            font.bold: true
        }

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: root.count + " is " + root.parity
            color: "#7aa2f7"
            font.pixelSize: 14
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: "No state, no signals — only the `count` property passed down by the screen."
            color: "#9aa5ce"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }

    // Property-change handler on `count`: replay the small bounce animation.
    // This reacts to the incoming data without changing any state.
    onCountChanged: bounce.restart()

    SequentialAnimation {
        id: bounce
        NumberAnimation { target: numberLabel; property: "scale"; to: 1.15; duration: 90 }
        NumberAnimation { target: numberLabel; property: "scale"; to: 1.0; duration: 120 }
    }
}
