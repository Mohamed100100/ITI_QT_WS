import QtQuick

// item is the most basic visual element in QML,
// it can be used as a container for other elements
// it is unvisible and does not have any visual representation on its own,
// it is only used to group other elements together
// and has Positioning and Sizing properties that can be used to control the layout of its children
Item {
    id: rootId

    // the difference between width and implicitWidth is that width is the actual width of the item, while implicitWidth is the width that the item would like to have based on its content and layout
    // the implicitWidth is only used when the width is not set explicitly, if we set the width of the item, it will override the implicitWidth
    // we must set the size of the component, otherwise it will have a size of 0 and we won't see it on the screen
    width: buttonId.width
    height: buttonId.height


    // all of this properies are the configurations that we will set them when create an instance of this component in the Main.qml file
    // ------^^^^^^^^^^^-------
    // 1- this is a custom signal that we will emit when the button is clicked
    // we will put the implementaion of this signal handler in the qml file that will use this component
    signal btnClicked()
    // 2- this is a property alias that allows us to set the text of the button from outside the component
    property alias btnText: btnTxtId.text
    // you can take any attribute from any element in the component and make it an alias property to allow us to set it from outside the component when we create an instance of it
    // .....

    // this will be the button component
    Rectangle{
        id: buttonId
        // we take the size of the text and add some padding to it
        // this is a common approach to make sure the button is big enough to fit the text
        // we use btnTxtId.implicitWidth as the width of the text is not set explicitly, it will be calculated based on the content of the text and the font size
        // and this also for the height of the button, we take the implicitHeight of the text and add some padding to it
        width  : btnTxtId.implicitWidth  + 30
        height : btnTxtId.implicitHeight + 30

        radius: 8
        border.width: 1
        border.color: "#b0b0b0"

        color: mouseAreaId.pressed ? "#c8c8c8"
              : mouseAreaId.containsMouse ? "#e0e0e0"
              : "#f5f5f5"

        scale: mouseAreaId.containsMouse ? 1.05 : 1.0

        Text{
            id: btnTxtId
            anchors.centerIn: parent
            text: "Button"
            font.pixelSize: 20
            font.bold: true
            color: "#202020"
        }

        Behavior on scale {
            // we use a spring animation to make the button scale smoothly when we hover over it
            SpringAnimation {
                duration: 200
                spring: 3
                damping: 0.5
            }
        }

        Behavior on color {
            ColorAnimation { duration: 120 }
        }

        // this is a common way to handle mouse clicks in QML,
        //we use a MouseArea that fills the entire button
        MouseArea{
            id: mouseAreaId
            anchors.fill: parent
            hoverEnabled: true
            onClicked: {
                // put a console log here to see when the button is clicked
                console.log("Button clicked")
                // we emit the custom signal when the button is clicked
                rootId.btnClicked()
            }
        }
    }
}
