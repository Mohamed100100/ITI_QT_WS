// ============================================================================
// 05.QML_Basic_Elements / 05.PropertyBindings / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Property bindings — reactive relationships between properties.
// Goal  : show that `width: baseSize * scaleFactor` re-evaluates automatically
//         whenever the slider changes `scaleFactor`, with no manual UI update.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// QtQuick provides Window, Column, Rectangle, Text.
import QtQuick

// QtQuick.Controls provides Slider (the interactive input in this example).
import QtQuick.Controls

// Root OS window of the example.
Window {
    width: 640
    height: 480
    visible: true
    title: qsTr("05.05 — Property Bindings")

    // ------------------------------------------------------------------------
    // SOURCE PROPERTY
    // scaleFactor is the only value the slider writes to. Everything visual is
    // derived from it through bindings below.
    // ------------------------------------------------------------------------
    property real scaleFactor: 1.0

    // readonly property: bound once and cannot be reassigned from JavaScript.
    // It is one of the two dependencies of the bar width binding.
    readonly property int baseSize: 100

    // Column stacks the label, the bar, the slider, and the readout vertically.
    // width: 320 gives the column a fixed width so children can centre in it.
    Column {
        anchors.centerIn: parent
        width: 320
        spacing: 22

        // Instructional label, centered horizontally inside the column width.
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: qsTr("Move the slider — the bar follows automatically")
        }

        // --------------------------------------------------------------------
        // THE BINDING
        // width: baseSize * scaleFactor is NOT a one-time assignment: QML
        // records both dependencies and re-evaluates the expression whenever
        // either baseSize or scaleFactor changes.
        // --------------------------------------------------------------------
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: baseSize * scaleFactor
            height: 64
            radius: 10
            color: "#4f8cff"

            // A second binding: the text re-evaluates when scaleFactor changes.
            // toFixed(2) prints exactly two decimal places.
            Text {
                anchors.centerIn: parent
                color: "white"
                text: "width = 100 × " + scaleFactor.toFixed(2)
            }
        }

        // --------------------------------------------------------------------
        // INPUT
        // Slider writes its value into scaleFactor in onValueChanged.
        // The bar's width binding then does the rest automatically.
        // --------------------------------------------------------------------
        Slider {
            id: slider
            anchors.horizontalCenter: parent.horizontalCenter
            width: 320
            from: 0.5
            to: 2.0
            stepSize: 0.05
            value: 1.0
            onValueChanged: scaleFactor = value
        }

        // Readout: a third binding that depends on scaleFactor.
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "scaleFactor = " + scaleFactor.toFixed(2)
        }
    }
}
