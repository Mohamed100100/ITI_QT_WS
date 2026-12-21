# CMakeLists.txt — build script for the Navigation Controller example
# (10.Navigation_Between_Pages/06.Navigation_Controller/example).
#
# Complete, standalone Qt 6 navigation project:
#   main.cpp       → starts QGuiApplication + QQmlApplicationEngine
#   Main.qml, NavigationController.qml → QML demo / pages (fully commented)
#   CMakeLists.txt → this build script
#
# Configure, build and run:
#   cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
#   cmake --build build
#   ./build/appNavigationControllerExample

# Minimum CMake version required by Qt 6's CMake helpers.
cmake_minimum_required(VERSION 3.16)

# Project name; also gives us PROJECT_VERSION for bundle metadata below.
project(NavigationControllerExample VERSION 0.1 LANGUAGES CXX)

# C++17 is required by modern Qt 6 headers.
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Qt Quick is the scene graph; Qt Quick Controls provides the navigation
# containers and page chrome; QuickLayouts gives us StackLayout and friends.
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)

# Standard Qt CMake setup (helper functions, output directories, ...).
qt_standard_project_setup(REQUIRES 6.5)

# Thin C++ launcher executable.
qt_add_executable(appNavigationControllerExample
    main.cpp
)

# Register the QML files as a QML module and embed them in the executable.
#   URI      → must match engine.loadFromModule("NavigationControllerExample", "Main").
#   QML_FILES → every QML source used by this example (pages included).
qt_add_qml_module(appNavigationControllerExample
    URI NavigationControllerExample
    VERSION 1.0
    QML_FILES
        Main.qml
        NavigationController.qml
)

# Link against Qt 6 Quick, Qt Quick Controls and Qt Quick Layouts.
target_link_libraries(appNavigationControllerExample
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts
)
