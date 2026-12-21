# CMakeLists.txt — build script for the MessageDialog — built-in message box example
# (06.QML_More_Elements/00.Dialogs/01.Messagedialog/example).
#
# Complete, standalone Qt 6 project for this QML More Elements topic:
#   main.cpp        -> starts QGuiApplication + QQmlApplicationEngine
#   Main.qml        -> QML demo (fully commented)
#   CMakeLists.txt  -> this build script
#
# Configure, build and run:
#   cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
#   cmake --build build
#   ./build/appMessageDialogExample

# Minimum CMake version required by Qt 6's CMake helpers.
cmake_minimum_required(VERSION 3.16)

# Project name; also gives us PROJECT_VERSION for bundle metadata below.
project(MessageDialogExample VERSION 0.1 LANGUAGES CXX)

# C++17 is required by modern Qt 6 headers.
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Qt Quick is the scene graph; Qt Quick Controls provides labels/buttons/fields;
# QuickLayouts gives us RowLayout, ColumnLayout, GridLayout and Layout.* sizing.
# QuickDialogs2 supplies QtQuick.Dialogs (ColorDialog, MessageDialog, ...).
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts QuickDialogs2)

# Standard Qt CMake setup (helper functions, output directories, ...).
qt_standard_project_setup(REQUIRES 6.5)

# Thin C++ launcher executable.
qt_add_executable(appMessageDialogExample
    main.cpp
)

# Register the QML files as a QML module and embed them in the executable.
#   URI       -> must match engine.loadFromModule("MessageDialogExample", "Main").
#   QML_FILES -> every QML source used by this example.
qt_add_qml_module(appMessageDialogExample
    URI MessageDialogExample
    VERSION 1.0
    QML_FILES
        Main.qml
)

# Link against Qt 6 Quick, Qt Quick Controls and Qt Quick Layouts, and Quick Dialogs.
target_link_libraries(appMessageDialogExample
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts Qt6::QuickDialogs2
)
