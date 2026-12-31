import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// ═══════════════════════════════════════════
// SPLASH SCREEN
// ═══════════════════════════════════════════
// This is the first screen users see when opening the app
// It displays the app logo, name, and a loading indicator
// After 3 seconds, it automatically navigates to the Home screen

Rectangle {
    id: splashRoot

    // ═══════════════════════════════════════════
    // BACKGROUND GRADIENT
    // ═══════════════════════════════════════════
    // Dark purple/blue gradient for modern look
    // Three color stops create smooth transition from top to bottom
    gradient: Gradient {
        GradientStop { position: 0.0; color: "#2b2d42" }  // dark blue-gray
        GradientStop { position: 0.5; color: "#1f2233" }  // deeper tone
        GradientStop { position: 1.0; color: "#141824" }  // very dark bottom
    }

    // ═══════════════════════════════════════════
    // MAIN CONTENT CONTAINER
    // ═══════════════════════════════════════════
    // Column layout to stack elements vertically
    // Contains: logo, app name, tagline, and loading indicator
    ColumnLayout {
        id: contentColumn
        // Center the column in the middle of the screen and make it fill the width and height of the parent
        anchors.centerIn: parent
        spacing: 20

        // ═══════════════════════════════════════════
        // 1.APP LOGO CONTAINER
        // ═══════════════════════════════════════════
        // Rounded rectangle with wireless signal icon
        // Has a subtle pulse animation to make it feel alive
        Rectangle {
            id: logoContainer
            // i will make it fixed size to ensure it looks good on all screen sizes and doesn't get too big or small
            height: 250
            width: 250
            radius: 30
            color: "#3b82f6"  // Primary blue color
            // put the logo in the center of the container
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: 20


            // Wireless signal emoji as logo
            // Text {
            //     id: logoIcon
            //     text: "📶"
            //     font.pixelSize: 60
            //     anchors.centerIn: parent
            // }

            Image{
                id:wirelesslogo
                source: "qrc:/images/wireless.png"
                width: 60
                height: 60
                fillMode: Image.PreserveAspectFit
                anchors.fill: parent

            }

            // ═══════════════════════════════════════════
            // LOGO PULSE ANIMATION
            // ═══════════════════════════════════════════
            // Sequential animation that loops infinitely
            // Makes the logo scale up and down slightly
            // Creates a "breathing" effect to show app is loading
            //SequentialAnimation means multiple animations run one after another in order.
            // on scale means this animation targets the object's scale property.
            SequentialAnimation on scale {
                // This tells the animation to repeat forever.
                loops: Animation.Infinite
                // Starts the animation automatically, If running were false, it would be defined but not playing.
                running: true

                // A. Scale up to 1.05 (5% larger)
                NumberAnimation {
                    to: 1.05
                    duration: 800
                    easing.type: Easing.InOutQuad
                }

                // B. Scale back down to 1.0 (normal size)
                NumberAnimation {
                    to: 1.0
                    duration: 800
                    easing.type: Easing.InOutQuad
                }
            }
        }

        // ═══════════════════════════════════════════
        // 2. APP NAME TEXT
        // ═══════════════════════════════════════════
        // Large bold text displaying the app name
        Text {
            id: appNameText
            text: "Wireless Control"
            font.pixelSize: 32
            font.bold: true
            font.family: "Segoe UI"
            color: "#ffffff"
            Layout.alignment: Qt.AlignHCenter
        }

        // ═══════════════════════════════════════════
        // 3.TAGLINE TEXT
        // ═══════════════════════════════════════════
        // Smaller text with app description/tagline
        // Uses secondary color for visual hierarchy
        Text {
            id: taglineText
            text: "Manage Your Connections"
            font.pixelSize: 16
            font.family: "Segoe UI"
            color: "#94a3b8"  // Secondary gray color
            Layout.alignment: Qt.AlignHCenter
        }

        // ═══════════════════════════════════════════
        // 4.SPACER
        // ═══════════════════════════════════════════
        // Empty item to add extra space before loading indicator
        // this will be hidden on smaller screens to save space
        Item {
            width: 1
            height: 30
        }

        // ═══════════════════════════════════════════
        // 5. LOADING INDICATOR
        // ═══════════════════════════════════════════
        // Built-in Qt Quick spinning indicator
        // Shows that the app is loading/initializing
        BusyIndicator {
            id: loadingIndicator
            width: 50
            height: 50
            running: true  // Start spinning immediately
            Layout.alignment: Qt.AlignHCenter

            // Custom color for the indicator
            palette.dark: "#3b82f6"
        }

        // ═══════════════════════════════════════════
        // 6.LOADING TEXT
        // ═══════════════════════════════════════════
        // Text below the spinner to indicate loading status
        Text {
            id: loadingText
            text: "Loading..."
            font.pixelSize: 14
            color: "#64748b"  // Muted gray color
            Layout.alignment: Qt.AlignHCenter
        }
    }

    // ═══════════════════════════════════════════
    // VERSION TEXT AT BOTTOM
    // ═══════════════════════════════════════════
    // Shows app version at the bottom of the screen
    // Positioned using anchors to stay at bottom regardless of screen size
    Text {
        id: versionText
        // text: "v1.0.0"
        font.pixelSize: 12
        color: "#475569"
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 30
        Layout.alignment: Qt.AlignHCenter
    }

    // ═══════════════════════════════════════════
    // NAVIGATION TIMER
    // ═══════════════════════════════════════════
    // Timer that fires once after 3 seconds (3000 ms)
    // When triggered, it navigates to the Home screen
    // Uses stackView.replace() to replace splash with home
    // (replace instead of push so user can't go back to splash)
    Timer {
        id: navigationTimer
        interval: 3000  // 3 seconds
        running: true   // Start immediately when screen loads
        repeat: false   // Only fire once

        onTriggered: {
            // Replace current screen (Splash) with Home screen
            // Using replace() instead of push() prevents going back to splash
            console.log("Navigating to Home Screen...")
            stackView.replace(Qt.resolvedUrl("HomeScreen/HomeScreen.qml"))
        }
    }

    // ═══════════════════════════════════════════
    // FADE IN ANIMATION ON LOAD
    // ═══════════════════════════════════════════
    // When the splash screen appears, it fades in from transparent
    // This creates a smooth entrance effect

    // Start with opacity 0 (invisible)
    // so the splash screen will be invisible when it first loads, and then the animation will fade it in to full opacity (1) over 500 milliseconds.
    opacity: 0

    // When component is fully loaded, start fade in animation
    Component.onCompleted: {
        fadeInAnimation.start()
    }

    // Fade in animation - opacity goes from 0 to 1
    // this takes target and number property and move it from value to another over a specified duration with easing
    NumberAnimation {
        id: fadeInAnimation
        target: splashRoot
        property: "opacity"
        from: 0
        to: 1
        duration: 500  // Half second fade in
        easing.type: Easing.OutQuad
    }

    // this is the logo of the ITI that will be shown at the bottom right corner of the splash screen, it is a small image with a width and height of 100 pixels, and it is anchored to the bottom and right edges of the parent with a margin of 10 pixels.
    Image{
        id: itiLogo
        source: "qrc:/images/logo.png"
        width: 100
        height: 100
        fillMode: Image.PreserveAspectFit
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 30
        anchors.right: parent.right
        anchors.rightMargin: 30
    }
}

