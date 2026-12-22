# CMakeLists.txt — build script for the QML Types & Singletons example
# (13.QML_CPP_Communication/04.QML_Types_and_Singletons/example).
#
# Complete, standalone Qt 6 project showing modern C++ type registration:
#   main.cpp        → loads the QML module; no setContextProperty calls
#   Counter.h/.cpp  → QML_ELEMENT: instantiable in QML as `Counter { }`
#   AppState.h/.cpp → QML_ELEMENT + QML_SINGLETON: one global `AppState`
#   Main.qml        → imports the module, creates Counter instances, uses AppState
#   SingletonReader.qml → second QML type reading the same singleton
#   CMakeLists.txt  → this build script
#
# Configure, build and run:
#   cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
#   cmake --build build
#   ./build/appQmlTypesSingletonsExample

# Minimum CMake version required by Qt 6's CMake helpers.
cmake_minimum_required(VERSION 3.16)

# Project name; also gives us PROJECT_VERSION for bundle metadata below.
project(QmlTypesSingletonsExample VERSION 0.1 LANGUAGES CXX)

# C++17 is required by modern Qt 6 headers.
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Qt Quick (QML engine + Window), Quick Controls (Button, Label) and
# Quick Layouts (ColumnLayout, RowLayout, GridLayout).
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)

# Apply Qt's standard CMake settings (helper functions, output dirs, ...).
# REQUIRES 6.5 is the minimum Qt 6 version this project targets.
qt_standard_project_setup(REQUIRES 6.5)

# Thin C++ launcher executable.
qt_add_executable(appQmlTypesSingletonsExample
    main.cpp
)

# Register QML files and C++ classes as one QML module named QmlTypesExample.
# The QML_ELEMENT and QML_SINGLETON macros make the build tools generate the
# registration code automatically. QML files import the module by its URI:
#     import QmlTypesExample
#   URI     → must match engine.loadFromModule(...) in main.cpp.
#   SOURCES → compiled into the executable; moc processes Q_OBJECT classes.
qt_add_qml_module(appQmlTypesSingletonsExample
    URI QmlTypesExample
    VERSION 1.0
    QML_FILES
        Main.qml
        SingletonReader.qml
    SOURCES
        Counter.h
        Counter.cpp
        AppState.h
        AppState.cpp
)

# Link against Qt 6 Quick, Qt Quick Controls and Qt Quick Layouts.
target_link_libraries(appQmlTypesSingletonsExample
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts
)
