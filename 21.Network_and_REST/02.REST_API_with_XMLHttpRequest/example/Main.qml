// ============================================================================
// 21.Network_and_REST / 02.REST_API_with_XMLHttpRequest / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : REST API with XMLHttpRequest — pure-QML networking.
// Goal  : fetch users from a real REST API and render them in QML:
//           • XMLHttpRequest.open("GET", url) + send()
//           • onreadystatechange + readyState constants (DONE, HEADERS_RECEIVED)
//           • xhr.status / xhr.statusText / xhr.responseText
//           • JSON.parse(responseText) -> JS object -> data.users array
//           • ListModel.append({ "userdata": firstName + " " + lastName })
//           • ListView + delegate render the model automatically
//           • generic fetchData(url, callback) reusable for any endpoint
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt).
//         The app needs internet access to reach https://dummyjson.com/users.
// ============================================================================

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Window {
    id: root
    width: 960
    height: 780
    minimumWidth: 760
    minimumHeight: 620
    visible: true
    title: qsTr("21.02 — REST API with XMLHttpRequest")
    color: "#12141c"

    // Endpoint documented in the source example. Change the path to try other
    // DummyJSON resources such as /products or /posts.
    readonly property string apiUrl: "https://dummyjson.com/users"

    // UI state while the asynchronous request is in flight.
    property bool loading: false
    property string status: "Press “Fetch Users From API” to send a GET request."
    property int lastStatusCode: 0

    // ------------------------------------------------------------------------
    // MODEL — stores the fetched users; starts empty and grows after the call.
    // Each row has one role: "userdata".
    // ------------------------------------------------------------------------
    ListModel {
        id: listModelId
    }

    // ------------------------------------------------------------------------
    // FUNCTION 1: Generic HTTP GET — reusable for any URL.
    // ------------------------------------------------------------------------
    function fetchData(url, callback) {
        var xhr = new XMLHttpRequest()

        // Fires every time xhr.readyState changes:
        //   1 = OPENED, 2 = HEADERS_RECEIVED, 3 = LOADING, 4 = DONE.
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.HEADERS_RECEIVED) {
                console.log("HEADERS_RECEIVED — status:", xhr.status)
            }

            if (xhr.readyState === XMLHttpRequest.DONE) {
                console.log("DONE — status:", xhr.status, xhr.statusText)
                if (xhr.status === 200) {
                    // Success: hand the JSON text back to the caller.
                    callback(xhr.responseText, xhr.status)
                } else {
                    // Non-200 (or status 0 on network failure): pass null + code.
                    console.log("Error: Cannot fetch data from API")
                    callback(null, xhr.status)
                }
            }
        }

        // Prepare the request and send it. Both calls return immediately;
        // the response arrives later in onreadystatechange.
        xhr.open("GET", url)
        console.log("Sending GET request to:", url)
        xhr.send()
    }

    // ------------------------------------------------------------------------
    // FUNCTION 2: API-specific logic — fetch users and fill the model.
    // ------------------------------------------------------------------------
    function fetchUsers() {
        root.loading = true
        root.lastStatusCode = 0
        root.status = "Fetching " + root.apiUrl + " ..."
        listModelId.clear()

        fetchData(root.apiUrl, function(response, statusCode) {
            root.loading = false
            root.lastStatusCode = statusCode

            if (!response) {
                if (statusCode === 0)
                    root.status = "Network error: no response from " + root.apiUrl
                else
                    root.status = "Request failed: HTTP status " + statusCode
                return
            }

            try {
                // Convert the response text into a JavaScript object.
                var data = JSON.parse(response)

                if (data.users && data.users.length > 0) {
                    console.log("Found " + data.users.length + " users")

                    // Add one ListModel row per user object.
                    data.users.forEach(function(user) {
                        addUserToModel(user.firstName, user.lastName)
                    })

                    root.status = "Loaded " + data.users.length + " users · total field: "
                                + data.total + " · HTTP " + statusCode
                } else {
                    root.status = "Response parsed, but data.users was empty or missing."
                }
            } catch (error) {
                root.status = "JSON syntax error: " + error
            }
        })
    }

    // ------------------------------------------------------------------------
    // FUNCTION 3: Convert one user into a ListModel row.
    // ------------------------------------------------------------------------
    function addUserToModel(firstName, lastName) {
        listModelId.append({
            "userdata": firstName + " " + lastName
        })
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
                    text: "REST API with XMLHttpRequest"
                    color: "#ffffff"
                    font.pixelSize: 26
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "A button calls fetchUsers(): fetchData() sends GET to dummyjson.com/users, JSON.parse() reads the response, and ListModel.append() fills the ListView."
                    color: "#9aa5ce"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }
            }

            Label {
                text: "pure QML · no Qt Network C++"
                color: "#7aa2f7"
                font.pixelSize: 13
                font.bold: true
            }
        }

        // --------------------------------------------------------------------
        // Controls row
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Button {
                id: fetchButton
                Layout.preferredWidth: 210
                text: root.loading ? "Fetching..." : "Fetch Users From API"
                enabled: !root.loading
                onClicked: root.fetchUsers()
            }

            Label {
                Layout.fillWidth: true
                text: root.status
                color: root.lastStatusCode === 200 ? "#9ece6a"
                     : root.lastStatusCode > 0 && !root.loading ? "#f7768e"
                     : "#9aa5ce"
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }

            BusyIndicator {
                running: root.loading
                visible: root.loading
                Layout.preferredWidth: 28
                Layout.preferredHeight: 28
            }
        }

        // --------------------------------------------------------------------
        // API details + user count
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 68
            radius: 12
            color: "#171a24"
            border.color: "#2f3547"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 16

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Label {
                        text: "GET " + root.apiUrl
                        color: "#9ece6a"
                        font.family: "monospace"
                        font.pixelSize: 13
                        font.bold: true
                    }

                    Label {
                        text: "dummyjson.com/users returns JSON: { users: [ { firstName, lastName, ... } ], total, skip, limit }"
                        color: "#9aa5ce"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }

                Label {
                    text: listModelId.count + " rows"
                    color: "#e0af68"
                    font.pixelSize: 14
                    font.bold: true
                }

                Label {
                    text: root.lastStatusCode > 0 ? "HTTP " + root.lastStatusCode : "HTTP —"
                    color: "#c0caf5"
                    font.pixelSize: 13
                }
            }
        }

        // --------------------------------------------------------------------
        // ListView — displays the ListModel rows via delegateId.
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

                // Empty-state hint shown while no rows are loaded.
                ColumnLayout {
                    anchors.centerIn: parent
                    visible: listModelId.count === 0 && !root.loading
                    spacing: 6

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "No users loaded yet"
                        color: "#565f89"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Click “Fetch Users From API” to send the first request."
                        color: "#565f89"
                        font.pixelSize: 13
                    }
                }
            }
        }
    }

    // ------------------------------------------------------------------------
    // DELEGATE — one card per model row. `userdata` is the role appended above.
    // ------------------------------------------------------------------------
    Component {
        id: delegateId

        Rectangle {
            id: rowCard

            required property string userdata
            required property int index

            width: ListView.view ? ListView.view.width : 0
            height: userdataLabel.implicitHeight + 26
            radius: 8
            color: "#252a3a"
            border.color: "#3b4260"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.margins: 13
                spacing: 12

                Label {
                    text: String(rowCard.index + 1).padStart(2, "0")
                    color: "#7aa2f7"
                    font.family: "monospace"
                    font.pixelSize: 13
                    font.bold: true
                }

                Label {
                    id: userdataLabel
                    Layout.fillWidth: true
                    text: rowCard.userdata
                    color: "#ffffff"
                    font.pixelSize: 15
                }

                Label {
                    text: "user"
                    color: "#565f89"
                    font.pixelSize: 12
                }
            }
        }
    }
}
