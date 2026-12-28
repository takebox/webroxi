include(${CMAKE_CURRENT_LIST_DIR}/utils.cmake)

# webroxi_generate_export_header(name fs_name [BASE_NAME base])
#
# BASE_NAME names the export header's macros after a library other than the target, for a target that compiles the
# objects of a library, as LibJSObjects compiles LibJS's.
function(webroxi_generate_export_header name fs_name)
    cmake_parse_arguments(PARSE_ARGV 2 EXPORT_HEADER "" "BASE_NAME" "")
    # Temporary helper to allow libraries to opt-in to using X_API macros
    # to export symbols required by external consumers. This allows the codebase
    # to gradually slowly migrate instead of an all-or-nothing approach.
    if (NOT WIN32)
        target_compile_options(${name}
            PRIVATE
                "$<$<COMPILE_LANGUAGE:CXX>:-fvisibility=hidden>"
                "$<$<COMPILE_LANGUAGE:C>:-fvisibility=hidden>"
        )
    else()
        set_target_properties(${name} PROPERTIES WINDOWS_EXPORT_ALL_SYMBOLS OFF)
    endif()
    include(GenerateExportHeader)
    string(TOUPPER ${fs_name} fs_name_upper)
    set(base_name "")
    if (EXPORT_HEADER_BASE_NAME)
        set(base_name BASE_NAME ${EXPORT_HEADER_BASE_NAME})
    endif()
    generate_export_header(${name} ${base_name} EXPORT_MACRO_NAME ${fs_name_upper}_API EXPORT_FILE_NAME "Export.h")
    # NB: The IPC compiler exports the codecs it generates for the library with this.
    set_target_properties(${name} PROPERTIES WEBROXI_EXPORT_MACRO ${fs_name_upper}_API)
endfunction()

# What the objects of every library are compiled and linked with, whether the library is a target of its own or an
# object library another one takes in: the clang plugin, AK, and the warnings of the platform.
function(webroxi_library_setup name)
    target_link_libraries(${name} PUBLIC GenericClangPlugin)
    if ((APPLE AND NOT IOS) OR (LINUX AND NOT ANDROID))
        target_compile_options(${name} PRIVATE $<$<COMPILE_LANG_AND_ID:CXX,Clang,AppleClang>:-Wexit-time-destructors>)
    endif()

    if (NOT "${name}" STREQUAL "AK")
        target_link_libraries(${name} PRIVATE AK)
    endif()
endfunction()

# The headers of Libraries/Lib${library}, for whatever consumes an installed Lagom through the target.
function(webroxi_install_library_headers name library)
    # FIXME: Clean these up so that we don't need so many include dirs
    if (ENABLE_INSTALL_HEADERS)
        target_include_directories(${name} INTERFACE
                $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/Services>
                $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/Libraries>
                $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}/Services>
        )
        install(
                DIRECTORY "${WEBROXI_SOURCE_DIR}/Libraries/Lib${library}"
                COMPONENT Lagom_Development
                DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}
                FILES_MATCHING PATTERN "*.h"
        )
    endif()
endfunction()

function(webroxi_generate_dsym target_name)
    if (APPLE AND WEBROXI_GENERATE_DSYM)
        add_custom_command(TARGET ${target_name} POST_BUILD
            COMMAND dsymutil -o "$<TARGET_FILE:${target_name}>.dSYM" "$<TARGET_FILE:${target_name}>"
            COMMENT "Generating dSYM for ${target_name}"
        )
    endif()
endfunction()

if (WIN32 AND BUILD_SHARED_LIBS)
    # Executable link commands also deploy runtime DLLs, including vcpkg's app-local dependencies.
    # They share an output directory, so concurrent deployments can open a DLL while another writes it.
    set_property(GLOBAL APPEND PROPERTY JOB_POOLS windows_dll_deployment=1)
endif()

function(webroxi_copy_runtime_dlls target_name)
    if (WIN32 AND BUILD_SHARED_LIBS)
        set_property(TARGET ${target_name} PROPERTY JOB_POOL_LINK windows_dll_deployment)
        add_custom_command(TARGET ${target_name} POST_BUILD
            COMMAND ${CMAKE_COMMAND}
                -E copy_if_different
                $<TARGET_RUNTIME_DLLS:${target_name}>
                $<TARGET_FILE_DIR:${target_name}>
            COMMAND_EXPAND_LISTS
        )
    endif()
