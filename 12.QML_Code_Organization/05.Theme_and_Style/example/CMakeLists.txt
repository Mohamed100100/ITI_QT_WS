# CMakeLists.txt — build script for the Theme and Style System example
# (12.QML_Code_Organization/05.Theme_and_Style/example).
#
# Complete, standalone Qt 6 project for this QML-organization topic:
#   main.cpp        → starts QGuiApplication + QQmlApplicationEngine
#   Main.qml, Theme.qml, ThemedCard.qml, ThemedButton.qml → QML demo and components (fully commented)
#   CMakeLists.txt  → this build script
#
# Configure, build and run:
#   cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
#   cmake --build build
#   ./build/appThemeAndStyleExample

# Theme.qml is declared `pragma Singleton`; this property tells qt_add_qml_module
# to register it as a QML singleton (must be set BEFORE qt_add_qml_module).

# Minimum CMake version required by Qt 6's CMake helpers.
cmake_minimum_required(VERSION 3.16)

# Project name; also gives us PROJECT_VERSION for bundle metadata below.
project(ThemeAndStyleExample VERSION 0.1 LANGUAGES CXX)

# C++17 is required by modern Qt 6 headers.
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Qt Quick is the scene graph; Qt Quick Controls provides labels/buttons/fields;
# QuickLayouts gives us RowLayout, ColumnLayout, GridLayout and Layout.* sizing.
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)

# Standard Qt CMake setup (helper functions, output directories, ...).
qt_standard_project_setup(REQUIRES 6.5)

# Thin C++ launcher executable.
qt_add_executable(appThemeAndStyleExample
    main.cpp
)
set_source_files_properties(Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

# Register the QML files as a QML module and embed them in the executable.
#   URI       → must match engine.loadFromModule("ThemeAndStyleExample", "Main").
#   QML_FILES → every QML source used by this example (components included).
#               Sub-folder paths (screens/, components/) keep the source tree
#               organized; the module registers each file by its type name.
qt_add_qml_module(appThemeAndStyleExample
    URI ThemeAndStyleExample
    VERSION 1.0
    QML_FILES
        Main.qml
        Theme.qml
        ThemedCard.qml
        ThemedButton.qml
)

# Link against Qt 6 Quick, Qt Quick Controls and Qt Quick Layouts.
target_link_libraries(appThemeAndStyleExample
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts
)
