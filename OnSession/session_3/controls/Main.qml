import QtQuick
import QtQuick.Controls 2.15
import QtQuick.Layouts

ApplicationWindow {
    visible: true
    width: 640
    height: 480
    title: qsTr("Hello World")
    color: "lightblue"

    // ColumnLayout {
    //     anchors.centerIn: parent
    //     spacing: 20

    //     BusyIndicator {
    //         id: busyId
    //         width: 50
    //         height: 50
    //         running: true
    //         Layout.alignment: Qt.AlignHCenter
    //     }

    //     Button {
    //         text: "Start"
    //         onClicked: busyId.running = true
    //         Layout.alignment: Qt.AlignHCenter
    //     }

    //     // Button {
    //     //     text: "Stop"
    //     //     onClicked: busyId.running = false
    //     //     Layout.alignment: Qt.AlignHCenter
    //     // }

    //     Dial{
    //        Layout.alignment: Qt.AlignHCenter
    //        anchors.centerIn: parent
    //        from: 0
    //        to: 100
    //        onValueChanged: function(){
    //            valueText.text = "Value: " + parsrInt(value,10)
    //        }
    //     }

    //     Text{
    //         id: valueText
    //         text: "Value: N/A"
    //         Layout.alignment: Qt.AlignHCenter
    //     }

    // }

        // // this is the swipe view and page indicator example, it is a common way to create a swipeable interface with multiple pages and an indicator to show the current page
        // SwipeView{
        //     id: swipeId
        //     anchors.fill: parent
        //     // count of pages in the swipe view, it is important to set it to the number of pages we have in the swipe view, otherwise the page indicator will not work correctly
        //     // currentIndex: pageIndicatorId.currentIndex
        //     anchors.bottomMargin : 20
        //     Rectangle{
        //         color: "red"
        //         Text{
        //             anchors.centerIn: parent
        //             text: "Page 1"
        //         }
        //     }
        //     Rectangle{
        //         color: "green"
        //         Text{
        //             anchors.centerIn: parent
        //             text: "Page 2"
        //         }
        //     }
        // }
        // PageIndicator{
        //     id: pageIndicatorId
        //     anchors.horizontalCenter: swipeId.horizontalCenter
        //     anchors.bottom: swipeId.bottom
        //     anchors.bottomMargin: 20

        //     // the count of pages in the swipe view, it is important to set it to the number of pages we have in the swipe view, otherwise the page indicator will not work correctly
        //     // number of dots
        //     count: swipeId.count
        //     // this will be changed when the current page in the swipe view changes, it will update the current index of the page indicator to show the correct dot as active
        //     currentIndex: swipeId.currentIndex
        // }



    //-------------------------------------------------------------------------

    Column{
        spacing: 10
        anchors.centerIn: parent

    //     ProgressBar{
    //         id: progressId
    //         width: 400
    //         from: 0
    //         to: 100
    //         value: 30
    //     }

    //     Button{
    //         text: "Start Animation"
    //         onClicked: animId.start()

    //     }
    // }


    // // this will generate number from 0 to 100 and the value move in the 5s duration, and it will update the value of the progress bar to show the animation of the progress bar filling up from 0 to 100
    // NumberAnimation {
    //     id: animId
    //     target: progressId
    //     property: "value"
    //     duration: 5000
    //     from: 0
    //     to: 100
    // }

        // RangeSlider{
        //     id: rangeId
        //     from: 0
        //     to: 100
        //     stepSize: 5
        //     first.value: 0
        //     second.value: 100
        // }

        // Text {
        //     id: rangeValueText
        //     text: "Range: " + rangeId.first.value + " - " + rangeId.second.value
        // }


        // Switch{
        //     id: switchId
        //     text: "wifi"
        //     onCheckedChanged: function(){
        //         wifiStatusText.text= ("Switch is " + (checked ? "On" : "Off"))
        //     }
        // }
        // Text {
        //     id: wifiStatusText
        //     text: qsTr("text")
        // }
    }


}