endfunction()

# https://learn.microsoft.com/en-us/cpp/build/reference/subsystem-specify-subsystem?view=msvc-170
# Add /SUBSYSTEM:WINDOWS linker flag and defines the default WinMain. This makes the executable target not launch with a console
function(webroxi_subsystem_windows target_name)
    if(WIN32)
        set_target_properties(${target_name} PROPERTIES
            WIN32_EXECUTABLE TRUE
            LINK_FLAGS "/ENTRY:mainCRTStartup"
        )
    endif()
endfunction()

function(webroxi_windows_bin target_name)
    cmake_parse_arguments(LAGOM_WINDOWS_BIN "CONSOLE" "MANIFEST" "" ${ARGN})
    webroxi_copy_runtime_dlls(${target_name})
    if (WIN32)
        set(manifest "${WEBROXI_SOURCE_DIR}/Meta/CMake/utf8-code-page.manifest")
        if (LAGOM_WINDOWS_BIN_MANIFEST)
            set(manifest "${LAGOM_WINDOWS_BIN_MANIFEST}")
        endif()
        target_sources(${target_name} PRIVATE "${manifest}")
    endif()
    if (NOT LAGOM_WINDOWS_BIN_CONSOLE)
        webroxi_subsystem_windows(${target_name})
    else()
        set_target_properties(${target_name} PROPERTIES
            WIN32_EXECUTABLE FALSE
        )
    endif()
endfunction()

function(webroxi_delay_load target_name)
    if (NOT WIN32)
        return()
    endif()
    set(visibility PRIVATE)
    if (NOT BUILD_SHARED_LIBS)
        set(visibility INTERFACE)
    endif()
    target_link_libraries(${target_name} ${visibility} delayimp.lib)
    foreach (library IN LISTS ARGN)
        target_link_options(${target_name} ${visibility} "/DELAYLOAD:${library}")
    endforeach()
endfunction()

function(webroxi_bin name)
    add_executable(${name} ${SOURCES} ${GENERATED_SOURCES})
    add_executable(Lagom::${name} ALIAS ${name})
    target_link_libraries(${name} PUBLIC GenericClangPlugin)
    webroxi_windows_bin(${name})
    webroxi_generate_dsym(${name})
    install(
            TARGETS ${target_name}
            EXPORT LagomTargets
            RUNTIME #
            COMPONENT Lagom_Runtime
            LIBRARY #
            COMPONENT Lagom_Runtime
            NAMELINK_COMPONENT Lagom_Development
            ARCHIVE #
            COMPONENT Lagom_Development
            INCLUDES #
            DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}
    )
    webroxi_generated_sources(${name})
endfunction()

function(webroxi_lib name fs_name)
    cmake_parse_arguments(PARSE_ARGV 2 WEBROXI_LIB "EXPLICIT_SYMBOL_EXPORT" "TYPE" "")
    string(REPLACE "Lib" "" library ${name})
    if (NOT WEBROXI_LIB_TYPE)
        set(WEBROXI_LIB_TYPE "")
    endif()

    add_library(${name} ${WEBROXI_LIB_TYPE} ${SOURCES} ${GENERATED_SOURCES})
    set_target_properties(
            ${name} PROPERTIES
            VERSION "${PROJECT_VERSION}"
            SOVERSION "${PROJECT_VERSION_MAJOR}"
            EXPORT_NAME ${library}
            OUTPUT_NAME lagom-${fs_name}
    )
    target_link_libraries(${name} PRIVATE ${LIBS})
    webroxi_library_setup(${name})

    if (NOT WEBROXI_LIB_TYPE STREQUAL "STATIC")
        webroxi_generate_dsym(${name})
    endif()

    webroxi_install_library_headers(${name} ${library})
    add_lagom_library_install_rules(${name} ALIAS_NAME ${library})
    webroxi_generated_sources(${name})
    if (WEBROXI_LIB_EXPLICIT_SYMBOL_EXPORT)
        webroxi_generate_export_header(${name} ${fs_name})
    endif()
    if (ENABLE_INSTALL_HEADERS AND WEBROXI_LIB_EXPLICIT_SYMBOL_EXPORT)
        install(FILES "${CMAKE_CURRENT_BINARY_DIR}/Export.h" DESTINATION "${CMAKE_INSTALL_INCLUDEDIR}/${name}")
    endif()
