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

    // True immediately after "="; the next operator continues from result,
    // while the next digit starts a fresh expression.
    property bool justEvaluated: false

    // ================= CALCULATOR LOGIC =================
    function isOperator(character) {
        return character === "+" || character === "-"
            || character === "*" || character === "/"
    }

    function isNumericResult(value) {
        return value !== "" && value !== "Error"
            && value !== "undefined" && value !== "NaN"
            && value !== "Infinity" && !isNaN(Number(value))
    }

    function appendDigit(digit) {
        if (justEvaluated) {
            inputNumber = digit
            justEvaluated = false
        } else {
            inputNumber += digit
        }
    }

    function appendOperator(operatorSymbol) {
        // Continue from the answer after "=": 5*5 = 25, then +3 = 28.
        if (justEvaluated) {
            inputNumber = result + operatorSymbol
            justEvaluated = false
            return
        }

        // Pressing an operator first starts from the previous answer (or 0).
        if (inputNumber.length === 0) {
            inputNumber = (isNumericResult(result) ? result : "0") + operatorSymbol
            return
        }

        var lastCharacter = inputNumber.charAt(inputNumber.length - 1)
        if (isOperator(lastCharacter)) {
            // Replace a trailing operator instead of building "5++".
            inputNumber = inputNumber.slice(0, -1) + operatorSymbol
        } else {
            inputNumber += operatorSymbol
        }
    }

    function clearAll() {
        inputNumber = ""
        result = "0"
        justEvaluated = false
    }

    function calculate() {
        var expression = inputNumber.trim()

        // If the user presses "=" after an operator, evaluate the left side.
        while (expression.length > 0
               && isOperator(expression.charAt(expression.length - 1))) {
            expression = expression.slice(0, -1)
        }

        if (expression.length === 0)
            return

        var value = backend.processExpression(expression)
        if (!isNumericResult(value)) {
            result = "Error"
            justEvaluated = false
            return
        }

        result = value
        inputNumber = ""
        justEvaluated = true
    }

    // Explicit light background (also makes offscreen/window grabs consistent).
    Rectangle {
        anchors.fill: parent
        color: "#f4f4f5"
    }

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
            MButton { btnText: "7"; onBtnClicked: appendDigit("7") }
            MButton { btnText: "8"; onBtnClicked: appendDigit("8") }
            MButton { btnText: "9"; onBtnClicked: appendDigit("9") }
            MButton { btnText: "/"; onBtnClicked: appendOperator("/") }

            // ---------------- ROW 2 ----------------
            MButton { btnText: "4"; onBtnClicked: appendDigit("4") }
            MButton { btnText: "5"; onBtnClicked: appendDigit("5") }
            MButton { btnText: "6"; onBtnClicked: appendDigit("6") }
            MButton { btnText: "*"; onBtnClicked: appendOperator("*") }

            // ---------------- ROW 3 ----------------
            MButton { btnText: "1"; onBtnClicked: appendDigit("1") }
            MButton { btnText: "2"; onBtnClicked: appendDigit("2") }
            MButton { btnText: "3"; onBtnClicked: appendDigit("3") }
            MButton { btnText: "-"; onBtnClicked: appendOperator("-") }

            // ---------------- ROW 4 ----------------
            MButton { btnText: "0"; onBtnClicked: appendDigit("0") }

            // Clear button: clears input, result and chaining state
            MButton { btnText: "C"; onBtnClicked: clearAll() }

            // Equals button: evaluates the current expression
            MButton { btnText: "="; onBtnClicked: calculate() }

            // Plus button: starts from the previous answer when appropriate
            MButton { btnText: "+"; onBtnClicked: appendOperator("+") }
        }
    }
}
