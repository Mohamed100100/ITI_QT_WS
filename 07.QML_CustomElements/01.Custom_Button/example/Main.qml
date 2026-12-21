// ============================================================================
// 07.QML_CustomElements / 01.Custom_Button / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Custom_Button — building and reusing a custom QML element.
// Goal  : create three instances of the custom `MButton` component defined in
//         MButton.qml, configure each one through its public properties, and
//         react to its custom `btnClicked` signal in this file.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// Brings Window, Column, Text, anchors, etc. into scope.
// MButton does NOT need an import because MButton.qml lives in the same QML
// module/folder and its file name becomes a type name available here.
import QtQuick

// Root OS window of the example.
Window {
    // Internal id so the click counter can be referenced from handlers below.
    id: window

    // Window geometry and visibility.
    width: 640
    height: 480
    visible: true
    title: qsTr("07.01 — Custom Button (MButton)")

    // State kept by the *user* of the component. MButton knows nothing about
    // it — the component only emits btnClicked(); this file decides what to do.
    property int clickCount: 0

    // Column stacks the custom buttons vertically and centers them.
    Column {
        anchors.centerIn: parent
        spacing: 14
        width: 300

        // --------------------------------------------------------------------
        // INSTANCE 1 — default colours, custom label
        // `MButton { ... }` creates an instance just like a built-in element.
        // btnText writes through the alias to the internal Text.text.
        // onBtnClicked is the handler for the custom signal btnClicked().
        // --------------------------------------------------------------------
        MButton {
            anchors.horizontalCenter: parent.horizontalCenter
            btnText: "Button 1"
            onBtnClicked: {
                window.clickCount += 1
                console.log(btnText + " clicked — total: " + window.clickCount)
            }
        }

        // --------------------------------------------------------------------
        // INSTANCE 2 — same component, different colours
        // btnColor / btnTextColor are custom properties declared in MButton.qml.
        // Each instance owns its own values; changing one does not affect others.
        // --------------------------------------------------------------------
        MButton {
            anchors.horizontalCenter: parent.horizontalCenter
            btnText: "Button 2"
            btnColor: "#80cbc4"
            btnTextColor: "#102027"
            onBtnClicked: {
                window.clickCount += 1
                console.log(btnText + " clicked — total: " + window.clickCount)
            }
        }

        // --------------------------------------------------------------------
        // INSTANCE 3 — explicit width overrides the implicit content width.
        // MButton's root Item exposes implicitWidth/implicitHeight, so giving
        // `width: 260` here stretches the button while the label stays centred.
        // --------------------------------------------------------------------
        MButton {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 260
            btnText: "A wider MButton"
            btnColor: "#ff8a80"
            btnTextColor: "white"
            onBtnClicked: {
                window.clickCount += 1
                console.log(btnText + " clicked — total: " + window.clickCount)
            }
        }

        // Simple readout proving that the parent receives the signal and can
        // update its own state. `clickCount` is a normal property binding.
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Total clicks: " + window.clickCount
            color: "#555"
        }
    }
}
