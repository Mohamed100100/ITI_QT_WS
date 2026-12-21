# CMakeLists.txt — build script for the SwipeView + PageIndicator example
# (09.QuickControls/05.SwipeView_PageIndicator/example).
#
# Complete, standalone Qt 6 Quick Controls project:
#   main.cpp       → starts QGuiApplication + QQmlApplicationEngine
#   Main.qml       → SwipeView and PageIndicator demo (fully commented)
#   CMakeLists.txt → this build script
#
# Configure, build and run:
#   cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
#   cmake --build build
#   ./build/appSwipeViewPageIndicatorExample

# Minimum CMake version required by Qt 6's CMake helpers.
cmake_minimum_required(VERSION 3.16)

# Project name; also gives us PROJECT_VERSION for bundle metadata below.
project(SwipeViewPageIndicator VERSION 0.1 LANGUAGES CXX)

# C++17 is required by modern Qt 6 headers.
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Qt Quick is the scene graph; Qt Quick Controls provides SwipeView + PageIndicator.
# QuickLayouts is needed for ColumnLayout / RowLayout / GridLayout / StackLayout.
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)

# Standard Qt CMake setup (helper functions, output directories, ...).
qt_standard_project_setup(REQUIRES 6.5)

# Thin C++ launcher executable.
qt_add_executable(appSwipeViewPageIndicatorExample
    main.cpp
)

# Register Main.qml as a QML module and embed it in the executable.
#   URI      → must match engine.loadFromModule("SwipeViewPageIndicator", "Main").
#   QML_FILES → QML sources to compile and embed.
qt_add_qml_module(appSwipeViewPageIndicatorExample
    URI SwipeViewPageIndicator
    VERSION 1.0
    QML_FILES
        Main.qml
)

# Link against Qt 6 Quick, Qt Quick Controls and Qt Quick Layouts.
target_link_libraries(appSwipeViewPageIndicatorExample
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts
)
