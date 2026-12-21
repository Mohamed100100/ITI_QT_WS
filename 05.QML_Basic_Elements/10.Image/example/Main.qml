// ============================================================================
// 05.QML_Basic_Elements / 10.Image / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Image — loading images in QML, the 3 ways.
// Goal  : show the same bitmap loaded from:
//           1. the working directory  ("file:images/bmwImg.jpg")
//           2. a Qt resource (.qrc)   ("qrc:/images/bmwImg.jpg")
//           3. an absolute file path  ("file:///...")   ← edit to a real file
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt) — the .qrc file
//         embeds images/bmwImg.jpg so way 2 works out of the box — or run:
//           qml Main.qml
//         (with plain `qml`, the qrc resources are not embedded; way 2 then
//          logs "Resource image not found" unless built via CMake.)
// ============================================================================

// Brings Window, Rectangle, Row, Column, Image, Text into scope.
import QtQuick

// Root OS window of the example.
Window {
    width: 860
    height: 480
    visible: true
    title: qsTr("05.10 — Loading Images (3 ways)")

    // Dark background for the whole window.
    Rectangle {
        anchors.fill: parent
        color: "#181a20"
    }

    // Row lays the three image columns out horizontally, centered in the window.
    Row {
        anchors.centerIn: parent
        spacing: 24

        // ====================================================================
        // WAY 1 — WORKING DIRECTORY (relative path)
        // `file:` + relative path is looked up on the local filesystem relative
        // to the application's current working directory.
        // ====================================================================
        Column {
            spacing: 8

            Image {
                width: 250
                height: 170

                // PreserveAspectCrop keeps the aspect ratio and fills the
                // 250x170 box, cropping any overflow.
                fillMode: Image.PreserveAspectCrop

                // Path relative to the working directory (where the app runs).
                // With `qml Main.qml` launched in this folder it resolves to
                // this folder's images/bmwImg.jpg.
                source: "file:images/bmwImg.jpg"

                // status becomes Image.Error if the file cannot be loaded.
                onStatusChanged: if (status === Image.Error)
                    console.warn("Working-directory image not found:", source)
            }

            // Caption under the image.
            Text {
                width: 250
                wrapMode: Text.WordWrap
                color: "white"
                font.pixelSize: 13
                text: "1. Working directory\nsource: \"file:images/bmwImg.jpg\""
            }
        }

        // ====================================================================
        // WAY 2 — QT RESOURCE FILE (.qrc)
        // images/bmwImg.jpg is listed in resources.qrc and compiled into the
        // binary by rcc. The URL starts with the qrc scheme (or `:/`).
        // Works from any working directory because the bytes are in the app.
        // ====================================================================
        Column {
            spacing: 8

            Image {
                width: 250
                height: 170
                fillMode: Image.PreserveAspectCrop

                // Resource URL: qrc:/<prefix>/<path in qrc>
                // Equivalent shorthand: ":/images/bmwImg.jpg"
                source: "qrc:/images/bmwImg.jpg"

                onStatusChanged: if (status === Image.Error)
                    console.warn("Resource image not found:", source)
            }

            Text {
                width: 250
                wrapMode: Text.WordWrap
                color: "white"
                font.pixelSize: 13
                text: "2. Qt resource (.qrc)\nsource: \"qrc:/images/bmwImg.jpg\""
            }
        }

        // ====================================================================
        // WAY 3 — ABSOLUTE FILE PATH
        // `file:///` followed by the absolute path. This is machine-specific:
        // replace the placeholder path with an image that exists on your
        // machine (Linux/macOS: file:///home/you/pic.png;
        // Windows: file:///C:/Users/you/pic.png).
        // ====================================================================
        Column {
            spacing: 8

            // Placeholder frame shown behind the image (also visible when the
            // absolute path does not exist on this machine).
            Rectangle {
                width: 250
                height: 170
                color: "#2a2f3a"
                radius: 6

                Image {
                    id: imgAbsolute
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectCrop

                    // EDIT THIS PATH to a real image on your system.
                    source: "file:///home/anas/Downloads/kia.webp"

                    onStatusChanged: if (status === Image.Error)
                        console.warn("Absolute-path image not found:", source)
                }

                // Helpful placeholder text while the image is not loaded
                // (status is Image.Null / Image.Loading / Image.Error).
                Text {
                    anchors.centerIn: parent
                    visible: imgAbsolute.status !== Image.Ready
                    horizontalAlignment: Text.AlignHCenter
                    color: "#9aa5ce"
                    text: "image not found\nedit the path in Main.qml"
                }
            }

            Text {
                width: 250
                wrapMode: Text.WordWrap
                color: "white"
                font.pixelSize: 13
                text: "3. Absolute file path (edit it)\nsource: \"file:///absolute/path/kia.webp\""
            }
        }
    }
}
