# CMakeLists.txt — build script for the Model/View example (03.ModelView/example).
#
# Complete, standalone Qt 6 Quick project:
#   main.cpp       → starts QGuiApplication + QQmlApplicationEngine
#   Main.qml       → ListModel + ListView + GridView + delegates
#   CMakeLists.txt → this build script
#
# Configure, build and run:
#   cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
#   cmake --build build
#   ./build/appModelViewExample

# Minimum CMake version required by Qt 6's CMake helpers.
cmake_minimum_required(VERSION 3.16)

# Project name; also gives us PROJECT_VERSION for bundle metadata below.
project(ModelViewExample VERSION 0.1 LANGUAGES CXX)

# C++17 is required by modern Qt 6 headers.
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Qt Quick provides ListModel, ListView, GridView, PathView and delegates.
find_package(Qt6 REQUIRED COMPONENTS Quick)

# Standard Qt CMake setup (helper functions, output directories, ...).
qt_standard_project_setup(REQUIRES 6.5)

# Thin C++ launcher executable.
qt_add_executable(appModelViewExample
    main.cpp
)

# Register Main.qml as a QML module and embed it in the executable.
#   URI      → must match engine.loadFromModule("ModelViewExample", "Main").
#   QML_FILES → QML sources to compile and embed.
qt_add_qml_module(appModelViewExample
    URI ModelViewExample
    VERSION 1.0
    QML_FILES
        Main.qml
)

# Link against Qt 6 Quick.
target_link_libraries(appModelViewExample
    PRIVATE Qt6::Quick
)
