import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Main window of the calculator
Window {
    width: 300        // Window width
    height: 420       // Window height
    visible: true     // Make the window visible when app starts
    title: qsTr("Gemy Calculator :)") // Window title

    // ================= PROPERTIES =================
    // Stores the current input entered by the user (e.g., "5+3")
    property string inputNumber: ""

    // Stores the last calculation result
    property string result     : "0"

    // ================= LAYOUT =================
    ColumnLayout {
        anchors.fill: parent   // Fill the entire window
        anchors.margins: 15    // Add margin from window edges
        spacing: 15            // Space between items vertically

        // ===== DISPLAY SCREEN =====
        Rectangle {
            Layout.preferredWidth: 270   // Fixed width for display
            Layout.preferredHeight: 90   // Fixed height for display
            color: "#202020"             // Dark background for calculator screen
            radius: 8                    // Rounded corners

            // ================= RESULT TEXT =================
            Text {
                id: resultText
                anchors.right: parent.right         // Align right
                anchors.top: parent.top             // Align top
                anchors.topMargin: 10               // Small top margin
                anchors.rightMargin: 15             // Small right margin

                text: result                        // Show the last result
                color: "white"                      // White font color
                font.pixelSize: 20                  // Smaller font for previous result
            }

            // ================= SEPARATOR LINE =================
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: resultText.bottom      // Below the result text
                height: 2                           // Thin line
                color: "#555555"                    // Gray color for line
                anchors.margins: 5                  // Add spacing around line
            }

            // ================= CURRENT INPUT =================
            Text {
                id: inputText
                anchors.right: parent.right         // Align right
                anchors.bottom: parent.bottom       // Align bottom
                anchors.bottomMargin: 10
                anchors.rightMargin: 15

                text: inputNumber                   // Show the input typed by the user
                color: "white"
                font.pixelSize: 32                  // Larger font for input
            }
        }

        // ===== BUTTON GRID =====
        GridLayout {
            Layout.fillWidth: true    // Fill the width of parent
            columns: 4                // 4 buttons per row
            rowSpacing: 10            // Space between rows
            columnSpacing: 30         // Space between columns

            // ---------------- ROW 1 ----------------
            MButton { btnText: "7"; onBtnClicked: inputNumber += "7" }  // Append 7 to input
            MButton { btnText: "8"; onBtnClicked: inputNumber += "8" }  // Append 8 to input
            MButton { btnText: "9"; onBtnClicked: inputNumber += "9" }  // Append 9 to input
            MButton { btnText: "/"; onBtnClicked: inputNumber += "/" }  // Append division operator

            // ---------------- ROW 2 ----------------
            MButton { btnText: "4"; onBtnClicked: inputNumber += "4" }
            MButton { btnText: "5"; onBtnClicked: inputNumber += "5" }
            MButton { btnText: "6"; onBtnClicked: inputNumber += "6" }
            MButton { btnText: "*"; onBtnClicked: inputNumber += "*" }  // Append multiplication operator

            // ---------------- ROW 3 ----------------
            MButton { btnText: "1"; onBtnClicked: inputNumber += "1" }
            MButton { btnText: "2"; onBtnClicked: inputNumber += "2" }
            MButton { btnText: "3"; onBtnClicked: inputNumber += "3" }
            MButton { btnText: "-"; onBtnClicked: inputNumber += "-" }  // Append subtraction operator

            // ---------------- ROW 4 ----------------
            MButton { btnText: "0"; onBtnClicked: inputNumber += "0" }

            // Clear button: clears input and result
            MButton { btnText: "C"; onBtnClicked: { inputNumber = ""; result = "0" } }

            // Equals button: sends input to backend, gets result, clears input
            MButton { btnText: "="; onBtnClicked: {
                result = backend.processExpression(inputNumber);  // Call C++ backend
                inputNumber = ""                                  // Clear input
            } }

            // Plus button: append plus operator
            MButton { btnText: "+"; onBtnClicked: inputNumber += "+" }
        }
    }
}
