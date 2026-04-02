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

        Image {
            id: ultrasoundImage
            anchors.fill: parent
            anchors.margins: 2
            source: "Resources/ultrasoundImage.png"
            fillMode: Image.PreserveAspectFit
            smooth: true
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
