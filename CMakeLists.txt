cmake_minimum_required(VERSION 3.21)
project(Nexaris VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

find_package(Qt6 6.4 REQUIRED COMPONENTS Quick QuickControls2)

qt_standard_project_setup(REQUIRES 6.4)

qt_add_executable(nexaris-shell
    shell/main.cpp
    services/system/SystemBridge.cpp
    services/system/SystemBridge.h
)

set_source_files_properties(shell/Main.qml PROPERTIES QT_RESOURCE_ALIAS Main.qml)

qt_add_qml_module(nexaris-shell
    URI Nexaris
    VERSION 1.0
    QML_FILES
        shell/Main.qml
        shell/components/TopBar.qml
        shell/components/Taskbar.qml
        shell/components/StartMenu.qml
        shell/components/QuickCenter.qml
        shell/components/AppWindow.qml
        applications/files/FilesView.qml
        applications/browser/BrowserView.qml
        applications/settings/SettingsView.qml
        applications/calculator/CalculatorView.qml
        applications/gallery/GalleryView.qml
        applications/system/SystemToolsView.qml
        applications/system/ProductivityView.qml
)

target_include_directories(nexaris-shell PRIVATE services/system)

target_link_libraries(nexaris-shell PRIVATE
    Qt6::Quick
    Qt6::QuickControls2
)

install(TARGETS nexaris-shell RUNTIME DESTINATION bin)

include(CTest)
if(BUILD_TESTING)
    find_package(Qt6 6.4 REQUIRED COMPONENTS Test)
    qt_add_executable(nexaris-system-tests
        tests/SystemBridgeTests.cpp
        services/system/SystemBridge.cpp
        services/system/SystemBridge.h
    )
    target_include_directories(nexaris-system-tests PRIVATE services/system)
    target_link_libraries(nexaris-system-tests PRIVATE Qt6::Core Qt6::Test)
    add_test(NAME nexaris-system-tests COMMAND nexaris-system-tests)
endif()
