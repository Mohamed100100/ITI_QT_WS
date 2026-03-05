import QtQuick

Window {
    width: 640
    height: 480
    visible: true
    title: qsTr("Hello World")

    // we import the MButton component that we created in MButton.qml
    Column{
        spacing: 5
        anchors.centerIn: parent
        // it is like function calling, we create an instance of the MButton component and set its properties and signal handlers
        MButton{
            id: btn1
            // this attributes are defined in the MButton.qml file as properties,
            // we can set them from here when we create an instance of the component
            // this attributes are for the item at the qml file
            // and if we want to set any attribute at the button file (text for example) we must make it alias property
            btnText: "Button 1"
            onBtnClicked: {
                console.log(btnText+" clicked")
            }
        }

        // create more than one instance of the MButton component to show how we can reuse it and set different properties and signal handlers for each instance
        MButton{
            id: btn2
            // this attributes are defined in the MButton.qml file as properties,
            // we can set them from here when we create an instance of the component
            btnText: "Button 2"
            onBtnClicked: {
                console.log(btnText+" clicked")
            }
        }
    }




}
