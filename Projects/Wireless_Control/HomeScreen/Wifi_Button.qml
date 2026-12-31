import QtQuick                     // Core QML types like Rectangle, Image, Text, MouseArea
import QtQuick.Layouts             // Layout managers like ColumnLayout
import QtQuick.Controls            // UI controls like Switch
import QtQuick.Controls.Material   // Material styling support for controls


// Root component representing the whole WiFi card/button
Rectangle {
    id: root

    // =========================================================
    // BACKGROUND VISUAL STATE
    // =========================================================

    // Main background color of the card
    color: normalColor

    // Rounded corners for a modern card appearance
    radius: 20

    // Scale property used for click/press animation
    scale: normalScale


    // =========================================================
    // EXPOSED PROPERTIES
    // These properties can be set from outside this component
    // =========================================================

    // Indicates if WiFi is actually connected
    property bool wifiConnected: false

    // Indicates switch state (enabled / disabled)
    property bool wifiStatus: false

    // WiFi network name shown in the UI
    property string wifiName: "My Wi-Fi Network"

    // WiFi signal strength from 0.0 to 1.0
    property real wifiSignal: 0.7

    // Signal emitted when the card is clicked
    signal pressed()

    // Signal emitted when the switch is toggled (carries the requested state)
    signal switchChecked(bool checked)


    // =========================================================
    // ANIMATION CONSTANTS
    // =========================================================

    // Normal card scale
    property real normalScale: 1.0

    // Smaller scale while pressed
    property real pressedScale: 0.95


    // =========================================================
    // COLOR CONFIGURATION
    // =========================================================

    // Default background color
    property color normalColor: "#1e293b"

    // Background color when mouse hovers over the card
    property color hoverColor: "#334155"


    // =========================================================
    // WIFI STATUS INDICATOR
    // Small dot in the top-right corner showing connection state
    // =========================================================

    Rectangle {
        // Position the indicator at the top-right of the card
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 10
        anchors.rightMargin: 10

        // Size relative to parent size
        width: parent.width / 18
        height: parent.height / 18

        // Large radius makes it a circle
        radius: 100

        // Green if connected, red if disconnected
        color: wifiConnected ? "green" : "red"
    }


    // =========================================================
    // MAIN CONTENT LAYOUT
    // Contains icon, text, and signal bar
    // =========================================================

    ColumnLayout {
        // Fill the parent area
        anchors.fill: parent

        // Add some spacing from top and bottom
        anchors.topMargin: 10
        anchors.bottomMargin: 60

        // Space between child items
        spacing: 10


        // =====================================================
        // WIFI ICON
        // =====================================================

        Image {
            id: wifiLogoId

            // Image source from Qt resource system
            source: "qrc:/images/wifi-solid.png"

            // Preserve image aspect ratio
            fillMode: Image.PreserveAspectFit

            // Center horizontally inside the layout
            Layout.alignment: Qt.AlignHCenter

            // Set preferred size relative to root size
            Layout.preferredWidth: root.width / 2
            Layout.preferredHeight: root.height / 2
        }


        // =====================================================
        // WIFI NAME TEXT
        // =====================================================

        Text {
            id: wifiNameText

            // Show WiFi name if connected, otherwise show fallback text
            text: wifiConnected ? wifiName : "Not Connected"

            // Text styling
            font.pixelSize: 20

            // White when connected, red when disconnected
            color: wifiConnected ? "white" : "#e74c3c"

            // Center horizontally in layout
            Layout.alignment: Qt.AlignHCenter
        }


        // =====================================================
        // WIFI SIGNAL TEXT
        // =====================================================

        Text {
            id: wifiSignalId

            // Show signal percentage only if connected
            text: wifiConnected ? "Signal Strength: " + Math.round(wifiSignal * 100) + "%" : ""

            // Text styling
            font.pixelSize: 15
            color: "#cbd5e1"

            // Center horizontally in layout
            Layout.alignment: Qt.AlignHCenter
        }


        // =====================================================
        // WIFI SIGNAL BAR BACKGROUND
        // =====================================================

        Rectangle {
            // Center bar horizontally
            Layout.alignment: Qt.AlignHCenter

            // Width and height of the signal bar
            Layout.preferredWidth: root.width * 0.65
            Layout.preferredHeight: root.height / 20

            // Make ends rounded
            radius: height / 2

            // Background color of the bar
            color: "#2d3748"

            // Only show when connected
            visible: wifiConnected


            // =================================================
            // WIFI SIGNAL BAR FILL
            // This inner rectangle shows current signal level
            // =================================================

            Rectangle {
                // Fill full bar height
                height: parent.height

                // Match rounded corners
                radius: parent.radius

                // Width depends on wifiSignal value
                width: parent.width * wifiSignal

                // Teal if connected, soft red if not
                color: wifiConnected ? "#14b8a6" : "#f87171"

                // Animate bar width smoothly when signal changes
                Behavior on width {
                    NumberAnimation {
                        duration: 400
                        easing.type: Easing.OutQuad
                    }
                }
            }
        }
    }


    // =========================================================
    // SWITCH CONTROL
    // Independent from ColumnLayout, anchored at bottom center
    // =========================================================

    Switch {
        // Position switch at bottom center of card
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 10
        anchors.horizontalCenter: parent.horizontalCenter

        // Ensure switch appears above other elements
        z: 2

        // Bind switch state to wifiStatus property
        checked: wifiStatus

        // Change Material accent color depending on state
        Material.accent: checked ? "green" : "red"

        // Emit the new desired state; the parent calls the backend.
        onClicked: {
            root.switchChecked(checked)
        }
    }


    // =========================================================
    // ANIMATIONS
    // =========================================================

    // Smooth scale animation when card is pressed/released
    Behavior on scale {
        NumberAnimation {
            duration: 100
            easing.type: Easing.InOutQuad
        }
    }

    // Smooth background color transition on hover
    Behavior on color {
        ColorAnimation {
            duration: 120
        }
    }


    // =========================================================
    // INTERACTION AREA
    // Handles hover, click, and press behavior for whole card
    // =========================================================

    MouseArea {
        // Cover the entire card
        anchors.fill: parent

        // Enable hover detection
        hoverEnabled: true

        // Show pointing hand cursor
        cursorShape: Qt.PointingHandCursor

        // Emit root pressed signal when clicked
        onClicked: {
            root.pressed()
        }

        // Shrink card slightly when pressed
        onPressed: {
            root.scale = root.pressedScale
        }

        // Restore card scale when released
        onReleased: {
            root.scale = root.normalScale
        }

        // Restore scale if click gets canceled
        onCanceled: {
            root.scale = root.normalScale
        }

        // Change background color on hover enter
        onEntered: root.color = root.hoverColor

        // Restore background color on hover exit
        onExited: root.color = root.normalColor
    }
}
