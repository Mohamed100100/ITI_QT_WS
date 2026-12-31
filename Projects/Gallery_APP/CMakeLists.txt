cmake_minimum_required(VERSION 3.16)

project(Gallery_APP VERSION 0.1 LANGUAGES CXX)

set(CMAKE_AUTORCC ON)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick)

qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(appGallery_APP
    main.cpp
)

# Add resources separately
qt_add_resources(appGallery_APP "resources"
    PREFIX "/"
    FILES
        resource.qrc
)

qt_add_qml_module(appGallery_APP
    URI Gallery_APP
    VERSION 1.0
    QML_FILES
        Main.qml
        Splash.qml
        HomeScreen.qml
        QML_FILES Gallery.qml
        RESOURCES
        QML_FILES About.qml
)

set_target_properties(appGallery_APP PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appGallery_APP
    PRIVATE Qt6::Quick
)

include(GNUInstallDirs)
install(TARGETS appGallery_APP
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
