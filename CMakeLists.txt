cmake_minimum_required(VERSION 3.15)
project(tool_empty_remover VERSION 1.0.0 LANGUAGES C)

# Set C standard
set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)

# Platform check
if(NOT WIN32)
    message(FATAL_ERROR "This project is Windows-only")
endif()

# Build for x86 (Win32) to match CLCL which is a 32-bit application
if(NOT CMAKE_GENERATOR_PLATFORM)
    set(CMAKE_GENERATOR_PLATFORM Win32)
endif()

# Set output directory
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)

# Include directories
include_directories(${CMAKE_SOURCE_DIR}/include)

# Source files
set(SOURCES
    src/tool_empty_remover.c
)

# Create DLL
add_library(tool_empty_remover SHARED
    ${SOURCES}
    src/tool_empty_remover.def
)

# Set DLL properties
set_target_properties(tool_empty_remover PROPERTIES
    PREFIX ""
    OUTPUT_NAME "tool_empty_remover"
    SUFFIX ".dll"
)

# Link libraries
target_link_libraries(tool_empty_remover
    user32
    kernel32
)

# Compiler options
if(MSVC)
    # Use Unicode
    target_compile_definitions(tool_empty_remover PRIVATE
        UNICODE
        _UNICODE
    )

    # Set warning level
    target_compile_options(tool_empty_remover PRIVATE
        /W4
        /WX-
    )

    # Runtime library (static to avoid VCRUNTIME dependency)
    set_property(TARGET tool_empty_remover PROPERTY
        MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>"
    )
endif()

# Installation
install(TARGETS tool_empty_remover
    RUNTIME DESTINATION bin
    LIBRARY DESTINATION bin
)
