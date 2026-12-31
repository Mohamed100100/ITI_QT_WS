cmake_minimum_required(VERSION 3.16)

project(MediaPlayer VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS
    Quick
    QuickControls2
    QuickLayouts
    QuickDialogs2
    Multimedia
)

qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(appMediaPlayer
    main.cpp
)

set_source_files_properties(Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_qml_module(appMediaPlayer
    URI MediaPlayer
    VERSION 1.0
    QML_FILES
        Main.qml
        Theme.qml
        screens/SplashScreen.qml
        screens/HomeScreen.qml
        screens/InfoScreen.qml
        components/AppHeader.qml
        components/PlayerArtwork.qml
        components/TrackInfo.qml
        components/SeekBar.qml
        components/TransportControls.qml
        components/VolumeControl.qml
        components/StatusBar.qml
        components/InfoCard.qml
)

target_link_libraries(appMediaPlayer
    PRIVATE
        Qt6::Quick
        Qt6::QuickControls2
        Qt6::QuickLayouts
        Qt6::QuickDialogs2
        Qt6::Multimedia
)

include(GNUInstallDirs)
install(TARGETS appMediaPlayer
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
