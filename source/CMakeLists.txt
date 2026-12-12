cmake_minimum_required(VERSION 3.21)
project(ScreenHelm VERSION 1.0 LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_AUTOMOC ON)
find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Widgets Network Qml Quick QuickControls2)
add_executable(ClearOSD WIN32 LegacyLauncher.cpp app.rc)
qt_add_executable(ScreenHelm WIN32
    app/Application.cpp
    main.cpp
    app/Application.h
    brightness/BrightnessController.cpp
    brightness/BrightnessController.h
    brightness/core/DisplayTypes.h
    brightness/services/ConfigStore.cpp
    brightness/services/ConfigStore.h
    brightness/services/DisplayService.cpp
    brightness/services/DisplayService.h
    brightness/services/HotkeyManager.cpp
    brightness/services/HotkeyManager.h
    brightness/services/StartupManager.cpp
    brightness/services/StartupManager.h
    app.rc
)
if(WIN32)
    set_source_files_properties(app.rc PROPERTIES OBJECT_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/app.ico;${CMAKE_CURRENT_SOURCE_DIR}/app.manifest")
endif()
target_include_directories(ScreenHelm PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}")
qt_add_resources(ScreenHelm qml PREFIX "/" FILES
    Main.qml
    app.ico
    components/qmldir
    components/Theme.qml
    components/BrightnessPage.qml
    components/Caption.qml
    components/GammaSlider.qml
    components/HotkeyField.qml
    components/Icon.qml
    components/ProfileChip.qml
    components/SegmentedControl.qml
    components/UiButton.qml
    components/UiComboBox.qml
    components/UiSlider.qml
    components/UiSwitch.qml
    components/UiTextField.qml
)
target_compile_definitions(ScreenHelm PRIVATE NOMINMAX WIN32_LEAN_AND_MEAN)
target_link_libraries(ScreenHelm PRIVATE Qt6::Widgets Qt6::Network Qt6::Qml Qt6::Quick Qt6::QuickControls2 user32 gdi32)
if(MINGW)
    target_link_options(ScreenHelm PRIVATE -static-libgcc -static-libstdc++)
endif()
