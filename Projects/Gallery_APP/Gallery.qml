import QtQuick
import QtQuick.Controls
import QtMultimedia 6.5


// root rectangle with a gradient background
// it represents the entire gallery screen, including header, list, and popups
Rectangle {
    id: galleryRoot

    gradient: Gradient {
        GradientStop { position: 0.0; color: "#0f0c29" }
        GradientStop { position: 0.5; color: "#302b63" }
        GradientStop { position: 1.0; color: "#24243e" }
    }

    // ═══════════════════════════════════════════
    // PRODUCT DATA MODEL (it is just container)
    // ═══════════════════════════════════════════
    ListModel {
        id: productModel

        ListElement {
            name: "Mohamed Gamal"
            type: "Landscape"
            availability: false
            imageSource: "qrc:/images/110/gemy.png"
        }
        ListElement {
            name: "Mostafa Mahgoub"
            type: "Seascape"
            availability: true
            imageSource: "qrc:/images/110/mahgub.png"
        }
        ListElement {
            name: "Yousef Elkashef"
            type: "Nature"
            availability: false
            imageSource: "qrc:/images/110/elkashef.jpeg"
        }
        ListElement {
            name: "Abd El-Fatah"
            type: "Urban"
            availability: true
            imageSource: "qrc:/images/110/AbdElfatah.jpeg"
        }
        ListElement {
            name: "Aboelyazed"
            type: "Landscape"
            availability: true
            imageSource: "qrc:/images/110/aboelyazed.png"
        }
        ListElement {
            name: "Ayman"
            type: "Mountain"
            availability: true
            imageSource: "qrc:/images/110/ayman.jpeg"
        }
        ListElement {
            name: "Ehab"
            type: "Nature"
            availability: true
            imageSource: "qrc:/images/110/ehab.jpeg"
        }
        ListElement {
            name: "Mostafa Hesham"
            type: "Night Sky"
            availability: false
            imageSource: "qrc:/images/110/hesham.jpeg"
        }
        ListElement {
            name: "Youhana"
            type: "Night Sky"
            availability: false
            imageSource: "qrc:/images/110/youhana.jpeg"
        }
        ListElement {
            name: "Seif"
            type: "Night Sky"
            availability: false
            imageSource: "qrc:/images/110/Seif.jpeg"
        }
    }

    // ═══════════════════════════════════════════
    // 1.BigRectangle_HEADER
    // ═══════════════════════════════════════════
    Rectangle {
        id: header
        // it will have width equal to the parent (galleryRoot) and a fixed height of 70 pixels
        width: parent.width
        height: 70
        color: "#20ffffff"
        // we will put the header at the top of the parent rectangle
        anchors.top: parent.top

        // 1.Header_Back Button
        // it will be rectangle has text and mouse area when be clicked
        // at the top left corner of the header
        Rectangle {
            id: backBtn
            // we give it a fixed size of 45x45 pixels, with rounded corners (radius: 15)
            width: 45
            height: 45
            radius: 15
            // the color will be responsive to mouse hover: it will be more opaque when hovered, and more transparent when not hovered
            // backMouse is the MouseArea that will detect the hover and click events for the back button
            // the containsMouse property of backMouse will be true when the mouse is hovering over the back button, and false otherwise
            color: backMouse.containsMouse ? "#3b82f6" : "#20ffffff"
            // border color will be fixed to a bright blue, and border width will be 2 pixels
            border.color: "#3b82f6"
            border.width: 2
            // we will put the back button at the left side of the header, with a margin of 20 pixels from the left edge, and vertically centered
            anchors.left: parent.left
            anchors.leftMargin: 20
            // this will make it at the center vertically of the header rectangle, regardless of the header height
            anchors.verticalCenter: parent.verticalCenter

            // this is the animation that will make the color transition smooth when the mouse hovers over the back button.
            // we have only color transition here, but you can also add other properties like scale or border color if you want to make it more dynamic.
            // This means: When color changes, animate it over 200 milliseconds (smooth transition).
            Behavior on color {
                ColorAnimation { duration: 200 }
            }

            // put text inside the back button, which is a left arrow symbol (←)
            Text {
                text: "←"
                font.pixelSize: 24
                font.bold: true
                color: "#ffffff"
                anchors.centerIn: parent
            }

            // mouse area to detect clicks on the back button, it will cover the entire back button rectangle
            MouseArea {
                id: backMouse
                // this will make the mouse area cover the entire back button rectangle, so it will detect clicks anywhere on the back button
                anchors.fill: parent
                // this will enable hover events for the mouse area, so it can detect when the mouse is hovering over the back button (containsMouse will be true) or not (containsMouse will be false)
                hoverEnabled: true
                // this will change the mouse cursor to a pointing hand when hovering over the back button, indicating that it is clickable
                cursorShape: Qt.PointingHandCursor
                // we will connect the onClicked signal of the mouse area to a function that will pop the current page from the stack view, which will navigate back to the previous page (home screen)
                onClicked: {
                    stackView.pop()
                }
            }
        }

        // 2.Header_Title
        Text {
            text: "🖼️ Gallery"
            font.pixelSize: 40
            font.bold: true
            color: "#ffffff"
            // we put it at the center of the header rectangle, both horizontally and vertically
            anchors.centerIn: parent
            anchors.verticalCenter: parent.verticalCenter
        }

        // 3.Header_Item Count
        Rectangle {
            // we give it fixed size of 80x35 pixels, with rounded corners (radius: 17)
            width: 80
            height: 35
            radius: 17
            color: "#20ffffff"
            // we will put it at the right side of the header, with a margin of 20 pixels from the right edge, and vertically centered
            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.verticalCenter: parent.verticalCenter

            Text {
                // we will take the number of items from the productModel, which is the ListModel that contains all the products in the gallery. The count property of the ListModel gives us the number of items in the model.
                text: productModel.count + " items"
                font.pixelSize: 12
                color: "#94a3b8"
                anchors.centerIn: parent
            }
        }
    }

    // ═══════════════════════════════════════════
    // 2.BigRectangel_SCROLL HINT - Left Arrow
    // ═══════════════════════════════════════════
    // its location is independent location of BigRectangel as it will be at z=10 so it will be independent location
    // put it in any location inside the root rectangle, but we will position it later using anchors
    Rectangle {
        id: leftArrow
        // we will give it fixed size of 40x40 pixels, with rounded corners (radius: 20)
        width: 40
        height: 40
        radius: 20
        // it doesn't have hover effect, but it will be semi-transparent to indicate that it is a scroll hint, and not an interactive button (since the actual scrolling will be done by flicking the list view)
        color: "#40ffffff"
        // we will put it at the left side of the parent rectangle, with a margin of 10 pixels from the left edge, and vertically centered with the gallery list view
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.verticalCenter: galleryList.verticalCenter

        // it will be visible only when we can scroll to the left, which means the contentX property of the gallery list view is greater than 0.
        // If contentX is 0, it means we are at the beginning of the list and there is no hidden content on the left side, so we will hide the left arrow.
        // If contentX is greater than 0, it means there is hidden content on the left side that we can scroll to, so we will show the left arrow.
        visible: galleryList.contentX > 0
        // this will make sure the left arrow is always on top of other elements, so it won't be covered by the gallery items when scrolling
        z: 10

        // the text inside the left arrow will be a left arrow symbol (◀), with a font size of 20 pixels and white color, centered in the middle of the left arrow rectangle
        Text {
            text: "◀"
            font.pixelSize: 20
            color: "#ffffff"
            anchors.centerIn: parent
        }

        // mouse area to detect clicks on the left arrow, it will cover the entire left arrow rectangle, and when clicked,
        // it will scroll the gallery list view to the left by decreasing the contentX property of the gallery list view by 200 pixels (you can adjust this value to control how much it scrolls with each click)
        MouseArea {
            anchors.fill: parent
            // move the list view by 200 pixel to the left (back)
            onClicked: {
                // this will scroll the gallery list view to the left by decreasing the contentX property by 200 pixels,
                // but we will also make sure that it doesn't go below 0, which is the minimum scroll position. We can use Math.max to ensure that contentX doesn't go below 0.
                galleryList.contentX = Math.max(galleryList.contentX - 200, 0)
            }
        }
        // this is the animation that will make the right arrow fade in and out smoothly when it appears and disappears based on the scroll position of the gallery list view.
        // When visible changes from false to true, it will fade in, and when it changes from true to false, it will fade out.
        Behavior on visible {
            // this will make the right arrow fade in and out smoothly when it appears and disappears based on the scroll position of the gallery list view. When visible changes from false to true, it will fade in, and when it changes from true to false, it will fade out.
            NumberAnimation { duration: 200 }
        }
    }

    // ═══════════════════════════════════════════
    // 3.BigRectangel_SCROLL HINT - Right Arrow
    // ═══════════════════════════════════════════
    Rectangle {
        id: rightArrow
        // we will give it fixed size of 40x40 pixels, with rounded corners (radius: 20)
        width: 40
        height: 40
        radius: 20
        // it doesn't have hover effect, but it will be semi-transparent to indicate that it is a scroll hint, and not an interactive button (since the actual scrolling will be done by flicking the list view)
        color: "#40ffffff"
        // we will put it at the right side of the parent rectangle, with a margin of 10 pixels from the right edge, and vertically centered with the gallery list view
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: galleryList.verticalCenter
        //we will control its visibility based on the contentX property of the gallery list view. The contentX property gives us the current horizontal scroll position of the list view. If contentX is greater than 0,
        //it means we can scroll to the left, so we will show the left arrow. If contentX is less than (contentWidth - width), it means we can scroll to the right,
        //so we will show the right arrow. Otherwise, if we are at the beginning or end of the list, we will hide the respective arrow.

        // chatgpt's note:
        // contentX → current horizontal scroll position of the list.
        // contentWidth → total width of all content/items inside the list.
        // width → visible width of the ListView (the area shown on screen).
        // ➡️ There is still hidden content on the right side.
        visible: galleryList.contentX < (galleryList.contentWidth - galleryList.width)

        // this will make sure the right arrow is always on top of other elements, so it won't be covered by the gallery items when scrolling
        // z is a property that controls the layer order of items.
        // ➡️ Items with higher z values appear in front, and items with lower z values appear behind.
        z: 10

        // text that will be printed inside the right arrow will be a right arrow symbol (▶), with a font size of 20 pixels and white color, centered in the middle of the right arrow rectangle
        Text {
            text: "▶"
            font.pixelSize: 20
            color: "#ffffff"
            anchors.centerIn: parent
        }

        // mouse area to detect clicks on the right arrow, it will cover the entire right arrow rectangle, and when clicked,
        MouseArea {
            // fill rectangle of the right button to be mouse clickable
            anchors.fill: parent
            // move the list view by 200 pixel to the right (up)
            onClicked: {
                // this will scroll the gallery list view to the right by increasing the contentX property by 200 pixels,
                // but we will also make sure that it doesn't go beyond the maximum scroll position, which is (contentWidth - width).
                // We can use Math.min to ensure that contentX doesn't go beyond (contentWidth - width).
                galleryList.contentX = Math.min(galleryList.contentX + 200, galleryList.contentWidth - galleryList.width)
            }
        }

        // this is the animation that will make the right arrow fade in and out smoothly when it appears and disappears based on the scroll position of the gallery list view.
        // When visible changes from false to true, it will fade in, and when it changes from true to false, it will fade out.
        Behavior on visible {
            // this will make the right arrow fade in and out smoothly when it appears and disappears based on the scroll position of the gallery list view. When visible changes from false to true, it will fade in, and when it changes from true to false, it will fade out.
            NumberAnimation { duration: 200 }
        }
    }

    // ═══════════════════════════════════════════
    // 4.BigRectangel_HORIZONTAL LIST VIEW
    // ═══════════════════════════════════════════
    ListView {
        id: galleryList
        // put the galleryList at the bottom of the header (the top of galleryList is at the bottom of header )with a margin of 30 pixels
        anchors.top: header.bottom
        anchors.topMargin: 30
        // put the galleryList at the top of the scroll indicator (the bottom of galleryList is at the top of scrollIndicator) with a margin of 20 pixels,
        anchors.bottom: scrollIndicator.top
        anchors.bottomMargin: 20
        // make the galleryList stretch horizontally to fill the parent, with margins of 20 pixels on each side
        // from left and right
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 20
        anchors.rightMargin: 20
        // important note
        // so we don't need to set the width and height of the galleryList, because it will be determined by the anchors we set (top, bottom, left, right) which will make it stretch to fill the available space between the header and the scroll indicator, and between the left and right margins.

        // HORIZONTAL ORIENTATION
        // this will make it scrollable from left to right and opposite (not up ,down)
        orientation: ListView.Horizontal
        // spacing between each element in the list view
        spacing: 20

        // it will act on the list model
        model: productModel
        // hide item that is outside the visible area of the list view, so it will improve performance when we have a large number of items in the list.
        // Only the items that are currently visible on the screen will be rendered, and the ones that are outside the viewport will be hidden until they come into view when scrolling.
        clip: true

        // Smooth scrolling
        // How fast scrolling slows down
        flickDeceleration: 1500
        // Max scroll speed
        maximumFlickVelocity: 2500
        // this will prevent the list from bouncing back when you scroll beyond the start or end of the list. Instead,
        // it will stop at the bounds and not allow any further scrolling in that direction.
        // i will comment it as it has beutiful bouncing effect when you scroll beyond the bounds, but if you want to have a more strict scrolling behavior without bouncing, you can uncomment this line.
        // boundsBehavior: Flickable.StopAtBounds

        // Scroll snapping (optional)
        // if you scroll a little, it will automatically adjust so that the nearest item aligns perfectly at the start of the view.
        // This creates a nice snapping effect when scrolling through the gallery, making it easier to focus on one item at a time.
        // i will also comment it as it may not be suitable for all users, especially if they prefer a more free-form scrolling experience. You can uncomment this line to enable scroll snapping if you like the effect.
        // snapMode: ListView.SnapToItem

        // ═══════════════════════════════════════════
        // DELEGATE - Each Gallery Item
        // ═══════════════════════════════════════════
        // it represents the visual representation of each item in the list view, and it will be repeated for each element in the productModel.
        // The model provides the data for each item, and the delegate defines how that data is displayed.
        delegate: Item {
            // width and height for each item in the list view
            // the width of each item will be 60% of the visible width of the list view
            // the height of each item will be equal to the height of the list view, so it will fill the vertical space of the list view.
            width: galleryList.width * 0.6 // each item will take 60% of the visible width of the list view, so you can see part of the next item on the right as a hint that there are more items to scroll to.
            height: galleryList.height

            // this is the main cart for each card that will contain the image and the text,
            // and it will have a hover effect when the mouse is over it. It will be centered within the delegate item,
            // with a margin of 20 pixels from the top and bottom edges of the delegate item.
            Rectangle {
                id: imageCard
                // each card will have a width that is slightly smaller than the delegate width (to create some padding on the sides) and a height that is slightly smaller than the delegate height (to create some padding on the top and bottom).
                width: parent.width - 40
                height: parent.height - 30
                // put it at the center of the delegate item, with a margin of 20 pixels from the top and bottom edges of the delegate item.
                anchors.centerIn: parent
                // rounded corners with a radius of 25 pixels, and a semi-transparent background color that will change when hovered.
                radius: 25
                // fixed background color that is semi-transparent
                color: "#20ffffff"
                // we will make transitions at the border color and width when hovered, to create a nice hover effect that highlights the card with a bright blue border when the mouse is over it, and returns to a more subtle border when the mouse is not hovering.
                border.color: cardMouse.containsMouse ? "#3b82f6" : "#40ffffff"
                border.width: cardMouse.containsMouse ? 2 : 1
                // also the scale of the card will slightly increase when hovered to create a subtle zoom effect that makes the card feel more interactive and responsive to the user's mouse movements. When the mouse is hovering over the card, it will scale up to 1.03 (3% larger), and when the mouse is not hovering, it will return to its normal size (scale of 1.0).
                scale: cardMouse.containsMouse ? 1.03 : 1.0


                // Hover animation
                // this will make the hover effect smooth and visually appealing by animating the changes in scale and border color when the mouse hovers over the card.
                // The scale will transition over 150 milliseconds, creating a subtle zoom effect, while the border color will transition over 200 milliseconds, creating a smooth color change effect.
                Behavior on scale {
                    NumberAnimation { duration: 150 }
                }
                Behavior on border.color {
                    ColorAnimation { duration: 200 }
                }

                // from here we will put the elements at the card of each item in the listview
                // which will include the image of the product, the name of the product, the type of the product, and a badge that indicates whether the product is available or not.
                Column {
                    // fill the entire area of the card, with margins of 15 pixels on all sides, and spacing of 12 pixels between each element in the column (image, name, type).
                    anchors.fill: parent
                    anchors.margins: 15
                    spacing: 12

                    // 1.delegate_Image Container
                    Rectangle {
                        // the image container will take the full width of the card and a fixed height of 80% of the card height, with rounded corners and a semi-transparent background color that will help the image stand out. It will also have clip set to true to ensure that the image is contained within the rounded corners of the container.
                        width: parent.width
                        height: parent.height * 0.8
                        radius: 20
                        color: "#30ffffff"
                        // clip the image to the rounded corners of the container, so it will not overflow outside the container and will maintain a clean and polished look for each product card.
                        clip: true
                        //1.Image Container_productImage
                        Image {
                            id: productImage
                            // take all the Rectangle area of the image container, with margins of 5 pixels to create some padding between the image and the edges of the container. This will help the image fit nicely within the container and prevent it from being too close to the edges, which can improve the overall aesthetics of the product card.
                            anchors.fill: parent
                            anchors.margins: 5
                            // this will load the image for each product from the URL specified in the imageSource property of the model. The imageSource property is defined in each ListElement of the productModel, and it provides the URL of the image to be displayed for that product. By setting the source of the Image element to model.imageSource, we ensure that each product card displays the correct image corresponding to its data in the model.
                            source: model.imageSource
                            // save the aspect ratio of the image and crop it if necessary to fill the entire area of the container without distortion. This means that the image will be scaled to fill the container while maintaining its original aspect ratio, and if the aspect ratio of the image does not match the aspect ratio of the container, it will be cropped to fit without stretching or squishing the image.
                            fillMode: Image.PreserveAspectFit
                            // this will improve the performance of loading images from URLs by allowing them to load asynchronously without blocking the UI, and it will also enable antialiasing to make the images look smoother and less pixelated, especially when they are scaled or resized within the product cards.
                            asynchronous: true
                            // this will enable antialiasing for the images, which will make them look smoother and less pixelated, especially when they are scaled or resized within the product cards.
                            // Antialiasing helps to reduce jagged edges and improve the overall visual quality of the images in the gallery.
                            antialiasing: true

                            // Loading placeholder
                            // this will be put incase the image is still loading or if there is an error in loading the image. It will be a semi-transparent overlay with an emoji icon to indicate that the image is not yet available, and it will be visible only when the image status is not ready (either loading or error).
                            Rectangle {
                                anchors.fill: parent
                                color: "#40ffffff"
                                visible: productImage.status !== Image.Ready
                                radius: 15

                                Text {
                                    text: "🖼️"
                                    font.pixelSize: 50
                                    anchors.centerIn: parent
                                    opacity: 0.5
                                }

                                // Loading animation
                                // this will create a simple pulsing animation on the opacity of the loading placeholder to indicate that the image is in the process of loading.
                                // The animation will loop indefinitely as long as the image status is not ready (loading or error), creating a dynamic visual effect that gives feedback to the user while they wait for the image to load.
                                SequentialAnimation on opacity {
                                    loops: Animation.Infinite
                                    running: productImage.status === Image.Loading
                                    NumberAnimation { to: 0.5; duration: 500 }
                                    NumberAnimation { to: 1.0; duration: 500 }
                                }
                            }
                        }
                        // 2.delegate_Image_badge circle
                        // Availability Badge
                        // this will be a small circle at the top right corner of the image container that indicates whether the product is available or not.
                        // The color of the badge will be green if the product is available (model.availability is true) and red if it is unavailable (model.availability is false). The badge will also have a white border to make it stand out against the image, a
                        // and it will be positioned with margins of 12 pixels from the top and right edges of the image container.
                        Rectangle {
                            // the badge will be a small circle with a fixed size of 24x24 pixels, and a radius of 12 pixels to make it perfectly round.
                            // at the top
                            anchors.top: parent.top
                            // at the right
                            anchors.right: parent.right
                            // 12 pixel margins
                            anchors.margins: 12
                            width: 24
                            height: 24
                            radius: 12
                            // the color of the badge will be green if the product is available (model.availability is true) and red if it is unavailable (model.availability is false). The badge will also have a white border to make it stand out against the image, and it will be positioned with margins of 12 pixels from the top and right edges of the image container.
                            color: model.availability ? "#22c55e" : "#ef4444"
                            // white border to make the badge stand out against the image, with a width of 2 pixels.
                            border.color: "#ffffff"
                            border.width: 2
                        }
                    }

                    // 2.delegate_Product Name
                    Text {
                        text: model.name
                        font.pixelSize: parent.height * 0.07 // the font size will be 7% of the card height, so it will scale proportionally with the card size and maintain a good visual hierarchy between the image and the text.
                        font.bold: true
                        color: "#ffffff"
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                    }

                    // // 3.delegate_Product Type
                    // Text {
                    //     text: model.type
                    //     font.pixelSize: parent.height * 0.05 // the font size will be 5% of the card height, so it will be smaller than the product name but still readable and visually balanced within the card.
                    //     color: "#94a3b8"
                    //     width: parent.width
                    //     horizontalAlignment: Text.AlignHCenter
                    // }
                }

                MouseArea {
                    id: cardMouse
                    anchors.fill: parent
                    // we enable that the mouse area can detect hover events, so it can change the appearance of the card when the mouse is hovering over it (containsMouse will be true) or not (containsMouse will be false).
                    hoverEnabled: true
                    // this will change the mouse cursor to a pointing hand when hovering over the card, indicating that it is clickable and can be interacted with.
                    cursorShape: Qt.PointingHandCursor
                    // it will open a detail popup when the card is clicked, and it will pass the relevant information about the product (name, color, type, availability, and image) to the popup so that it can display the details of the selected product. The onClicked signal of the MouseArea will be connected to a function that sets the properties of the detailPopup with the corresponding values from the model for the clicked item, and then opens the popup to show the product details to the user.
                    onClicked: {
                        detailPopup.productName = model.name
                        // detailPopup.productColor = model.color
                        detailPopup.productType = model.type
                        detailPopup.productAvailability = model.availability
                        detailPopup.productImage = model.imageSource
                        detailPopup.open()
                    }
                }
            }
        }
    }

    // ═══════════════════════════════════════════
    // 5.BigRectangel_HORIZONTAL SCROLL INDICATOR
    // ═══════════════════════════════════════════
    Rectangle {
        id: scrollIndicator
        // it has a fixed height of 6 pixels, and a width that is slightly smaller than the parent width (to create some padding on the sides). It will be positioned at the bottom of the parent rectangle, with a margin of 30 pixels from the bottom edge, and it will be horizontally centered.
        width: parent.width - 80
        height: 6
        radius: 3
        color: "#20ffffff"
        // we will put it at the bottom of the parent rectangle, with a margin of 30 pixels from the bottom edge, and it will be horizontally centered.
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 30
        // it will be horizontally centered within the parent rectangle, so it will always be in the middle regardless of the parent width.
        anchors.horizontalCenter: parent.horizontalCenter

        // we will simulate the scroll thumb of the scroll indicator using another rectangle that will represent the current scroll position of the gallery list view.
        // The width of the scroll thumb will be proportional to the visible area of the gallery list view compared to the total content width,
        // and its horizontal position (x) will be calculated based on the current scroll position (contentX) of the gallery list view relative to its total scrollable width (contentWidth - width).
        // This way, as you scroll through the gallery, the scroll thumb will move accordingly to indicate your current position within the total content.
        Rectangle {
            id: scrollThumb
            height: parent.height
            radius: 3
            color: "#3b82f6"
            width: Math.max(50, parent.width * (galleryList.width / galleryList.contentWidth))
            x: galleryList.contentWidth > galleryList.width
                ? (parent.width - width) * (galleryList.contentX / (galleryList.contentWidth - galleryList.width))
                : 0
            Behavior on x {
                NumberAnimation { duration: 100 }
            }
        }
    }

    // ═══════════════════════════════════════════
    // 6.BigRectangel_SWIPE HINT TEXT
    // ═══════════════════════════════════════════
    Text {
        text: "← Swipe to explore →"
        font.pixelSize: 14
        color: "#64748b"
        // we will put it at the end of the header (the top of the text is at the bottom of header) with a margin of 10 pixels, and at the top of the scroll indicator (the bottom of the text is at the top of scrollIndicator) with a margin of 10 pixels, and it will be horizontally centered.
        anchors.bottom: scrollIndicator.top
        anchors.bottomMargin: 10
        // at the middle horizontally
        anchors.horizontalCenter: parent.horizontalCenter

        // Fade out after 3 seconds
        opacity: 1

        // it will appear 3 seconds and then dissappear gradually with a fading animation that transitions the opacity from 1 to 0 over 500 milliseconds, creating a smooth and visually appealing effect as the swipe hint text fades away after being displayed for a short duration.
        Timer {
            interval: 3000
            running: true
            onTriggered: parent.opacity = 0
        }

        // this is the animation that will make the swipe hint text fade out smoothly when it disappears after 3 seconds. When the opacity changes from 1 to 0, it will transition smoothly over 500 milliseconds, creating a nice fading effect for the swipe hint text.
        Behavior on opacity {
            NumberAnimation { duration: 500 }
        }
    }


    // ═══════════════════════════════════════════
    // PRODUCT DETAIL POPUP
    // ═══════════════════════════════════════════
    Popup {
        id: detailPopup
        // put the popup at the center of the parent rectangle, with a fixed width of 350 pixels and a height of 450 pixels.
        // The popup will be modal, meaning it will block interaction with the underlying content until it is closed, and it will gain focus when opened.
        // The close policy will allow the popup to be closed when the user presses the Escape key or clicks outside the popup area.
        anchors.centerIn: parent
        // fiexed size
        width: parent.width * 0.8
        height: parent.height * 0.6

        // this will make the popup modal, meaning it will block interaction with the underlying content until it is closed, and it will gain focus when opened.
        // The close policy will allow the popup to be closed when the user presses the Escape key or clicks outside the popup area.
        modal: true
        // this will make the popup gain focus when it is opened, allowing it to receive keyboard events and ensuring that it is the active element for user interaction while it is visible. This is important for accessibility and usability, as it ensures that users can interact with the popup using the keyboard and that it behaves as expected when opened.
        focus: true
        // this will allow the popup to be closed when the user presses the Escape key or clicks outside the popup area, providing a convenient way for users to dismiss the popup without needing to interact with specific close buttons within the popup itself. This enhances the user experience by allowing for quick and intuitive closing of the popup.
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        property string productName: ""
        property string productColor: ""
        property string productType: ""
        property bool productAvailability: false
        property string productImage: ""

        // this will define the animations for when the popup enters and exits the view. The enter transition will animate the opacity from 0 to 1 and the scale from 0.9 to 1 over 200 milliseconds, creating a smooth fade-in and zoom effect when the popup appears. The exit transition will animate the opacity from 1 to 0 and the scale from 1 to 0.9 over 150 milliseconds, creating a smooth fade-out and zoom-out effect when the popup is closed.
        enter: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
            NumberAnimation { property: "scale"; from: 0.9; to: 1; duration: 200 }
        }

        // this will define the animations for when the popup enters and exits the view. The enter transition will animate the opacity from 0 to 1 and the scale from 0.9 to 1 over 200 milliseconds, creating a smooth fade-in and zoom effect when the popup appears. The exit transition will animate the opacity from 1 to 0 and the scale from 1 to 0.9 over 150 milliseconds, creating a smooth fade-out and zoom-out effect when the popup is closed.
        exit: Transition {
            NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 150 }
            NumberAnimation { property: "scale"; from: 1; to: 0.9; duration: 150 }
        }

        // the background of the popup will be a rounded rectangle with a dark color and a bright blue border, creating a visually appealing and modern look for the product detail popup. The rounded corners will give it a softer appearance, while the contrasting colors will help it stand out against the underlying content when it is displayed.
        background: Rectangle {
            radius: 25
            color: "#1a1a2e"
            border.color: "#3b82f6"
            border.width: 2
        }

        // the content of the popup will be organized in a column layout that fills the entire area of the popup, with margins of 20 pixels on all sides and spacing of 15 pixels between each element. This layout will allow us to neatly arrange the product image, name, type, availability badge, and close button within the popup in a visually appealing and easy-to-read manner.
        contentItem: Column {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15

            // 1.popup_Close Button
            Rectangle {
                width: 35
                height: 35
                radius: 17
                color: closeMouse.containsMouse ? "#ef4444" : "#20ffffff"
                anchors.right: parent.right

                Behavior on color {
                    ColorAnimation { duration: 200 }
                }

                Text {
                    text: "✕"
                    font.pixelSize: 18
                    font.bold: true
                    color: "#ffffff"
                    anchors.centerIn: parent
                }

                MouseArea {
                    id: closeMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: detailPopup.close()
                }
            }

            // 2.popup_Product Image
            Rectangle {
                width: parent.width
                height: parent.height * 0.5
                radius: 20
                color: "#20ffffff"
                clip: true

                Image {
                    anchors.fill: parent
                    anchors.margins: 10
                    source: detailPopup.productImage
                    fillMode: Image.PreserveAspectFit
                    antialiasing: true
                }
            }

            // 3.popup_Product Name
            Text {
                text: detailPopup.productName
                font.pixelSize: parent.height * 0.08
                font.bold: true
                color: "#ffffff"
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
            }

            // 4.popup_Divider
            Rectangle {
                width: 150
                height: 2
                radius: 1
                color: "#3b82f6"
                anchors.horizontalCenter: parent.horizontalCenter
            }

            // // 5.popup_Details
            // Row {
            //     anchors.horizontalCenter: parent.horizontalCenter
            //     spacing: 30

            //     // Color
            //     Column {
            //         spacing: 5
            //         Text {
            //             text: "🎨 Color"
            //             font.pixelSize: 12
            //             color: "#64748b"
            //             anchors.horizontalCenter: parent.horizontalCenter
            //         }
            //         Text {
            //             text: detailPopup.productColor
            //             font.pixelSize: 14
            //             font.bold: true
            //             color: "#ffffff"
            //             anchors.horizontalCenter: parent.horizontalCenter
            //         }
            //     }

            //     // Type
            //     Column {
            //         spacing: 5
            //         Text {
            //             text: "📁 Type"
            //             font.pixelSize: 12
            //             color: "#64748b"
            //             anchors.horizontalCenter: parent.horizontalCenter
            //         }
            //         Text {
            //             text: detailPopup.productType
            //             font.pixelSize: 14
            //             font.bold: true
            //             color: "#ffffff"
            //             anchors.horizontalCenter: parent.horizontalCenter
            //         }
            //     }
            // }

            // 6.popup_Availability Badge
            Rectangle {
                width: 150
                height: 40
                radius: 20
                color: detailPopup.productAvailability ? "#22c55e" : "#ef4444"
                anchors.horizontalCenter: parent.horizontalCenter

                Row {
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        text: detailPopup.productAvailability ? "✓" : "✕"
                        font.pixelSize: 16
                        font.bold: true
                        color: "#ffffff"
                    }

                    Text {
                        text: detailPopup.productAvailability ? "Available" : "Unavailable"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#ffffff"
                    }
                }
            }
        }
    }

    // ═══════════════════════════════════════════
    // OVERLAY WHEN POPUP IS OPEN
    // ═══════════════════════════════════════════
    // this rectangle will act as a semi-transparent dark overlay that covers the entire parent area when the detail popup is visible,
    // creating a dimming effect on the background content to draw attention to the popup and enhance the visual focus on the product details being displayed. The overlay will only be visible when the detailPopup is open, and it will provide a nice visual separation between the popup and the underlying gallery content.
    Rectangle {
        anchors.fill: parent
        color: "#80000000"
        visible: detailPopup.visible
    }

    // ═══════════════════════════════════════════
    // 7.BigRectangel_Auto - AutoScroll
    // ═══════════════════════════════════════════
    Rectangle {
        id: autoScrollButton
        // we will give it fixed size of 40x40 pixels, with rounded corners (radius: 20)
        width: 40
        height: 40
        radius: 20
        // it doesn't have hover effect, but it will be semi-transparent to indicate that it is a scroll hint, and not an interactive button (since the actual scrolling will be done by flicking the list view)
        color: "#40ffffff"
        // we will put it at the right side of the parent rectangle, with a margin of 10 pixels from the right edge, and vertically centered with the gallery list view
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 10
        anchors.horizontalCenter: galleryList.horizontalCenter
        //we will control its visibility based on the contentX property of the gallery list view. The contentX property gives us the current horizontal scroll position of the list view. If contentX is greater than 0,
        //it means we can scroll to the left, so we will show the left arrow. If contentX is less than (contentWidth - width), it means we can scroll to the right,
        //so we will show the right arrow. Otherwise, if we are at the beginning or end of the list, we will hide the respective arrow.

        // chatgpt's note:
        // contentX → current horizontal scroll position of the list.
        // contentWidth → total width of all content/items inside the list.
        // width → visible width of the ListView (the area shown on screen).
        // ➡️ There is still hidden content on the right side.
        // visible: galleryList.contentX < (galleryList.contentWidth - galleryList.width)

        // this will make sure the right arrow is always on top of other elements, so it won't be covered by the gallery items when scrolling
        // z is a property that controls the layer order of items.
        // ➡️ Items with higher z values appear in front, and items with lower z values appear behind.
        z: 10

        property bool autoScrollingBool: false

        // text that will be printed inside the right arrow will be a right arrow symbol (▶), with a font size of 20 pixels and white color, centered in the middle of the right arrow rectangle
        Text {
            id: autoScrollBtnId
            text: "▶"
            font.pixelSize: 20
            color: autoScrollMouse.containsMouse ? "#3b82f6" : "#ffffff"
            anchors.centerIn: parent

        }
        Behavior on color {
            ColorAnimation { duration: 200 }
        }

        Timer {
            id: autoScrollTimer
            interval: 2600
            running: false
            repeat: true
            onTriggered: {
                galleryList.contentX = Math.min(galleryList.contentX + galleryList.width*0.7 , galleryList.contentWidth - galleryList.width)
            }
        }

        // mouse area to detect clicks on the right arrow, it will cover the entire right arrow rectangle, and when clicked,
        MouseArea {
            id: autoScrollMouse
            // fill rectangle of the right button to be mouse clickable
            anchors.fill: parent
            // move the list view by 200 pixel to the right (up)
            onClicked: {
                // this will scroll the gallery list view to the right by increasing the contentX property by 200 pixels,
                // but we will also make sure that it doesn't go beyond the maximum scroll position, which is (contentWidth - width).
                // We can use Math.min to ensure that contentX doesn't go beyond (contentWidth - width).
                // galleryList.contentX = Math.min(galleryList.contentX + 200, galleryList.contentWidth - galleryList.width)
                if(!autoScrollButton.autoScrollingBool){
                    autoScrollButton.autoScrollingBool = true
                    galleryList.contentX =
                    autoScrollTimer.running=true
                    splashMusic.play()
                    autoScrollBtnId.text= "⏸"
                }else{
                    autoScrollButton.autoScrollingBool = false
                    splashMusic.stop()
                    autoScrollTimer.running=false
                    autoScrollBtnId.text= "▶"
                }
            }
        }

        // this is the animation that will make the right arrow fade in and out smoothly when it appears and disappears based on the scroll position of the gallery list view.
        // When visible changes from false to true, it will fade in, and when it changes from true to false, it will fade out.
        Behavior on visible {
            // this will make the right arrow fade in and out smoothly when it appears and disappears based on the scroll position of the gallery list view. When visible changes from false to true, it will fade in, and when it changes from true to false, it will fade out.
            NumberAnimation { duration: 200 }
        }
    }

    // ═══════════════════════════════════════════
    // AUDIO PLAYER
    // ═══════════════════════════════════════════
    MediaPlayer {
        id: splashMusic
        source: "qrc:/sounds/gallery.mp3"
        audioOutput: audioOutput
    }

    AudioOutput {
        id: audioOutput
        volume: 0.8    // 0.0 to 1.0
    }
    // // Start music when component is ready
    // Component.onCompleted: {
    //     splashMusic.play()
    // }
}
