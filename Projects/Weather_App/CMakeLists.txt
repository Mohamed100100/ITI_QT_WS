cmake_minimum_required(VERSION 3.16)

project(WeatherApp VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)

qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(appWeatherApp
    main.cpp
)

qt_add_qml_module(appWeatherApp
    URI WeatherApp
    VERSION 1.0
    QML_FILES
        Main.qml
)

target_link_libraries(appWeatherApp
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts
)

include(GNUInstallDirs)
install(TARGETS appWeatherApp
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
