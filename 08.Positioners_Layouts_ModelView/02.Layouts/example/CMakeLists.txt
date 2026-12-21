# CMakeLists.txt — build script for the Layouts example (02.Layouts/example).
#
# Complete, standalone Qt 6 Quick project:
#   main.cpp       → starts QGuiApplication + QQmlApplicationEngine
#   Main.qml       → RowLayout / ColumnLayout / GridLayout demos
#   CMakeLists.txt → this build script
#
# Configure, build and run:
#   cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
#   cmake --build build
#   ./build/appLayoutsExample

# Minimum CMake version required by Qt 6's CMake helpers.
cmake_minimum_required(VERSION 3.16)

# Project name; also gives us PROJECT_VERSION for bundle metadata below.
project(LayoutsExample VERSION 0.1 LANGUAGES CXX)

# C++17 is required by modern Qt 6 headers.
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Qt Quick includes the QtQuick.Layouts QML module (RowLayout, ColumnLayout,
# GridLayout), so no separate find_package component is required.
find_package(Qt6 REQUIRED COMPONENTS Quick)

# Standard Qt CMake setup (helper functions, output directories, ...).
qt_standard_project_setup(REQUIRES 6.5)

# Thin C++ launcher executable.
qt_add_executable(appLayoutsExample
    main.cpp
)

# Register Main.qml as a QML module and embed it in the executable.
#   URI      → must match engine.loadFromModule("LayoutsExample", "Main").
#   QML_FILES → QML sources to compile and embed.
qt_add_qml_module(appLayoutsExample
    URI LayoutsExample
    VERSION 1.0
    QML_FILES
        Main.qml
)

# Link against Qt 6 Quick.
target_link_libraries(appLayoutsExample
    PRIVATE Qt6::Quick
)
