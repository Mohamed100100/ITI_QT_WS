// ============================================================================
// 05.QML_Basic_Elements / 08.PropertyChangeHandlers / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Property change handlers (on<PropertyName>Changed).
// Goal  : react to changes of the custom properties `clicks` and `message`
//         with onClicksChanged / onMessageChanged, while bindings update the UI.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// QtQuick provides Window, Column, Text.
import QtQuick

// QtQuick.Controls provides Button.
import QtQuick.Controls

// Root OS window of the example.
Window {
    width: 520
    height: 300
    visible: true
    title: qsTr("05.08 — Property Change Handlers")

    // ------------------------------------------------------------------------
    // CUSTOM PROPERTIES
    // Each property automatically gets a NOTIFY signal and a change handler.
    // ------------------------------------------------------------------------
    property int clicks: 0
    property string message: "Hello, World!"

    // ------------------------------------------------------------------------
    // PROPERTY CHANGE HANDLERS
    // Naming rule: "on" + property name with a capital first letter + "Changed".
    // They run AFTER the value has changed, so reading the property gives the
    // new value. They are only invoked when the value actually changes.
    // ------------------------------------------------------------------------
    onClicksChanged: console.log("clicks changed to", clicks)
    onMessageChanged: console.log("message changed to", message)

    // Column stacks the message, click counter, and button.
    Column {
        anchors.centerIn: parent
        width: 360
        spacing: 14

        // Binding: updates automatically whenever `message` changes.
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: message
            font.pixelSize: 20
        }

        // Binding: updates automatically whenever `clicks` changes.
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "Clicks: " + clicks
            color: "#555"
        }

        // Button: onClicked performs assignments; those assignments emit the
        // change signals that trigger handlers and refresh bindings.
        Button {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Change Message"
            onClicked: {
                // Changing clicks triggers onClicksChanged + the counter binding.
                clicks += 1

                // Changing message triggers onMessageChanged + the text binding.
                message = "Updated at " + new Date().toLocaleTimeString()
            }
        }
    }
}
