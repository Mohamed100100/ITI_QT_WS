cmake_minimum_required(VERSION 3.16)

project(Wireless_Control VERSION 0.1 LANGUAGES CXX)

set(CMAKE_AUTORCC ON)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Quick QuickControls2 QuickLayouts DBus)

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
        HomeScreen/HomeScreen.qml
        HomeScreen/Wifi_Button.qml
        HomeScreen/Bluetooth_Button.qml
        WifiScreen/WifiScreen.qml
        WifiScreen/Header.qml
        WifiScreen/Scan_Button.qml
        BluetoothScreen/BluetoothScreen.qml
        AboutScreen/AboutScreen.qml
    SOURCES
        WifiScreen/WifiManager.h
        WifiScreen/WifiManager.cpp
        WifiScreen/WifiData.h
        BluetoothScreen/BluetoothManager.h
        BluetoothScreen/BluetoothManager.cpp
)

set_target_properties(appWireless_Control PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appWireless_Control
    PRIVATE
        Qt6::Core
        Qt6::Gui
        Qt6::Quick
        Qt6::QuickControls2
        Qt6::QuickLayouts
        Qt6::DBus
)

include(GNUInstallDirs)
install(TARGETS appWireless_Control
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
