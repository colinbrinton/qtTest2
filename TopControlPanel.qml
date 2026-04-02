import QtQuick

Rectangle {
    id: topControlPanel
    color: "#1E1F21"
    border.color: "#0f3460"
    border.width: 1

    property bool fullscreen: false
    signal fullscreenToggled()
    signal navigateTo(string page)

    // Patient button - far left
    Rectangle {
        id: patientButton
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        width: parent.height * 1.4
        height: parent.height * 0.7
        color: "transparent"
        radius: 6

        Image {
            anchors.centerIn: parent
            width: parent.width
            height: width
            source: "Resources/Patient.png"
            fillMode: Image.PreserveAspectFit
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: patientButton.color = "#0f3460"
            onExited: patientButton.color = "transparent"
            onClicked: patientMenu.visible = !patientMenu.visible
        }
    }

    // Patient dropdown menu
    Rectangle {
        id: patientMenu
        visible: false
        x: patientButton.x
        y: topControlPanel.height
        width: 180
        height: menuColumn.height + 8
        color: "#1E1F21"
        border.color: "#0f3460"
        border.width: 1
        radius: 4
        z: 300

        // Close menu when clicking outside
        MouseArea {
            id: menuDismiss
            parent: topControlPanel.parent ? topControlPanel.parent : topControlPanel
            anchors.fill: parent
            visible: patientMenu.visible
            z: 99
            onClicked: patientMenu.visible = false
        }

        Column {
            id: menuColumn
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 4
            spacing: 2
            z: 301

            Repeater {
                model: [
                    { text: "Patient Information", isEnd: false },
                    { text: "Review", isEnd: false },
                    { text: "Calculations", isEnd: false },
                    { text: "Report", isEnd: false },
                    { text: "END STUDY", isEnd: true }
                ]

                Rectangle {
                    required property var modelData
                    required property int index
                    width: menuColumn.width - 8
                    height: 32
                    color: menuItemArea.containsMouse ? (modelData.isEnd ? "#c45020" : "#0f3460") : "transparent"
                    radius: 3

                    // Separator before END STUDY
                    Rectangle {
                        visible: modelData.isEnd
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.topMargin: -2
                        height: 1
                        color: "#0f3460"
                    }

                    Text {
                        anchors.centerIn: parent
                        text: modelData.text
                        color: modelData.isEnd ? "#ff8c42" : "#e0e0e0"
                        font.pixelSize: 12
                        font.bold: modelData.isEnd
                    }

                    MouseArea {
                        id: menuItemArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            patientMenu.visible = false
                            if (modelData.text === "Patient Information")
                                topControlPanel.navigateTo("patientInfo")
                        }
                    }
                }
            }
        }
    }

    // Fullscreen button - always visible, fixed position at start of center group
    Rectangle {
        id: expandButton
        anchors.verticalCenter: parent.verticalCenter
        x: centerButtons.x
        width: topControlPanel.height * 0.7
        height: width
        color: "transparent"
        radius: 6

        Image {
            anchors.centerIn: parent
            width: parent.width
            height: width
            source: "Resources/ExpandButton.png"
            fillMode: Image.PreserveAspectFit
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: topControlPanel.fullscreenToggled()
            onEntered: expandButton.color = "#0f3460"
            onExited: expandButton.color = "transparent"
        }
    }

    // Center button group
    Row {
        id: centerButtons
        anchors.centerIn: parent
        spacing: 16
        opacity: topControlPanel.fullscreen ? 0 : 1
        enabled: !topControlPanel.fullscreen

        // Invisible spacer to hold the expand button's spot
        Item {
            width: topControlPanel.height * 0.7
            height: width
        }

        Repeater {
            model: [
                { icon: "Resources/Microphone.png", wide: false },
                { icon: "Resources/ProtocolAssist.png", wide: true },
                { icon: "Resources/TransducerPhased.png", wide: true },
                { icon: "Resources/ExamVenous.png", wide: true }
            ]

            Rectangle {
                required property var modelData
                width: modelData.wide ? topControlPanel.height * 1.4 : topControlPanel.height * 0.7
                height: topControlPanel.height * 0.7
                color: "transparent"
                radius: 6

                Image {
                    anchors.centerIn: parent
                    width: parent.width
                    height: width
                    source: modelData.icon
                    fillMode: Image.PreserveAspectFit
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: parent.color = "#0f3460"
                    onExited: parent.color = "transparent"
                }
            }
        }
    }

    // Right side: Physician + Menu buttons
    Row {
        id: rightButtons
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8
        opacity: topControlPanel.fullscreen ? 0 : 1
        enabled: !topControlPanel.fullscreen

        Rectangle {
            id: physicianButton
            width: topControlPanel.height * 1.4
            height: topControlPanel.height * 0.7
            color: "transparent"
            radius: 6

            Image {
                anchors.centerIn: parent
                width: parent.width
                height: width
                source: "Resources/Physician.png"
                fillMode: Image.PreserveAspectFit
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: physicianButton.color = "#0f3460"
                onExited: physicianButton.color = "transparent"
            }
        }

        Rectangle {
            id: menuButton
            width: topControlPanel.height * 0.7
            height: width
            color: "transparent"
            radius: 6

            Image {
                anchors.centerIn: parent
                width: parent.width * 0.7
                height: width
                source: "Resources/Menu.png"
                fillMode: Image.PreserveAspectFit
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: menuButton.color = "#0f3460"
                onExited: menuButton.color = "transparent"
            }
        }
    }
}