endfunction()

function(webroxi_test test_src sub_dir)
    cmake_parse_arguments(PARSE_ARGV 2 WEBROXI_TEST "NO_TEST" "CUSTOM_MAIN;NAME" "LIBS")
    if (NOT WEBROXI_TEST_NAME)
        get_filename_component(WEBROXI_TEST_NAME ${test_src} NAME_WE)
    endif()
    if (NOT WEBROXI_TEST_CUSTOM_MAIN)
        set(WEBROXI_TEST_CUSTOM_MAIN "$<TARGET_OBJECTS:LibTestMain>")
    endif()
    add_executable(${WEBROXI_TEST_NAME} ${test_src})
    target_link_libraries(${WEBROXI_TEST_NAME} PRIVATE AK LibCore LibFileSystem LibTest ${WEBROXI_TEST_CUSTOM_MAIN} ${WEBROXI_TEST_LIBS})
    webroxi_windows_bin(${WEBROXI_TEST_NAME} CONSOLE)
    webroxi_generate_dsym(${WEBROXI_TEST_NAME})

    if (NOT WEBROXI_TEST_NO_TEST)
        add_test(
            NAME ${WEBROXI_TEST_NAME}
            COMMAND ${WEBROXI_TEST_NAME}
            WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR}
        )
    endif()
endfunction()

function(webroxi_python_test test_src)
    cmake_parse_arguments(PARSE_ARGV 1 WEBROXI_TEST "" "NAME;TIMEOUT;PYTHON_EXECUTABLE" "ARGS;ENVIRONMENT")
    if (NOT WEBROXI_TEST_NAME)
        get_filename_component(WEBROXI_TEST_NAME ${test_src} NAME_WE)
    endif()
    if (NOT DEFINED WEBROXI_TEST_TIMEOUT)
        set(WEBROXI_TEST_TIMEOUT 120)
    endif()
    if (NOT WEBROXI_TEST_PYTHON_EXECUTABLE)
        set(WEBROXI_TEST_PYTHON_EXECUTABLE "${Python3_EXECUTABLE}")
    endif()
    list(PREPEND WEBROXI_TEST_ENVIRONMENT "WEBROXI_SOURCE_DIR=${WEBROXI_SOURCE_DIR}")

    get_filename_component(test_src "${test_src}" ABSOLUTE BASE_DIR "${CMAKE_CURRENT_SOURCE_DIR}")

    add_test(
        NAME ${WEBROXI_TEST_NAME}
        COMMAND "${WEBROXI_TEST_PYTHON_EXECUTABLE}" "${test_src}" ${WEBROXI_TEST_ARGS}
    )
    set_tests_properties(${WEBROXI_TEST_NAME} PROPERTIES
        TIMEOUT "${WEBROXI_TEST_TIMEOUT}"
        ENVIRONMENT "${WEBROXI_TEST_ENVIRONMENT}"
    )
endfunction()

# Each library's sources are added directly to its test executable.
function(webroxi_test_suite sub_dir)
    string(REPLACE "/" "" suite_name "Test${sub_dir}")
    webroxi_test("" "${sub_dir}" NAME "${suite_name}" ${ARGN})
endfunction()

function(webroxi_utility name)
    cmake_parse_arguments(WEBROXI_UTILITY "" "" "SOURCES;LIBS" ${ARGN})

    add_executable("${name}" ${WEBROXI_UTILITY_SOURCES})
    target_link_libraries("${name}" PRIVATE AK LibCore ${WEBROXI_UTILITY_LIBS})
    webroxi_windows_bin(${name} CONSOLE)
    webroxi_generate_dsym(${name})
endfunction()

if (NOT TARGET webroxi_codegen_accumulator)
    # Meta target to run all code-gen steps in the build.
    add_custom_target(webroxi_codegen_accumulator)
endif()
