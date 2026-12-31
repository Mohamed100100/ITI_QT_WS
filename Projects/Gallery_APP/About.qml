import QtQuick
import QtQuick.Controls

Rectangle {
    id: aboutRoot

    // Gradient Background matching app theme
    gradient: Gradient {
        GradientStop { position: 0.0; color: "#0f0c29" }
        GradientStop { position: 0.5; color: "#302b63" }
        GradientStop { position: 1.0; color: "#24243e" }
    }

    // ═══════════════════════════════════════════
    // HEADER with Back Button
    // ═══════════════════════════════════════════
    Rectangle {
        id: header
        width: parent.width
        height: 70
        color: "#20ffffff"
        anchors.top: parent.top

        // Back Button
        Rectangle {
            id: backBtn
            width: 45
            height: 45
            radius: 15
            color: backMouse.containsMouse ? "#3b82f6" : "#20ffffff"
            border.color: "#3b82f6"
            border.width: 2
            anchors.left: parent.left
            anchors.leftMargin: 20
            anchors.verticalCenter: parent.verticalCenter

            Behavior on color {
                ColorAnimation { duration: 200 }
            }

            Text {
                text: "←"
                font.pixelSize: 24
                font.bold: true
                color: "#ffffff"
                anchors.centerIn: parent
            }

            MouseArea {
                id: backMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    stackView.pop()
                }
            }
        }

        // Header Title
        Text {
            text: "ℹ️ About"
            font.pixelSize: 40
            font.bold: true
            color: "#ffffff"
            anchors.centerIn: parent
        }
    }

    // ═══════════════════════════════════════════
    // MAIN CONTENT
    // ═══════════════════════════════════════════
    Column {
        id: contentColumn
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 30
        spacing: 25
        width: parent.width * 0.85

        // App Logo
        Rectangle {
            width: 120
            height: 120
            radius: 30
            color: "#3b82f6"
            anchors.horizontalCenter: parent.horizontalCenter

            Text {
                text: "🖼️"
                font.pixelSize: 60
                anchors.centerIn: parent
            }

            // Subtle pulse animation
            SequentialAnimation on scale {
                loops: Animation.Infinite
                NumberAnimation { to: 1.05; duration: 1000; easing.type: Easing.InOutQuad }
                NumberAnimation { to: 1.0; duration: 1000; easing.type: Easing.InOutQuad }
            }
        }

        // App Name
        Text {
            text: "Gallery App"
            font.pixelSize: 36
            font.bold: true
            color: "#ffffff"
            anchors.horizontalCenter: parent.horizontalCenter
        }

        // Version
        Rectangle {
            width: 100
            height: 30
            radius: 15
            color: "#20ffffff"
            anchors.horizontalCenter: parent.horizontalCenter

            Text {
                text: "v1.0.0"
                font.pixelSize: 14
                color: "#94a3b8"
                anchors.centerIn: parent
            }
        }

        // Divider
        Rectangle {
            width: 200
            height: 2
            radius: 1
            color: "#3b82f6"
            anchors.horizontalCenter: parent.horizontalCenter
        }

        // Description Card
        Rectangle {
            width: parent.width
            height: descriptionColumn.height + 40
            radius: 20
            color: "#20ffffff"
            border.color: "#40ffffff"
            border.width: 1
            anchors.horizontalCenter: parent.horizontalCenter

            Column {
                id: descriptionColumn
                anchors.centerIn: parent
                width: parent.width - 40
                spacing: 15

                Text {
                    text: "📝 Description"
                    font.pixelSize: 18
                    font.bold: true
                    color: "#3b82f6"
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Text {
                    text: "A modern gallery application built with Qt Quick/QML. " +
                          "Features include animated transitions, multimedia support, " +
                          "and a beautiful user interface with smooth animations."
                    font.pixelSize: 14
                    color: "#94a3b8"
                    width: parent.width
                    wrapMode: Text.WordWrap
                    horizontalAlignment: Text.AlignHCenter
                    lineHeight: 1.4
                }
            }
        }

        // Features List
        Rectangle {
            width: parent.width
            height: featuresColumn.height + 40
            radius: 20
            color: "#20ffffff"
            border.color: "#40ffffff"
            border.width: 1
            anchors.horizontalCenter: parent.horizontalCenter

            Column {
                id: featuresColumn
                anchors.centerIn: parent
                width: parent.width - 40
                spacing: 12

                Text {
                    text: "✨ Features"
                    font.pixelSize: 18
                    font.bold: true
                    color: "#10b981"
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                // Feature items
                Repeater {
                    model: [
                        "🎨 Modern gradient UI design",
                        "🔄 Smooth animations & transitions",
                        "🎵 Multimedia audio support",
                        "📱 Responsive layout",
                        "🖼️ Interactive gallery view",
                        "⏯️ Auto-scroll functionality"
                    ]

                    Text {
                        text: modelData
                        font.pixelSize: 13
                        color: "#cbd5e1"
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                }
            }
        }

        // Tech Stack
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 15

            Repeater {
                model: ["Qt 6", "QML", "Qt Quick"]

                Rectangle {
                    width: techText.width + 20
                    height: 30
                    radius: 15
                    color: "#3b82f6"

                    Text {
                        id: techText
                        text: modelData
                        font.pixelSize: 12
                        font.bold: true
                        color: "#ffffff"
                        anchors.centerIn: parent
                    }
                }
            }
        }
    }

    // ═══════════════════════════════════════════
    // FOOTER
    // ═══════════════════════════════════════════
    Column {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 30
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 8

        Text {
            text: "Made with ❤️ using Qt"
            font.pixelSize: 14
            color: "#64748b"
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Text {
            text: "© 2024 Gallery App Team"
            font.pixelSize: 12
            color: "#475569"
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }
}
