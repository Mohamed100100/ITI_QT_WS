// ============================================================================
// 21.Network_and_REST / 01.HTTP_REST_and_JSON / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : HTTP, REST and JSON — the data formats behind network requests.
// Goal  : understand JSON before adding real networking:
//           • a JSON document is plain text with objects {} and arrays []
//           • JSON.parse() turns that text into JavaScript values
//           • object properties and array items are read with dot notation
//           • ListModel.append() stores extracted records for the UI
//           • ListView creates one delegate per model row automatically
//         No network call is made here — this is the local data bridge that
//         the XMLHttpRequest example in topic 02 will feed.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt).
// ============================================================================

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Window {
    id: root
    width: 900
    height: 720
    minimumWidth: 760
    minimumHeight: 600
    visible: true
    title: qsTr("21.01 — HTTP, REST and JSON")
    color: "#12141c"

    // A small JSON response in the same shape as https://dummyjson.com/users:
    // one top-level object with a "users" array of user objects.
    readonly property string sampleResponse: '{"users":[' +
        '{"id":1,"firstName":"Emily","lastName":"Johnson","age":28},' +
        '{"id":2,"firstName":"Michael","lastName":"Williams","age":34},' +
        '{"id":3,"firstName":"Sophia","lastName":"Brown","age":31},' +
        '{"id":4,"firstName":"James","lastName":"Davis","age":29}' +
        '],"total":4,"skip":0,"limit":4}'

    // Last result shown to the user.
    property string status: "Press “Parse sample JSON” to turn the JSON text into model rows."

    // ListModel is the bridge between parsed data and the ListView below.
    // Each appended item has one role: "userdata".
    ListModel {
        id: listModelId
    }

    // Extract one user's fields and append the combined display string.
    function addUserToModel(firstName, lastName) {
        listModelId.append({
            "userdata": firstName + " " + lastName
        })
    }

    // Convert the JSON string -> JavaScript object -> ListModel rows.
    function parseSample() {
        listModelId.clear()

        try {
            // JSON.parse converts text into a JavaScript object.
            var data = JSON.parse(root.sampleResponse)

            // data.users is a JavaScript array; each item has firstName/lastName.
            if (data.users && data.users.length > 0) {
                data.users.forEach(function(user) {
                    addUserToModel(user.firstName, user.lastName)
                })
                root.status = "Parsed " + data.users.length
                            + " objects from data.users (total field: " + data.total + ")."
            } else {
                root.status = "The response parsed, but data.users was empty or missing."
            }
        } catch (error) {
            // JSON.parse throws on malformed text; catch it so the app stays alive.
            root.status = "JSON syntax error: " + error
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // Header
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Rectangle {
                Layout.preferredWidth: 6
                Layout.preferredHeight: 52
                radius: 3
                color: "#7aa2f7"
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Label {
                    text: "HTTP, REST and JSON"
                    color: "#ffffff"
                    font.pixelSize: 26
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "JSON is the text format APIs send back. JSON.parse() turns that text into JS objects; ListModel stores the extracted rows and ListView displays them."
                    color: "#9aa5ce"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }
            }

            Label {
                text: "JSON → JS object → ListModel"
                color: "#7aa2f7"
                font.pixelSize: 13
                font.bold: true
            }
        }

        // --------------------------------------------------------------------
        // JSON preview card
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 150
            radius: 14
            color: "#171a24"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 8

                Label {
                    text: "Response text (before JSON.parse)"
                    color: "#c0caf5"
                    font.pixelSize: 13
                    font.bold: true
                }

                ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    Label {
                        text: root.sampleResponse
                        color: "#9ece6a"
                        font.family: "monospace"
                        font.pixelSize: 12
                        wrapMode: Text.WrapAnywhere
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // Toolbar: parse the text, show status and row count
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Button {
                text: "Parse sample JSON"
                onClicked: root.parseSample()
            }

            Label {
                Layout.fillWidth: true
                text: root.status
                color: "#9aa5ce"
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }

            Label {
                text: "Rows: " + listModelId.count
                color: "#e0af68"
                font.pixelSize: 13
                font.bold: true
            }
        }

        // --------------------------------------------------------------------
        // ListView — one delegate per ListModel row
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            ListView {
                id: userListView
                anchors.fill: parent
                anchors.margins: 12
                clip: true
                spacing: 8
                model: listModelId
                delegate: delegateId
                boundsBehavior: Flickable.StopAtBounds

                // Empty-state message while the model has no rows.
                Label {
                    anchors.centerIn: parent
                    visible: listModelId.count === 0
                    text: "No rows yet — press “Parse sample JSON”"
                    color: "#565f89"
                    font.pixelSize: 14
                }
            }
        }
    }

    // One reusable delegate description. ListView instantiates it per row.
    Component {
        id: delegateId

        Rectangle {
            id: rowCard

            required property string userdata
            required property int index

            width: ListView.view ? ListView.view.width : 0
            height: textId.implicitHeight + 24
            radius: 8
            color: "#252a3a"
            border.color: "#3b4260"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 12

                Label {
                    text: "#" + (rowCard.index + 1)
                    color: "#7aa2f7"
                    font.pixelSize: 13
                    font.bold: true
                }

                Label {
                    id: textId
                    Layout.fillWidth: true
                    text: rowCard.userdata
                    color: "#ffffff"
                    font.pixelSize: 15
                }
            }
        }
    }
}
