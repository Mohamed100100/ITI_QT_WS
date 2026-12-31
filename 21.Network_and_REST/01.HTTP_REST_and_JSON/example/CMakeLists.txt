# CMakeLists.txt — build script for the HTTP, REST and JSON example
# (21.Network_and_REST/01.HTTP_REST_and_JSON/example).
#
# Complete, standalone Qt 6 project for this topic:
#   main.cpp        -> starts QGuiApplication + QQmlApplicationEngine
#   Main.qml        -> parses a sample JSON response into a ListModel
#   CMakeLists.txt  -> this build script
#
# Configure, build and run:
#   cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
#   cmake --build build
#   ./build/appJsonParsingExample

# Minimum CMake version required by Qt 6's CMake helpers.
cmake_minimum_required(VERSION 3.16)

# Project name; also gives us PROJECT_VERSION for bundle metadata below.
project(JsonParsingExample VERSION 0.1 LANGUAGES CXX)

# C++17 is required by modern Qt 6 headers.
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Qt Quick is the scene graph; Qt Quick Controls provides Button/Label/ListView;
# QuickLayouts gives us ColumnLayout and Layout.* sizing.
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)

# Standard Qt CMake setup (helper functions, output directories, ...).
qt_standard_project_setup(REQUIRES 6.5)

# Thin C++ launcher executable.
qt_add_executable(appJsonParsingExample
    main.cpp
)

# Register the QML files as a QML module and embed them in the executable.
#   URI       -> must match engine.loadFromModule("JsonParsingExample", "Main").
#   QML_FILES -> every QML source used by this example.
qt_add_qml_module(appJsonParsingExample
    URI JsonParsingExample
    VERSION 1.0
    QML_FILES
        Main.qml
)

# Link against Qt 6 Quick, Qt Quick Controls and Qt Quick Layouts.
target_link_libraries(appJsonParsingExample
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts
)
