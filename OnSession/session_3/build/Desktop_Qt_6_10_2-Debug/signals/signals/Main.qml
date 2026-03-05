import QtQuick

Window {
    width: 640
    height: 480
    visible: true
    title: qsTr("Hello World")

    Rectangle{
        id: rectId
        height: 100
        width: 100
        color: "red"

        // this is the signal and it needs to be emitted with string value when we want to send a greeting message to the handler
        signal greeting(string msg)

        // handler
        // it will be called when the greeting signal is emitted and it will receive the message as a parameter
        // we use function(msg) to get the message parameter from the signal and use it in the handler
        onGreeting: function(msg){
            console.log("Greeting signal received: " + msg)
        }

        // this is another signal that we will connect to a normal function instead of a signal handler, this is useful when we want to reuse the same function to handle multiple signals or when we want to handle the signal in a different way than the default signal handler
        signal greeting_with_Normal_Handler(string msg)

        // make normal function to be the handler for certain signal
        function myFunction(msg){
            console.log("My function called with message: " + msg)
        }

        MouseArea{
            // we will give the mouse area an id to be able to handle its signals from outside the rectangle item
            id: mouseId
            anchors.fill: parent
            onClicked: {
                console.log("Rectangle clicked")
                 // we emit the greeting signal with a message when the rectangle is clicked
                greeting("Hello from the rectangle!")
                greeting_with_Normal_Handler("Hello from the rectangle with normal handler!")
            }
        }

        // Connections{
        //     // handle signal of clicking the rectangle from outside the rectangle item
        //     // the target of the connections element is the mouse area, so we will handle the signals of the mouse area from outside the rectangle item
        //     target: mouseId
        //     // normal function
        //     function onClicked(){
        //         console.log("Rectangle clicked from outside" + mouse.x + " " + mouse.y)
        //     }
        // }

    }

    Component.onCompleted: {
        // we can also call the function from outside the rectangle item when the component is completed
        // we can call the function directly by its name and pass the message
        rectId.greeting_with_Normal_Handler.connect(rectId.myFunction)
    }
}
