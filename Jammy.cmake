# The old imaging tree (7bd1d4b) held sources as sibling submodules.
# Keep those names in the build tree for the codecs' relative includes.
include(FetchContent)
if(NOT CMAKE_SYSTEM_NAME STREQUAL "Linux" OR CMAKE_CROSSCOMPILING)
    message(FATAL_ERROR "Build these imaging ports inside native Linux")
endif()
if(LINUX_BASELINE_BUILD)
    execute_process(COMMAND getconf GNU_LIBC_VERSION OUTPUT_VARIABLE libc OUTPUT_STRIP_TRAILING_WHITESPACE)
    if(NOT libc STREQUAL "glibc 2.35")
        message(FATAL_ERROR "Use tool/jammy/enter for the Jammy baseline (found ${libc})")
    endif()
endif()
get_filename_component(workspace "${CMAKE_CURRENT_LIST_DIR}/../.." ABSOLUTE)
set(config "${workspace}/operating_system/operating_system-linux/configuration")
set(PORT_RUNTIME_OUTPUT "${CMAKE_BINARY_DIR}/output" CACHE PATH "Imaging shared library directory")
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY "${PORT_RUNTIME_OUTPUT}")
set(CMAKE_BUILD_WITH_INSTALL_RPATH TRUE)
set(CMAKE_INSTALL_RPATH "$ORIGIN")
set(OPERATING_SYSTEM_LOWERED_NAME linux)
set(LINUX TRUE)
foreach(platform WIN32 __ANDROID__ __BSD__ __SUNOS__ __HAIKU__)
    set(${platform} FALSE)
endforeach()
add_compile_definitions(__LINUX__)
find_package(ZLIB REQUIRED)
function(imaging_source name revision checksum)
    FetchContent_Declare(${name}
        URL "https://codeload.github.com/cpp-port/${name}/tar.gz/${revision}"
        URL_HASH "SHA256=${checksum}"
        SOURCE_DIR "${FETCHCONTENT_BASE_DIR}/${name}"
        SOURCE_SUBDIR ca2-fetch-only)
    FetchContent_MakeAvailable(${name})
    set(${name}_SOURCE_DIR "${${name}_SOURCE_DIR}" PARENT_SCOPE)
endfunction()

option(PORT_INSTALL_GLIBC_ONLY "Bundle non-glibc runtime dependencies with imaging" OFF)
function(imaging_install_runtime target)
    if(PORT_INSTALL_GLIBC_ONLY)
        find_program(PORT_PATCHELF patchelf REQUIRED)
        configure_file("${CMAKE_CURRENT_FUNCTION_LIST_DIR}/InstallRuntime.cmake.in"
            "${CMAKE_CURRENT_BINARY_DIR}/InstallRuntime.cmake" @ONLY)
        install(SCRIPT "${CMAKE_CURRENT_BINARY_DIR}/InstallRuntime.cmake")
    endif()
endfunction()
