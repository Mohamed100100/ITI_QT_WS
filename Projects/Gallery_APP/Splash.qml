import QtQuick
import QtQuick.Controls
import QtMultimedia 6.5


Rectangle {
    id: splashRoot
    // Gradient Background
    gradient: Gradient {
        GradientStop { position: 0.0; color: "#1a1a2e" }
        GradientStop { position: 0.5; color: "#16213e" }
        GradientStop { position: 1.0; color: "#0f3460" }
    }

    // ═══════════════════════════════════════════
    // AUDIO PLAYER
    // ═══════════════════════════════════════════
    MediaPlayer {
        id: splashMusic
        source: "qrc:/sounds/splash_audio.mp3"
        audioOutput: audioOutput
    }

    AudioOutput {
        id: audioOutput
        volume: 1    // 0.0 to 1.0
    }

    // Start music when component is ready
    Component.onCompleted: {
        splashMusic.play()
    }
    // ══════════════════════════════════════════
    // =========== UI CONTENT ===================
    // ══════════════════════════════════════════
    Column {
        id: logoContainer
        anchors.centerIn: parent
        spacing: 10
        width: parent.width
        height: parent.height
        topPadding: 20
        // Image Logo
        Image {
            id: splashImage
            source: "qrc:/images/egypt.png"
            width : parent.width
            height: parent.height * 0.6
            fillMode: Image.PreserveAspectFit
            anchors.horizontalCenter: parent.horizontalCenter
        }

        // App Name
        Text {
            id: appName
            text: "Gallery App"
            font.pixelSize: 42
            font.bold: true
            font.family: "Segoe UI"
            color: "#ffffff"
            anchors.horizontalCenter: parent.horizontalCenter
        }

        // Subtitle
        Text {
            text: "Explore Your Memories"
            font.pixelSize: 16
            font.family: "Segoe UI"
            color: "#94a3b8"
            anchors.horizontalCenter: parent.horizontalCenter
        }
        // this is the loading indicator
        BusyIndicator {
            id: busyId
            width: 50
            height: 50
            running: true
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }

    // Timer to navigate to Home
    Timer {
        interval: 5000
        running: true
        repeat: false
        onTriggered: {
            // stop music and navigate to HomeScreen
            splashMusic.stop()
            stackView.replace(Qt.createComponent("HomeScreen.qml"))
        }
    }
}
