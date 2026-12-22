# CMakeLists.txt — build script for the Task Manager App example
# (13.QML_CPP_Communication/05.Task_Manager_App/example).
#
# Complete, standalone Qt 6 project that combines everything from chapter 13:
#   main.cpp           → loads the QML module
#   TaskManager.h/.cpp → QML_ELEMENT C++ backend with Q_PROPERTY, Q_INVOKABLE,
#                        signals and a QVariantList model of tasks
#   Main.qml           → binds to the backend, calls it, listens to its signals
#   CMakeLists.txt     → this build script
#
# Configure, build and run:
#   cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
#   cmake --build build
#   ./build/appTaskManagerExample

# Minimum CMake version required by Qt 6's CMake helpers.
cmake_minimum_required(VERSION 3.16)

# Project name; also gives us PROJECT_VERSION for bundle metadata below.
project(TaskManagerExample VERSION 0.1 LANGUAGES CXX)

# C++17 is required by modern Qt 6 headers.
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Qt Quick (QML engine + Window), Quick Controls (controls, ListView),
# Quick Controls 2 (styling) and Quick Layouts (layouts).
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)

# Apply Qt's standard CMake settings (helper functions, output dirs, ...).
# REQUIRES 6.5 is the minimum Qt 6 version this project targets.
qt_standard_project_setup(REQUIRES 6.5)

# Thin C++ launcher executable.
qt_add_executable(appTaskManagerExample
    main.cpp
)

# Register the QML file and the C++ TaskManager class as one QML module.
# TaskManager is marked QML_ELEMENT, so after importing TaskManagerExample
# Main.qml can write `TaskManager { id: manager }`.
qt_add_qml_module(appTaskManagerExample
    URI TaskManagerExample
    VERSION 1.0
    QML_FILES
        Main.qml
    SOURCES
        TaskManager.h
        TaskManager.cpp
)

# Link against Qt 6 Quick, Qt Quick Controls and Qt Quick Layouts.
target_link_libraries(appTaskManagerExample
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts
)
