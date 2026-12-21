# CMakeLists.txt — build script for the Refactoring and Shared Components example
# (12.QML_Code_Organization/06.Refactoring_and_Shared_Components/example).
#
# Complete, standalone Qt 6 project for this QML-organization topic:
#   main.cpp        → starts QGuiApplication + QQmlApplicationEngine
#   Main.qml, components/SectionTitle.qml, components/ProductCard.qml → QML demo and components (fully commented)
#   CMakeLists.txt  → this build script
#
# Configure, build and run:
#   cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
#   cmake --build build
#   ./build/appRefactoringSharedComponentsExample

# Minimum CMake version required by Qt 6's CMake helpers.
cmake_minimum_required(VERSION 3.16)

# Project name; also gives us PROJECT_VERSION for bundle metadata below.
project(RefactoringSharedComponentsExample VERSION 0.1 LANGUAGES CXX)

# C++17 is required by modern Qt 6 headers.
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Qt Quick is the scene graph; Qt Quick Controls provides labels/buttons/fields;
# QuickLayouts gives us RowLayout, ColumnLayout, GridLayout and Layout.* sizing.
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)

# Standard Qt CMake setup (helper functions, output directories, ...).
qt_standard_project_setup(REQUIRES 6.5)

# Thin C++ launcher executable.
qt_add_executable(appRefactoringSharedComponentsExample
    main.cpp
)

# Register the QML files as a QML module and embed them in the executable.
#   URI       → must match engine.loadFromModule("RefactoringSharedComponentsExample", "Main").
#   QML_FILES → every QML source used by this example (components included).
#               Sub-folder paths (screens/, components/) keep the source tree
#               organized; the module registers each file by its type name.
qt_add_qml_module(appRefactoringSharedComponentsExample
    URI RefactoringSharedComponentsExample
    VERSION 1.0
    QML_FILES
        Main.qml
        components/SectionTitle.qml
        components/ProductCard.qml
)

# Link against Qt 6 Quick, Qt Quick Controls and Qt Quick Layouts.
target_link_libraries(appRefactoringSharedComponentsExample
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts
)
