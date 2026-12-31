pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material


Rectangle {
    id: root   // Root Bluetooth card

    // ─────────────────────────────────────────────
    // BACKGROUND STATE
    // ─────────────────────────────────────────────

    color: normalColor
    radius: 20
    scale: normalScale


    // ─────────────────────────────────────────────
    // PROPERTIES (Bluetooth API)
    // ─────────────────────────────────────────────

    property bool bluetoothConnected: false   // connection state
    property bool bluetoothStatus: false       // ON/OFF switch state
    property string bluetoothName: "My Bluetooth Device"

    signal pressed()   // emitted when card is clicked
    signal switchChecked(bool checked)   // emitted when the switch is toggled


    // ─────────────────────────────────────────────
    // ANIMATION CONSTANTS
    // ─────────────────────────────────────────────

    property real normalScale: 1.0
    property real pressedScale: 0.95


    // ─────────────────────────────────────────────
    // COLORS
    // ─────────────────────────────────────────────

    property color normalColor: "#1e293b"
    property color hoverColor: "#334155"


    // ─────────────────────────────────────────────
    // STATUS INDICATOR (top-right dot)
    // ─────────────────────────────────────────────

    Rectangle {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 10
        anchors.rightMargin: 10

        width: parent.width / 15
        height: parent.height / 15
        radius: 100

        color: root.bluetoothConnected ? "#1abc9c" : "#e74c3c"
    }


    // ─────────────────────────────────────────────
    // BLUETOOTH ICON
    // ─────────────────────────────────────────────

    Image {
        id: bluetoothLogoId

        width: parent.width / 3
        height: parent.height / 2

        anchors.top: parent.top
        anchors.topMargin: 20
        anchors.horizontalCenter: parent.horizontalCenter

        source: "qrc:/images/bluetooth.png"
        fillMode: Image.PreserveAspectFit
    }


    // ─────────────────────────────────────────────
    // DEVICE NAME
    // ─────────────────────────────────────────────

    Text {
        id: bluetoothNameText

        anchors.top: bluetoothLogoId.bottom
        anchors.topMargin: 20
        anchors.horizontalCenter: parent.horizontalCenter

        text: root.bluetoothConnected ? root.bluetoothName : "Not Connected"

        font.pixelSize: 20
        color: root.bluetoothConnected ? "white" : "#e74c3c"
    }


    // ─────────────────────────────────────────────
    // SWITCH (ON/OFF CONTROL)
    // ─────────────────────────────────────────────

    Switch {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 10
        anchors.horizontalCenter: parent.horizontalCenter

        z: 1

        checked: root.bluetoothStatus

        Material.accent: checked ? "#1abc9c" : "#e74c3c"

        onClicked: {
            root.switchChecked(checked)
        }
    }


    // ─────────────────────────────────────────────
    // ANIMATIONS
    // ─────────────────────────────────────────────

    Behavior on scale {
        NumberAnimation {
            duration: 100
            easing.type: Easing.InOutQuad
        }
    }

    Behavior on color {
        ColorAnimation { duration: 120 }
    }


    // ─────────────────────────────────────────────
    // INTERACTION
    // ─────────────────────────────────────────────

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            root.pressed()
        }

        onPressed: {
            root.scale = root.pressedScale
        }

        onReleased: {
            root.scale = root.normalScale
        }

        onCanceled: {
            root.scale = root.normalScale
        }

        onEntered: root.color = root.hoverColor
        onExited: root.color = root.normalColor
    }
}
