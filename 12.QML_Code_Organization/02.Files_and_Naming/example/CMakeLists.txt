# CMakeLists.txt — build script for the Files, Folders and Naming example
# (12.QML_Code_Organization/02.Files_and_Naming/example).
#
# Complete, standalone Qt 6 project for this QML-organization topic:
#   main.cpp        → starts QGuiApplication + QQmlApplicationEngine
#   Main.qml, screens/HomeScreen.qml, screens/SettingsScreen.qml, components/AppHeader.qml, components/InfoCard.qml, components/PrimaryButton.qml → QML demo and components (fully commented)
#   CMakeLists.txt  → this build script
#
# Configure, build and run:
#   cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
#   cmake --build build
#   ./build/appFilesAndNamingExample

# Minimum CMake version required by Qt 6's CMake helpers.
cmake_minimum_required(VERSION 3.16)

# Project name; also gives us PROJECT_VERSION for bundle metadata below.
project(FilesAndNamingExample VERSION 0.1 LANGUAGES CXX)

# C++17 is required by modern Qt 6 headers.
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Qt Quick is the scene graph; Qt Quick Controls provides labels/buttons/fields;
# QuickLayouts gives us RowLayout, ColumnLayout, GridLayout and Layout.* sizing.
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)

# Standard Qt CMake setup (helper functions, output directories, ...).
qt_standard_project_setup(REQUIRES 6.5)

# Thin C++ launcher executable.
qt_add_executable(appFilesAndNamingExample
    main.cpp
)

# Register the QML files as a QML module and embed them in the executable.
#   URI       → must match engine.loadFromModule("FilesAndNamingExample", "Main").
#   QML_FILES → every QML source used by this example (components included).
#               Sub-folder paths (screens/, components/) keep the source tree
#               organized; the module registers each file by its type name.
qt_add_qml_module(appFilesAndNamingExample
    URI FilesAndNamingExample
    VERSION 1.0
    QML_FILES
        Main.qml
        screens/HomeScreen.qml
        screens/SettingsScreen.qml
        components/AppHeader.qml
        components/InfoCard.qml
        components/PrimaryButton.qml
)

# Link against Qt 6 Quick, Qt Quick Controls and Qt Quick Layouts.
target_link_libraries(appFilesAndNamingExample
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts
)
