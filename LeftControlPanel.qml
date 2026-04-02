import QtQuick

Rectangle {
    id: leftControlPanel
    color: "#1E1F21"
    border.color: "#0f3460"
    border.width: 1

    property int currentTab: 0  // 0 = 2D, 1 = Color

    // Tab bar at the top
    Row {
        id: tabBar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 36

        Rectangle {
            width: parent.width / 2
            height: parent.height
            color: leftControlPanel.currentTab === 0 ? "#0f3460" : "#1E1F21"
            border.color: "#0f3460"
            border.width: 1

            Text {
                anchors.centerIn: parent
                text: "2D"
                color: leftControlPanel.currentTab === 0 ? "#ffffff" : "#a0a0a0"
                font.pixelSize: 13
                font.bold: leftControlPanel.currentTab === 0
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: leftControlPanel.currentTab = 0
            }
        }

        Rectangle {
            width: parent.width / 2
            height: parent.height
            color: leftControlPanel.currentTab === 1 ? "#0f3460" : "#1E1F21"
            border.color: "#0f3460"
            border.width: 1

            Text {
                anchors.centerIn: parent
                text: "Color"
                color: leftControlPanel.currentTab === 1 ? "#ffffff" : "#a0a0a0"
                font.pixelSize: 13
                font.bold: leftControlPanel.currentTab === 1
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: leftControlPanel.currentTab = 1
            }
        }
    }

    // Widget list area
    ListView {
        id: widgetList
        anchors.top: tabBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 4
        clip: true
        spacing: 4
        model: widgetModel

        // Each item height when collapsed = list height / 5
        property real collapsedHeight: (height - spacing * 4) / 5
        property int dragActiveIndex: -1

        delegate: Item {
            id: delegateRoot
            width: widgetList.width
            height: expanded ? widgetList.collapsedHeight + expandedContent.implicitHeight + 8 : widgetList.collapsedHeight

            required property int index
            required property string icon
            required property string name
            required property bool expanded

            Behavior on height { NumberAnimation { duration: 150; easing.type: Easing.OutQuad } }

            // Hide the original delegate while it's being dragged
            opacity: widgetList.dragActiveIndex === index ? 0.3 : 1.0

            Rectangle {
                id: widgetCard
                anchors.fill: parent
                color: "#1E1F21"
                border.color: delegateRoot.expanded ? "#3a86c8" : "#060808"
                border.width: 1
                radius: 4

                // Collapsed view: just the icon
                Image {
                    id: widgetIcon
                    anchors.top: parent.top
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.topMargin: 4
                    width: Math.min(widgetList.collapsedHeight - 8, parent.width - 8)
                    height: width
                    source: delegateRoot.icon
                    fillMode: Image.PreserveAspectFit
                }

                // Click to expand/collapse, press-and-hold to drag
                MouseArea {
                    id: tapArea
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: widgetList.collapsedHeight
                    cursorShape: Qt.PointingHandCursor

                    pressAndHoldInterval: 400
                    onPressAndHold: function(mouse) {
                        var pos = mapToItem(leftControlPanel, mouse.x, mouse.y)
                        dragManager.startDrag(delegateRoot.index, pos.y)
                    }

                    onPositionChanged: function(mouse) {
                        if (!dragManager.active) return
                        var pos = mapToItem(leftControlPanel, mouse.x, mouse.y)
                        dragVisual.y = pos.y - dragVisual.height / 2

                        var listPos = mapToItem(widgetList, mouse.x, mouse.y)
                        var scrolledY = listPos.y + widgetList.contentY
                        var targetIndex = Math.floor(scrolledY / (widgetList.collapsedHeight + widgetList.spacing))
                        targetIndex = Math.max(0, Math.min(targetIndex, widgetModel.count - 1))
                        if (targetIndex !== dragManager.dragIndex) {
                            widgetModel.move(dragManager.dragIndex, targetIndex, 1)
                            dragManager.dragIndex = targetIndex
                            widgetList.dragActiveIndex = targetIndex
                        }
                    }

                    onReleased: {
                        if (dragManager.active) {
                            dragManager.endDrag()
                        }
                    }

                    onClicked: {
                        if (!dragManager.active)
                            widgetModel.setProperty(delegateRoot.index, "expanded", !delegateRoot.expanded)
                    }
                }

                // Expanded content placeholder
                Column {
                    id: expandedContent
                    anchors.top: widgetIcon.bottom
                    anchors.topMargin: 4
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    visible: delegateRoot.expanded
                    spacing: 4

                    Rectangle {
                        width: parent.width
                        height: 1
                        color: "#1E1F21"
                    }

                    Text {
                        text: delegateRoot.name + " Settings"
                        color: "#e0e0e0"
                        font.pixelSize: 11
                    }

                    Row {
                        spacing: 6
                        Repeater {
                            model: 3
                            Rectangle {
                                width: 40
                                height: 28
                                color: "#1E1F21"
                                radius: 3
                                border.color: "#3a86c8"
                                border.width: 1
                                Text {
                                    anchors.centerIn: parent
                                    text: ["Opt1", "Opt2", "Opt3"][index]
                                    color: "#e0e0e0"
                                    font.pixelSize: 9
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // Drag overlay - lives outside ListView to avoid layout issues
    Rectangle {
        id: dragVisual
        visible: dragManager.active
        z: 200
        x: widgetList.x
        width: widgetList.width
        height: widgetList.collapsedHeight
        color: "#1E1F21"
        border.color: "#3a86c8"
        border.width: 2
        radius: 4
        opacity: 0.9

        Image {
            id: dragIcon
            anchors.centerIn: parent
            width: parent.height - 8
            height: width
            fillMode: Image.PreserveAspectFit
        }
    }

    QtObject {
        id: dragManager
        property bool active: false
        property int dragIndex: -1

        function startDrag(idx, mouseY) {
            dragIndex = idx
            active = true
            widgetList.interactive = false
            widgetList.dragActiveIndex = idx
            dragIcon.source = widgetModel.get(idx).icon
            dragVisual.y = mouseY - dragVisual.height / 2
        }

        function endDrag() {
            active = false
            widgetList.interactive = true
            widgetList.dragActiveIndex = -1
            dragIndex = -1
        }
    }

    ListModel {
        id: widgetModel

        ListElement { icon: "Resources/ClipSettings.png"; name: "Clip Settings"; expanded: false }
        ListElement { icon: "Resources/Dual.png"; name: "Dual"; expanded: false }
        ListElement { icon: "Resources/DynamicRange.png"; name: "Dynamic Range"; expanded: false }
        ListElement { icon: "Resources/Trapezoid.png"; name: "Trapezoid"; expanded: false }
        ListElement { icon: "Resources/Orientation.png"; name: "Orientation"; expanded: false }
        ListElement { icon: "Resources/ClipSettings.png"; name: "Clip Settings 2"; expanded: false }
        ListElement { icon: "Resources/Dual.png"; name: "Dual 2"; expanded: false }
        ListElement { icon: "Resources/DynamicRange.png"; name: "Dynamic Range 2"; expanded: false }
        ListElement { icon: "Resources/Trapezoid.png"; name: "Trapezoid 2"; expanded: false }
        ListElement { icon: "Resources/Orientation.png"; name: "Orientation 2"; expanded: false }
    }
}
