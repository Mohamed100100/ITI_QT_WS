# CMakeLists.txt — build script for the Property Change Handlers example (08.PropertyChangeHandlers/example).
#
# This folder is a complete, standalone Qt 6 Quick project:
#   main.cpp       → starts QGuiApplication + QQmlApplicationEngine
#   Main.qml       → the fully commented QML example
#   CMakeLists.txt → this build script
#
# Configure, build and run (replace the Qt path with your installation):
#   cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
#   cmake --build build
#   ./build/appPropertyChangeHandlersExample
#
# Or simply open the folder in Qt Creator and press Run.

# Minimum CMake version required by Qt 6's CMake helpers.
cmake_minimum_required(VERSION 3.16)

# Declare the project. LANGUAGES CXX enables the C++ compiler (main.cpp).
project(PropertyChangeHandlersExample VERSION 0.1 LANGUAGES CXX)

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
qt_add_executable(appPropertyChangeHandlersExample
    main.cpp
)

# Turn Main.qml into a QML module and embed it in the executable.
#   URI      → must match engine.loadFromModule("PropertyChangeHandlersExample", "Main")
#              in main.cpp and the QML module name.
#   QML_FILES → QML sources to compile (qmlcachegen) and embed.
# Qt automatically generates a qmldir entry for "Main" so the module can be
# loaded by URI without referencing the file on disk.
qt_add_qml_module(appPropertyChangeHandlersExample
    URI PropertyChangeHandlersExample
    VERSION 1.0
    QML_FILES
        Main.qml
)

# Link the application against Qt 6 Quick.
target_link_libraries(appPropertyChangeHandlersExample
    PRIVATE Qt6::Quick
)
