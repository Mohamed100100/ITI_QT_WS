cmake_minimum_required(VERSION 3.16)

project(HelloQt6 VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appHelloQt6
    main.cpp
)

qt_add_qml_module(appHelloQt6
    URI HelloQt6
    VERSION 1.0
    QML_FILES
        Main.qml
)

target_link_libraries(appHelloQt6
    PRIVATE Qt6::Quick
)
