import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

Rectangle {
    color: "#1e293b"
    width: parent.width

    property string mainTitle: "Main  Title"
    property string subTitle: "Sub Title"
    property bool switchStatus: false
    signal backClicked()
    signal switchClicked()

    RowLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 8

        RoundButton {
            text: "↩"
             font.pixelSize: 20
             font.weight: Font.Bold
            onClicked: {
                console.log("Back button clicked")
                backClicked()
            }
        }

        ColumnLayout{
            spacing: 5
            Layout.alignment: Qt.AlignCenter
            Text {
                text: mainTitle
                font.pixelSize:40
                font.weight: Font.Bold
                font.letterSpacing: 3
                color: "#f1f5f9"

                Layout.alignment: Qt.AlignCenter
            }

            Text {
                text: subTitle
                font.pixelSize: 13
                color: "#94a3b8"
                font.weight: Font.Medium
                 Layout.alignment: Qt.AlignCenter
            }
        }

        Switch {
            Layout.alignment: Qt.AlignRight
             checked: switchStatus
             Material.accent: "green"
             onClicked: {
                 switchClicked()
             }
        }
    }
}
