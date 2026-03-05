import QtQuick

Window {
    width: 640
    height: 480
    visible: true
    title: qsTr("Hello World")


    //Positioner
    //1. Flow
    //2.Grid
    //3.GridLayout
    Flow{
        visible: false
        anchors.fill: parent
        anchors.margins: 5
        // the flow is the direction in which the items will be laid out,
        // it can be LeftToRight, RightToLeft, TopToBottom, BottomToTop
        flow: Flow.LeftToRight

        // the layoutDirection is the direction in which the items will be laid out when the flow is LeftToRight or RightToLeft, it can be LeftToRight or RightToLeft
        layoutDirection: Qt.LeftToRight
        Rectangle{
            width: 100
            height: 100
            color: "red"
            Text{
                anchors.centerIn: parent
                text: "rect1"
            }
        }
        Rectangle{
            width: 100
            height: 100
            color: "red"
            Text{
                anchors.centerIn: parent
                text: "rect2"
            }
        }
        Rectangle{
            width: 100
            height: 100
            color: "red"
            Text{
                anchors.centerIn: parent
                text: "rect3"
            }
        }
        Rectangle {
            width: 100
            height: 100
            color: "red"
            Text{
                anchors.centerIn: parent
                text: "rect4"
            }
        }

        Rectangle {
            width: 100
            height: 100
            color: "red"
            Text{
                anchors.centerIn: parent
                text: "rect5"
            }
        }

        Rectangle {
            width: 100
            height: 100
            color: "red"
            Text{
                anchors.centerIn: parent
                text: "rect6"
            }
        }

        Rectangle {
            width: 100
            height: 100
            color: "red"
            Text{
                anchors.centerIn: parent
                text: "rect7"
            }
        }
    }

    // 2. Grid

    Grid{
        anchors.fill: parent
        anchors.margins: 50
        spacing: 10
        columns: 3
        rows: 3

        Rectangle{
            width: 100
            height: 100
            color: "red"
            Text{
                anchors.centerIn: parent
                text: "rect1"
            }
        }
        Rectangle{
            width: 100
            height: 100
            color: "red"
            Text{
                anchors.centerIn: parent
                text: "rect2"
            }
        }
        Rectangle{
            width: 100
            height: 100
            color: "red"
            Text{
                anchors.centerIn: parent
                text: "rect3"
            }
        }
        Rectangle {
            width: 100
            height: 100
            color: "red"
            Text{
                anchors.centerIn: parent
                text: "rect4"
            }
        }

        Rectangle {
            width: 100
            height: 100
            color: "red"
            Text{
                anchors.centerIn: parent
                text: "rect5"
            }
        }

        Rectangle {
            width: 100
            height: 100
            color: "red"
            Text{
                anchors.centerIn: parent
                text: "rect6"
            }
        }

        Rectangle {
            width: 100
            height: 100
            color: "red"
            Text{
                anchors.centerIn: parent
                text: "rect7"
            }
        }
    }
}
