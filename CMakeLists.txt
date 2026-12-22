cmake_minimum_required(VERSION 3.24)
project(AppearanceStudio LANGUAGES CXX)

find_package(CabbirdSDK 1.6.1 CONFIG REQUIRED)
include(FetchContent)
set(JSON_BuildTests OFF)
set(JSON_Install OFF)
FetchContent_Declare(nlohmann_json
    URL https://github.com/nlohmann/json/releases/download/v3.11.3/json.tar.xz
    URL_HASH SHA256=d6c65aca6b1ed68e7a182f4757257b107ae403032760ed6ef121c9d55e81757d
    DOWNLOAD_EXTRACT_TIMESTAMP TRUE)
FetchContent_MakeAvailable(nlohmann_json)

set(manifest_path "${CMAKE_CURRENT_SOURCE_DIR}/manifest.json")
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${manifest_path}")
file(READ "${manifest_path}" manifest_json)
foreach(field IN ITEMS id name author version)
    string(JSON plugin_${field} GET "${manifest_json}" "${field}")
endforeach()
configure_file(plugin_identity.hpp.in generated/plugin_identity.hpp @ONLY)

cabbird_add_plugin(AppearanceStudio
    SOURCES plugin.cpp runtime.cpp world.cpp world_dorm.cpp world_wardrobe.cpp
    MANIFEST "${manifest_path}"
    PACKAGE_NAME AppearanceStudio)
target_include_directories(AppearanceStudio PRIVATE vendor "${CMAKE_CURRENT_BINARY_DIR}/generated")
target_link_libraries(AppearanceStudio PRIVATE nlohmann_json::nlohmann_json)
target_compile_options(AppearanceStudio PRIVATE /utf-8)
install(FILES LICENSE nlohmann-json-LICENSE.txt
    DESTINATION Cabbird/plugins/AppearanceStudio COMPONENT PluginRuntime)
