cmake_minimum_required(VERSION 3.21)

# =============================================================================
#  morfDesktop - terminal de commande des objets connectes.
#
#  Client PUR de morfIoT (decouvert par la capacite "iot_control"). Qt Quick :
#  un meme code sous Windows, Linux, Raspberry Pi et, plus tard, Android.
# =============================================================================

file(STRINGS "${CMAKE_CURRENT_SOURCE_DIR}/VERSION" MORFDESKTOP_VERSION_FROM_FILE LIMIT_COUNT 1)
string(STRIP "${MORFDESKTOP_VERSION_FROM_FILE}" MORFDESKTOP_VERSION_FROM_FILE)
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/VERSION")

project(morfDesktop VERSION "${MORFDESKTOP_VERSION_FROM_FILE}" LANGUAGES CXX)

# Windows : executable, DLL et tests regroupes dans <build>/app (meme disposition pour tout le parc).
if(WIN32)
    set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/app")
endif()

include("${CMAKE_CURRENT_SOURCE_DIR}/third_party/morf/morfdeploy/record_compile.cmake")
morf_enable_compile_recording()

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

find_package(Qt6 REQUIRED COMPONENTS Gui Network Qml Quick QuickControls2)
add_subdirectory(third_party/morf/beacon)

add_library(morfdesktop_core STATIC src/Backend.cpp src/Backend.h src/DeviceModel.h)
target_include_directories(morfdesktop_core PUBLIC src)
target_link_libraries(morfdesktop_core PUBLIC Qt6::Network Qt6::Qml)

add_executable(morfDesktop WIN32 src/main.cpp qml/qml.qrc)
target_link_libraries(morfDesktop PRIVATE morfdesktop_core morfBeacon::morfBeacon
                      Qt6::Gui Qt6::Quick Qt6::QuickControls2)
target_compile_definitions(morfDesktop PRIVATE MORFDESKTOP_VERSION="${PROJECT_VERSION}")

install(TARGETS morfDesktop RUNTIME DESTINATION bin)
morf_record_target_build(morfDesktop "morfDesktop")

enable_testing()
add_executable(morfdesktop_backend_test test/backend-test.cpp)
target_link_libraries(morfdesktop_backend_test PRIVATE morfdesktop_core)
add_test(NAME backend COMMAND morfdesktop_backend_test)
