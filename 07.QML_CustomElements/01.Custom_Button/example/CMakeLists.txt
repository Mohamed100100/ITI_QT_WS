# CMakeLists.txt — build script for the Custom Button example (01.Custom_Button/example).
#
# This folder is a complete, standalone Qt 6 Quick project:
#   main.cpp       → starts QGuiApplication + QQmlApplicationEngine
#   Main.qml       → uses the custom component (the example screen)
#   MButton.qml    → the custom component itself (file name = QML type name)
#   CMakeLists.txt → this build script
#
# Configure, build and run (replace the Qt path with your installation):
#   cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
#   cmake --build build
#   ./build/appCustomButtonExample
#
# Or simply open the folder in Qt Creator and press Run.

# Minimum CMake version required by Qt 6's CMake helpers.
cmake_minimum_required(VERSION 3.16)

# Declare the project. LANGUAGES CXX enables the C++ compiler (main.cpp).
project(CustomButtonExample VERSION 0.1 LANGUAGES CXX)

# Compile C++17; required by modern Qt 6 headers and APIs.
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Locate Qt 6 and its Quick module. Qt6::Quick also brings in QtQml, QtGui,
# QtCore, and the scene graph needed to draw QML visual elements.
find_package(Qt6 REQUIRED COMPONENTS Quick)

# Apply Qt's standard CMake settings (helper functions, output dirs, ...).
# REQUIRES 6.5 is the minimum Qt 6 version this project targets.
qt_standard_project_setup(REQUIRES 6.5)

# Build the thin C++ launcher executable.
qt_add_executable(appCustomButtonExample
    main.cpp
)

# Turn the QML files into a QML module and embed them in the executable.
#   URI       → must match engine.loadFromModule("CustomButtonExample", "Main")
#               in main.cpp.
#   QML_FILES → every QML file that belongs to the module. BOTH Main.qml and
#               MButton.qml must be listed: files listed here become types
#               other files in the same module can instantiate by file name.
#               Omitting MButton.qml makes `MButton { }` unknown at runtime.
# Qt automatically generates a qmldir entry for every listed file, so Main.qml
# can use `MButton { ... }` directly and MButton.qml is compiled/embedded too.
qt_add_qml_module(appCustomButtonExample
    URI CustomButtonExample
    VERSION 1.0
    QML_FILES
        Main.qml
        MButton.qml
)

# Link the application against Qt 6 Quick.
target_link_libraries(appCustomButtonExample
    PRIVATE Qt6::Quick
)
