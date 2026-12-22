# CMakeLists.txt — build script for the Context Property & Q_INVOKABLE example
# (13.QML_CPP_Communication/02.Context_Property_and_Invokable/example).
#
# Complete, standalone Qt 6 project showing how QML reaches a C++ object:
#   main.cpp       → creates Backend, exposes it with setContextProperty
#   Backend.h/.cpp → Q_INVOKABLE methods, a public slot and a C++ signal
#   Main.qml       → calls the C++ methods, listens to the C++ signal
#   CMakeLists.txt → this build script
#
# Configure, build and run:
#   cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
#   cmake --build build
#   ./build/appContextPropertyInvokableExample

# Minimum CMake version required by Qt 6's CMake helpers.
cmake_minimum_required(VERSION 3.16)

# Project name; also gives us PROJECT_VERSION for bundle metadata below.
project(ContextPropertyInvokableExample VERSION 0.1 LANGUAGES CXX)

# C++17 is required by modern Qt 6 headers.
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Qt Quick (QML engine + Window), Quick Controls (Button, TextField, Label)
# and Quick Layouts (ColumnLayout, RowLayout, GridLayout).
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)

# Apply Qt's standard CMake settings (helper functions, output dirs, ...).
# REQUIRES 6.5 is the minimum Qt 6 version this project targets.
qt_standard_project_setup(REQUIRES 6.5)

# Thin C++ launcher executable.
qt_add_executable(appContextPropertyInvokableExample
    main.cpp
)

# Register the QML file AND the C++ class as one QML module.
#   URI       → must match engine.loadFromModule(...) in main.cpp.
#   QML_FILES → every QML source in the example.
#   SOURCES   → C++ files compiled into the executable; moc processes the
#               Q_OBJECT class in Backend.h because Backend.cpp is listed.
# Backend is exposed with setContextProperty in main.cpp, so it does NOT need
# QML_ELEMENT here (that is topic 04's approach instead).
qt_add_qml_module(appContextPropertyInvokableExample
    URI ContextPropertyInvokableExample
    VERSION 1.0
    QML_FILES
        Main.qml
    SOURCES
        Backend.h
        Backend.cpp
)

# Link against Qt 6 Quick, Qt Quick Controls and Qt Quick Layouts.
target_link_libraries(appContextPropertyInvokableExample
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts
)
