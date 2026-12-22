# CMakeLists.txt — build script for the Signals and Slots example
# (13.QML_CPP_Communication/01.Signals_and_Slots/example).
#
# Complete, standalone Qt 6 project showing both sides of Qt's signal/slot
# system:
#   main.cpp       → connects Sender → Receiver in C++ and exposes both to QML
#   Sender.h/.cpp  → C++ QObject that declares and emits a signal
#   Receiver.h/.cpp→ C++ QObject whose public slot receives the signal
#   Main.qml       → QML built-in signals, signal parameters, property-change
#                    signals, Connections, custom signals and signal-to-method
#   CMakeLists.txt → this build script
#
# Configure, build and run:
#   cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
#   cmake --build build
#   ./build/appSignalsAndSlotsExample

# Minimum CMake version required by Qt 6's CMake helpers.
cmake_minimum_required(VERSION 3.16)

# Project name; also gives us PROJECT_VERSION for bundle metadata below.
project(SignalsAndSlotsExample VERSION 0.1 LANGUAGES CXX)

# C++17 is required by modern Qt 6 headers.
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Qt Quick is the scene graph; Quick Controls provides Button/Label/ScrollView;
# QuickLayouts provides RowLayout, ColumnLayout and GridLayout.
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)

# Apply Qt's standard CMake settings (helper functions, output dirs, ...).
# REQUIRES 6.5 is the minimum Qt 6 version this project targets.
qt_standard_project_setup(REQUIRES 6.5)

# Thin C++ launcher executable.
qt_add_executable(appSignalsAndSlotsExample
    main.cpp
)

# Register the QML files AND the C++ QObject classes as one QML module.
#   URI       → must match engine.loadFromModule("SignalsAndSlotsExample", "Main").
#   QML_FILES → every QML source in the example.
#   SOURCES   → C++ types compiled into the executable and known to the QML
#               build tooling (moc processes their Q_OBJECT classes).
# Sender and Receiver are exposed to QML through context properties in
# main.cpp, so they do not need QML_ELEMENT.
qt_add_qml_module(appSignalsAndSlotsExample
    URI SignalsAndSlotsExample
    VERSION 1.0
    QML_FILES
        Main.qml
    SOURCES
        Sender.h
        Sender.cpp
        Receiver.h
        Receiver.cpp
)

# Link against Qt 6 Quick, Qt Quick Controls and Qt Quick Layouts.
target_link_libraries(appSignalsAndSlotsExample
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts
)
