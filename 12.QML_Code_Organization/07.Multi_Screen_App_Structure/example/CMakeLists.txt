# CMakeLists.txt — build script for the Multi-Screen App Structure example
# (12.QML_Code_Organization/07.Multi_Screen_App_Structure/example).
#
# Complete, standalone Qt 6 project for this QML-organization topic:
#   main.cpp        → starts QGuiApplication + QQmlApplicationEngine
#   Main.qml        → app shell: Window + StackView navigation between 3 screens
#   Theme.qml       → design-token singleton (colors, spacing, radii, typography)
#   screens/        → SplashScreen.qml, HomeScreen.qml (Audio Player), InfoScreen.qml
#   components/     → AppHeader, PlayerArtwork, TrackInfo, SeekBar,
#                     TransportControls, VolumeControl, StatusBar, InfoCard
#   CMakeLists.txt  → this build script
#
# Configure, build and run:
#   cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
#   cmake --build build
#   ./build/appMultiScreenAppStructureExample

# Minimum CMake version required by Qt 6's CMake helpers.
cmake_minimum_required(VERSION 3.16)

# Project name; also gives us PROJECT_VERSION for bundle metadata below.
project(MultiScreenAppStructureExample VERSION 0.1 LANGUAGES CXX)

# C++17 is required by modern Qt 6 headers.
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Qt Quick is the scene graph; Qt Quick Controls provides controls/StackView;
# QuickLayouts gives RowLayout, ColumnLayout, GridLayout and Layout.* sizing.
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)

# Standard Qt CMake setup (helper functions, output directories, ...).
qt_standard_project_setup(REQUIRES 6.5)

# Thin C++ launcher executable.
qt_add_executable(appMultiScreenAppStructureExample
    main.cpp
)

# Theme.qml is a `pragma Singleton`; register it as a QML singleton BEFORE
# qt_add_qml_module(...).
set_source_files_properties(Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

# Register every QML file as one QML module and embed it in the executable.
#   URI       → must match engine.loadFromModule("MultiScreenAppStructureExample", "Main").
#   QML_FILES → every QML source, including nested screens/ and components/ paths.
#               The generated qmldir registers each file by its base type name
#               (SplashScreen, HomeScreen, AppHeader, ...).
qt_add_qml_module(appMultiScreenAppStructureExample
    URI MultiScreenAppStructureExample
    VERSION 1.0
    QML_FILES
        Main.qml
        Theme.qml
        screens/SplashScreen.qml
        screens/HomeScreen.qml
        screens/InfoScreen.qml
        components/AppHeader.qml
        components/PlayerArtwork.qml
        components/TrackInfo.qml
        components/SeekBar.qml
        components/TransportControls.qml
        components/VolumeControl.qml
        components/StatusBar.qml
        components/InfoCard.qml
)

# Link against Qt 6 Quick, Qt Quick Controls and Qt Quick Layouts.
target_link_libraries(appMultiScreenAppStructureExample
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts
)
