import QtQuick
import QtQuick.Layouts

// this rectangle will contain three parts
// 1. top section with info cards (date, time, temperature)
// =>> it will be represented as row with three rectangles inside it, each rectangle will be a card with some text and an icon
// 2. center section with app name and logo
// =>> it will be represented as a column with an image and two text elements
// 3. bottom section with navigation buttons (Gallery, About)
// =>> it will be represented as a row with two rectangles inside it, each rectangle will be a button with some text and an icon

Rectangle {
    id: homeRoot

    gradient: Gradient {
        GradientStop { position: 0.0; color: "#0f0c29" }
        GradientStop { position: 0.5; color: "#302b63" }
        GradientStop { position: 1.0; color: "#24243e" }
    }

    // ═══════════════════════════════════════════
    // 1. TOP SECTION - Info Cards
    // ═══════════════════════════════════════════
    // this row will contain the date, time and temperature cards
    // each card is a rectangle with a gradient background and some text inside
    Row {
        id: infoCards
        anchors.top: parent.top
        anchors.topMargin: 30
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 20

        // Date Card
        Rectangle {
            width: 150
            height: 80
            radius: 15
            color: "#20ffffff"
            border.color: "#40ffffff"
            border.width: 1

            Column {
                anchors.centerIn: parent
                spacing: 5
                // this will print the icon of the calendar
                Text {
                    text: "📅"
                    font.pixelSize: 20
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                // this will print the date in the format of "dd MMM yyyy"
                Text {
                    id: dateDisplay
                    text: Qt.formatDate(new Date(), "dd MMM yyyy")
                    font.pixelSize: 14
                    font.bold: true
                    color: "#ffffff"
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                // this will print the day of the week in the format of "dddd"
                Text {
                    text: Qt.formatDate(new Date(), "dddd")
                    font.pixelSize: 10
                    color: "#94a3b8"
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }
        }

        // Time Card
        Rectangle {
            width: 150
            height: 80
            radius: 15
            color: "#20ffffff"
            border.color: "#40ffffff"
            border.width: 1

            Column {
                anchors.centerIn: parent
                spacing: 5

                // this will print the icon of the clock
                Text {
                    text: "🕐"
                    font.pixelSize: 20
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                // this will print the time in the format of "hh:mm:ss"
                Text {
                    id: timeDisplay
                    text: Qt.formatTime(new Date(), "hh:mm:ss")
                    font.pixelSize: 16
                    font.bold: true
                    color: "#ffffff"
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                // this will print the text "Local Time"
                Text {
                    text: "Local Time"
                    font.pixelSize: 10
                    color: "#94a3b8"
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }
        }

        // Temperature Card
        Rectangle {
            width: 150
            height: 80
            radius: 15
            color: "#20ffffff"
            border.color: "#40ffffff"
            border.width: 1

            Column {
                anchors.centerIn: parent
                spacing: 5

                // this will print the icon of the thermometer
                Text {
                    text: "🌡️"
                    font.pixelSize: 20
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                // this will print the temperature in the format of "XX°C"
                Text {
                    id: tempDisplay
                    property int temp: Math.floor(Math.random() * 15 + 25)
                    text: temp + "°C"
                    font.pixelSize: 16
                    font.bold: true
                    // this will change the color of the temperature text based on the value of temp, if temp is greater than 30, it will be red, otherwise it will be green
                    color: temp > 30 ? "#ef4444" : "#22c55e"
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                // this will print the text "System Temp"
                Text {
                    text: "System Temp"
                    font.pixelSize: 10
                    color: "#94a3b8"
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }
        }
    }

    // Timer to update time
    // it will come every second and update the time and date displays
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            timeDisplay.text = Qt.formatTime(new Date(), "hh:mm:ss")
            dateDisplay.text = Qt.formatDate(new Date(), "dd MMM yyyy")
        }
    }

    // Timer to update temperature
    // it will come every 30 seconds and update the temperature display with a random value between 25 and 40
    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: {
            tempDisplay.temp = Math.floor(Math.random() * 15 + 25)
        }
    }

    // ═══════════════════════════════════════════
    // 2.CENTER Card - App Name
    // ═══════════════════════════════════════════
    Column {
        id: centerCard
        anchors.centerIn: parent
        spacing: 20

        // App Logo (optional)
        Rectangle {
            width: 100
            height: 100
            radius: 25
            color: "#3b82f6"
            anchors.horizontalCenter: parent.horizontalCenter

            Text {
                text: "🖼️"
                font.pixelSize: 50
                anchors.centerIn: parent
            }
        }

        Text {
            text: "Gallery App"
            font.pixelSize: 42
            font.bold: true
            color: "#ffffff"
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Text {
            text: "Explore • Discover • Share"
            font.pixelSize: 16
            color: "#94a3b8"
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }

    // ═══════════════════════════════════════════
    // BOTTOM - Navigation Buttons
    // ═══════════════════════════════════════════
    Row {
        id: navButtons
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 50
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 40

        // Gallery Button
        Rectangle {
            width: 140
            height: 50
            radius: 25
            // this will change the color of the button when the mouse is hovering over it, if the mouse is hovering, it will be a solid color, otherwise it will be a transparent color
            color: galleryMouse.containsMouse ? "#3b82f6" : "#20ffffff"
            border.color: "#3b82f6"
            border.width: 2

            // this will animate the color change when the mouse is hovering over the button
            Behavior on color {
                ColorAnimation { duration: 200 }
            }

            // this row will contain the icon and the text of the button
            Row {
                anchors.centerIn: parent
                spacing: 10

                Text {
                    text: "🖼️"
                    font.pixelSize: 20
                }

                Text {
                    text: "Gallery"
                    font.pixelSize: 16
                    font.bold: true
                    color: "#ffffff"
                }
            }

            MouseArea {
                id: galleryMouse
                // make the mouse area fill the entire button, so when the mouse is hovering over any part of the button, it will trigger the hover effect and the click event
                anchors.fill: parent
                // this will enable the hover effect for the button, so when the mouse is hovering over the button, it will change its color and cursor shape
                hoverEnabled: true
                // this will change the cursor to a pointing hand when the mouse is hovering over the button
                cursorShape: Qt.PointingHandCursor
                // this will print a message in the console when the button is clicked, and it will navigate to the Gallery screen
                onClicked: {
                    console.log("Gallery clicked!")
                    stackView.push(Qt.createComponent("Gallery.qml"))
                }
            }
        }

        // About Button
        Rectangle {
            width: 140
            height: 50
            radius: 25
            color: aboutMouse.containsMouse ? "#10b981" : "#20ffffff"
            border.color: "#10b981"
            border.width: 2

            Behavior on color {
                ColorAnimation { duration: 200 }
            }

            Row {
                anchors.centerIn: parent
                spacing: 10

                Text {
                    text: "ℹ️"
                    font.pixelSize: 20
                }

                Text {
                    text: "About"
                    font.pixelSize: 16
                    font.bold: true
                    color: "#ffffff"
                }
            }

            MouseArea {
                id: aboutMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    console.log("About clicked!")
                    // stackView.push(Qt.createComponent("About.qml"))
                }
            }
        }
    }
}
