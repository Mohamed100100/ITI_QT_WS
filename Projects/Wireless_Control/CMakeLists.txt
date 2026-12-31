cmake_minimum_required(VERSION 3.16)

project(Wireless_Control VERSION 0.1 LANGUAGES CXX)

set(CMAKE_AUTORCC ON)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick)
find_package(Qt6 REQUIRED COMPONENTS Core Gui Quick DBus)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appWireless_Control
    main.cpp
)

qt_add_resources(appWireless_Control "resources"
    PREFIX "/"
    FILES
        resource.qrc
)

qt_add_qml_module(appWireless_Control
    URI Wireless_Control
    VERSION 1.0
    QML_FILES
        Main.qml
        Splash.qml
        Home.qml
        HomeScreen/HomeScreen.qml
        HomeScreen/Wifi_Button.qml
        QML_FILES HomeScreen/Bluetooth_Button.qml
        QML_FILES WifiScreen/WifiScreen.qml
        SOURCES WifiScreen/WifiManager.cpp
        SOURCES WifiScreen/WifiData.h
        SOURCES WifiScreen/WifiManager.h
        QML_FILES WifiScreen/Header.qml
        QML_FILES WifiScreen/Scan_Button.qml
)

set_target_properties(appWireless_Control PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appWireless_Control
    PRIVATE Qt6::Quick
    Qt6::Core
    Qt6::Gui
    Qt6::Quick
    Qt6::DBus
)

include(GNUInstallDirs)
install(TARGETS appWireless_Control
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
