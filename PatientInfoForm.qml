import QtQuick
import qtTest2

Rectangle {
    id: patientInfoForm
    color: "#1a1a2e"

    signal closeRequested()

    Component.onCompleted: {
        firstNameInput.text = PatientModel.firstName
        lastNameInput.text = PatientModel.lastName
        dobInput.text = PatientModel.dateOfBirth
    }

    Column {
        anchors.centerIn: parent
        spacing: 20
        width: 400

        Text {
            text: "Patient Information"
            color: "#ffffff"
            font.pixelSize: 24
            font.bold: true
            anchors.horizontalCenter: parent.horizontalCenter
        }

        // First Name
        Column {
            width: parent.width
            spacing: 4

            Text {
                text: "First Name"
                color: "#e0e0e0"
                font.pixelSize: 14
            }

            Rectangle {
                width: parent.width
                height: 36
                color: "#2a2b2e"
                border.color: firstNameInput.activeFocus ? "#3a86c8" : "#555555"
                border.width: 1
                radius: 4

                TextInput {
                    id: firstNameInput
                    anchors.fill: parent
                    anchors.margins: 8
                    color: "#ffffff"
                    font.pixelSize: 14
                    clip: true
                }
            }
        }

        // Last Name
        Column {
            width: parent.width
            spacing: 4

            Text {
                text: "Last Name"
                color: "#e0e0e0"
                font.pixelSize: 14
            }

            Rectangle {
                width: parent.width
                height: 36
                color: "#2a2b2e"
                border.color: lastNameInput.activeFocus ? "#3a86c8" : "#555555"
                border.width: 1
                radius: 4

                TextInput {
                    id: lastNameInput
                    anchors.fill: parent
                    anchors.margins: 8
                    color: "#ffffff"
                    font.pixelSize: 14
                    clip: true
                }
            }
        }

        // Date of Birth
        Column {
            width: parent.width
            spacing: 4

            Text {
                text: "Date of Birth"
                color: "#e0e0e0"
                font.pixelSize: 14
            }

            Rectangle {
                width: parent.width
                height: 36
                color: "#2a2b2e"
                border.color: dobInput.activeFocus ? "#3a86c8" : "#555555"
                border.width: 1
                radius: 4

                TextInput {
                    id: dobInput
                    anchors.fill: parent
                    anchors.margins: 8
                    color: "#ffffff"
                    font.pixelSize: 14
                    clip: true
                    inputMask: "99/99/9999"
                }
            }
        }

        // Buttons row
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 16

            Rectangle {
                width: 100
                height: 36
                color: cancelArea.containsMouse ? "#555555" : "#3a3b3e"
                radius: 4

                Text {
                    anchors.centerIn: parent
                    text: "Cancel"
                    color: "#e0e0e0"
                    font.pixelSize: 14
                }

                MouseArea {
                    id: cancelArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: patientInfoForm.closeRequested()
                }
            }

            Rectangle {
                width: 100
                height: 36
                color: saveArea.containsMouse ? "#2a6ab0" : "#3a86c8"
                radius: 4

                Text {
                    anchors.centerIn: parent
                    text: "Save"
                    color: "#ffffff"
                    font.pixelSize: 14
                    font.bold: true
                }

                MouseArea {
                    id: saveArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        PatientModel.firstName = firstNameInput.text
                        PatientModel.lastName = lastNameInput.text
                        PatientModel.dateOfBirth = dobInput.text
                        PatientModel.save()
                        patientInfoForm.closeRequested()
                    }
                }
            }
        }
    }
}
