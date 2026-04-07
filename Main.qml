import QtQuick
import QtQuick.Window

Window {
    id: root
    width: 1280
    height: 800
    visible: true
    visibility: Window.Maximized
    title: qsTr("Ultrasound")
    color: "#1a1a2e"

    property bool fullscreen: false
    property bool leftPanelOpen: true
    property real leftPanelWidth: root.width * 0.14
    property string currentPage: ""  // "" = normal view, "patientInfo" = patient form

    // Top control panel
    TopControlPanel {
        id: topPanel
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: parent.height * 0.12
        fullscreen: root.fullscreen
        onFullscreenToggled: root.fullscreen = !root.fullscreen
        onNavigateTo: function(page) { root.currentPage = page }
        z: 100
    }

    // Bottom control panel
    Rectangle {
        id: bottomPanel
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.fullscreen || root.currentPage !== "" ? 0 : parent.height * 0.12
        visible: !root.fullscreen && root.currentPage === ""
        color: "#1E1F21"
        border.color: "#0f3460"
        border.width: 1

        Text {
            anchors.centerIn: parent
            text: "Bottom Controls"
            color: "#e0e0e0"
            font.pixelSize: 14
        }
    }

    // Left control panel with slide animation
    LeftControlPanel {
        id: leftPanel
        anchors.top: topPanel.bottom
        anchors.bottom: bottomPanel.top
        x: root.fullscreen || root.currentPage !== "" ? -width : (root.leftPanelOpen ? 0 : -width)
        width: root.leftPanelWidth
        visible: (!root.fullscreen && root.currentPage === "") || x > -width
        clip: true

        Behavior on x {
            id: leftPanelXBehavior
            enabled: true
            NumberAnimation { duration: 250; easing.type: Easing.InOutQuad }
        }
    }

    // Left panel handle
    Rectangle {
        id: leftHandle
        visible: !root.fullscreen && root.currentPage === ""
        anchors.top: topPanel.bottom
        anchors.bottom: bottomPanel.top
        x: leftPanel.x + leftPanel.width
        width: 12
        color: handleMouseArea.containsMouse ? "#2a4a7f" : "#0f3460"
        z: 10

        Rectangle {
            anchors.centerIn: parent
            width: 3
            height: 30
            radius: 1.5
            color: "#a0a0a0"
        }

        MouseArea {
            id: handleMouseArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.SplitHCursor
            property real dragStartX: 0
            property real panelStartX: 0
            property real lastX: 0

            onPressed: function(mouse) {
                leftPanelXBehavior.enabled = false
                dragStartX = mapToItem(imageArea, mouse.x, 0).x
                lastX = dragStartX
                panelStartX = leftPanel.x
            }

            onPositionChanged: function(mouse) {
                if (!pressed) return
                var globalX = mapToItem(imageArea, mouse.x, 0).x
                lastX = globalX
                var delta = globalX - dragStartX
                var newX = panelStartX + delta
                // Clamp between fully hidden and fully open
                leftPanel.x = Math.max(-root.leftPanelWidth, Math.min(0, newX))
            }

            onReleased: {
                leftPanelXBehavior.enabled = true
                // Use drag direction: if dragged left, close; if dragged right, open
                var dragDelta = lastX - dragStartX
                var shouldOpen
                if (Math.abs(dragDelta) > 15) {
                    // Meaningful swipe — use direction
                    shouldOpen = dragDelta > 0
                } else {
                    // Tiny drag — toggle based on current state
                    shouldOpen = !root.leftPanelOpen
                }
                // Force the binding to re-evaluate by toggling if needed
                if (shouldOpen === root.leftPanelOpen) {
                    leftPanel.x = shouldOpen ? 0 : -root.leftPanelWidth
                }
                root.leftPanelOpen = shouldOpen
            }
        }
    }

    // Right control panel
    Rectangle {
        id: rightPanel
        anchors.top: topPanel.bottom
        anchors.bottom: bottomPanel.top
        anchors.right: parent.right
        width: root.fullscreen || root.currentPage !== "" ? 0 : parent.width * 0.14
        visible: !root.fullscreen && root.currentPage === ""
        color: "#1E1F21"
        border.color: "#0f3460"
        border.width: 1

        Text {
            anchors.centerIn: parent
            text: "Right Controls"
            color: "#e0e0e0"
            font.pixelSize: 14
            rotation: 90
        }
    }

    // Center ultrasound image area
    Rectangle {
        id: imageArea
        anchors.top: topPanel.bottom
        anchors.bottom: bottomPanel.top
        anchors.left: leftHandle.right
        anchors.right: rightPanel.left
        color: "#000000"
        visible: root.currentPage === ""
        clip: true

        property real zoomScale: 1.0
        property real panX: 0
        property real panY: 0
        property real minZoom: 1.0
        property real maxZoom: 5.0

        function resetZoom() {
            zoomScale = 1.0
            panX = 0
            panY = 0
        }

        function clampPan() {
            if (zoomScale <= 1.0) {
                panX = 0
                panY = 0
                return
            }
            var maxPanX = ultrasoundImage.width * (zoomScale - 1) / 2
            var maxPanY = ultrasoundImage.height * (zoomScale - 1) / 2
            panX = Math.max(-maxPanX, Math.min(maxPanX, panX))
            panY = Math.max(-maxPanY, Math.min(maxPanY, panY))
        }

        Behavior on zoomScale {
            NumberAnimation { duration: 200; easing.type: Easing.OutQuad }
        }
        Behavior on panX {
            id: panXBehavior
            enabled: false
            NumberAnimation { duration: 200; easing.type: Easing.OutQuad }
        }
        Behavior on panY {
            id: panYBehavior
            enabled: false
            NumberAnimation { duration: 200; easing.type: Easing.OutQuad }
        }

        Image {
            id: ultrasoundImage
            anchors.fill: parent
            anchors.margins: 2
            source: "Resources/ultrasoundImage.png"
            fillMode: Image.PreserveAspectFit
            smooth: true

            transform: [
                Scale {
                    origin.x: ultrasoundImage.width / 2
                    origin.y: ultrasoundImage.height / 2
                    xScale: imageArea.zoomScale
                    yScale: imageArea.zoomScale
                },
                Translate {
                    x: imageArea.panX
                    y: imageArea.panY
                }
            ]
        }

        PinchArea {
            anchors.fill: parent
            enabled: imageArea.visible

            property real startScale: 1.0

            onPinchStarted: {
                startScale = imageArea.zoomScale
            }

            onPinchUpdated: function(pinch) {
                imageArea.zoomScale = Math.max(imageArea.minZoom, Math.min(imageArea.maxZoom, startScale * pinch.scale))
                imageArea.clampPan()
            }

            MouseArea {
                id: imageMouseArea
                anchors.fill: parent

                property real startX: 0
                property real startY: 0
                property real startPanX: 0
                property real startPanY: 0

                onDoubleClicked: {
                    panXBehavior.enabled = true
                    panYBehavior.enabled = true
                    imageArea.resetZoom()
                    panXBehavior.enabled = false
                    panYBehavior.enabled = false
                }

                onPressed: function(mouse) {
                    startX = mouse.x
                    startY = mouse.y
                    startPanX = imageArea.panX
                    startPanY = imageArea.panY
                }

                onPositionChanged: function(mouse) {
                    if (imageArea.zoomScale <= 1.0) return
                    imageArea.panX = startPanX + (mouse.x - startX)
                    imageArea.panY = startPanY + (mouse.y - startY)
                    imageArea.clampPan()
                }

                onWheel: function(wheel) {
                    var zoomDelta = wheel.angleDelta.y > 0 ? 1.1 : 0.9
                    imageArea.zoomScale = Math.max(imageArea.minZoom, Math.min(imageArea.maxZoom, imageArea.zoomScale * zoomDelta))
                    imageArea.clampPan()
                }
            }
        }
    }

    // Floating calculations panel (draggable)
    Rectangle {
        id: calcPanel
        visible: root.currentPage === ""
        x: imageArea.x + 20
        y: imageArea.y + 20
        width: 200
        height: calcContent.height + 16
        color: "#cc1E1F21"
        border.color: "#0f3460"
        border.width: 1
        radius: 6
        z: 50

        MouseArea {
            id: calcDragArea
            anchors.fill: parent
            cursorShape: Qt.SizeAllCursor
            property real offsetX: 0
            property real offsetY: 0

            onPressed: function(mouse) {
                offsetX = mouse.x
                offsetY = mouse.y
            }

            onPositionChanged: function(mouse) {
                var newX = calcPanel.x + mouse.x - offsetX
                var newY = calcPanel.y + mouse.y - offsetY
                calcPanel.x = Math.max(imageArea.x, Math.min(imageArea.x + imageArea.width - calcPanel.width, newX))
                calcPanel.y = Math.max(imageArea.y, Math.min(imageArea.y + imageArea.height - calcPanel.height, newY))
            }
        }

        Column {
            id: calcContent
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 8
            spacing: 6

            Text {
                text: "Calculations"
                color: "#ffffff"
                font.pixelSize: 13
                font.bold: true
            }

            Rectangle { width: parent.width; height: 1; color: "#0f3460" }

            Text { text: "Distance: 4.2 cm"; color: "#e0e0e0"; font.pixelSize: 11 }
            Text { text: "Area: 12.8 cm²"; color: "#e0e0e0"; font.pixelSize: 11 }
            Text { text: "Volume: 34.5 mL"; color: "#e0e0e0"; font.pixelSize: 11 }
            Text { text: "Heart Rate: 72 bpm"; color: "#e0e0e0"; font.pixelSize: 11 }
            Text { text: "EF: 58%"; color: "#e0e0e0"; font.pixelSize: 11 }
        }
    }

    // Patient Information Form
    PatientInfoForm {
        id: patientInfoForm
        anchors.top: topPanel.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        visible: root.currentPage === "patientInfo"
        onCloseRequested: root.currentPage = ""
    }
}
