cmake_minimum_required(VERSION 3.16)
project(qtTest2 VERSION 1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 REQUIRED COMPONENTS Quick)

qt_add_executable(qtTest2 main.cpp patientdata.h patientmodel.h patientmodel.cpp)

qt_add_qml_module(qtTest2
    URI qtTest2
    VERSION 1.0
    QML_FILES Main.qml TopControlPanel.qml LeftControlPanel.qml PatientInfoForm.qml
    RESOURCES
        Resources/ultrasoundImage.png
        Resources/Patient.png
        Resources/ExpandButton.png
        Resources/Microphone.png
        Resources/ProtocolAssist.png
        Resources/TransducerPhased.png
        Resources/ExamVenous.png
        Resources/Physician.png
        Resources/Menu.png
        Resources/ClipSettings.png
        Resources/Dual.png
        Resources/DynamicRange.png
        Resources/Trapezoid.png
        Resources/Orientation.png
)

target_link_libraries(qtTest2 PRIVATE Qt6::Quick)
