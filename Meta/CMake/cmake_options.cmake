option(BUILD_SHARED_LIBS "Build shared libraries instead of static libraries" ON)

option(ENABLE_COMPILETIME_FORMAT_CHECK "Enable compiletime format string checks" ON)
option(ENABLE_UNDEFINED_SANITIZER "Enable undefined behavior sanitizer testing in gcc/clang" OFF)
option(UNDEFINED_BEHAVIOR_IS_FATAL "Make undefined behavior sanitizer errors non-recoverable" OFF)

option(ENABLE_ALL_THE_DEBUG_MACROS "Enable all debug macros to validate they still compile" OFF)

option(INCLUDE_WASM_SPEC_TESTS "Download and include the WebAssembly spec testsuite" OFF)
option(BUILD_BROWSER_TESTS_ONLY "Only build the tests that run the browser's own executables" OFF)

# The optimizing JIT for JavaScript generates code for x86-64 and AArch64 on Linux and macOS, and for x86-64 on Windows.
# Elsewhere, LibJS runs JavaScript in its interpreter alone.
if (((LINUX AND NOT ANDROID) OR APPLE) AND CMAKE_SYSTEM_PROCESSOR MATCHES "^(x86_64|AMD64|amd64|aarch64|arm64|ARM64)$")
    set(js_jit_default ON)
elseif (WIN32 AND CMAKE_SYSTEM_PROCESSOR MATCHES "^(x86_64|AMD64|amd64)$")
    set(js_jit_default ON)
else()
    set(js_jit_default OFF)
endif()
option(ENABLE_JS_JIT "Enable the optimizing JIT for JavaScript" ${js_jit_default})
option(ENABLE_VAAPI "Decode video through VA-API on Linux, which needs libva's headers to build" ON)

set(WEBROXI_CACHE_DIR "${PROJECT_BINARY_DIR}/../caches" CACHE PATH "Location of shared cache of downloaded files")
option(ENABLE_NETWORK_DOWNLOADS "Allow downloads of required files. If OFF, required files must already be present in WEBROXI_CACHE_DIR" ON)

option(ENABLE_CLANG_PLUGINS "Enable building with the Clang plugins" OFF)
option(ENABLE_CLANG_PLUGINS_INVALID_FUNCTION_MEMBERS "Enable detecting invalid function types as members of GC-allocated objects" OFF)

if ((LINUX AND NOT ANDROID) OR BSD)
    set(freedesktop_files_default ON)
else()
    set(freedesktop_files_default OFF)
endif()

option(ENABLE_GUI_TARGETS "Enable building GUI targets" ON)
option(WEBROXI_BUILD_QT "Build and bundle Qt with vcpkg on Linux" OFF)
option(ENABLE_INSTALL_HEADERS "Enable installing headers" ON)
option(ENABLE_INSTALL_FREEDESKTOP_FILES "Enable installing .desktop and .service files" ${freedesktop_files_default})
option(WEBROXI_ENABLE_CPPTRACE "Enable use of cpptrace as the default library for stacktraces. If not available falls back to backtrace.h" ON)
option(WEBROXI_ENABLE_UPDATE_CHECK "Check for newer releases of webroxi" ON)
option(WEBROXI_ENABLE_SPARKLE "Update the macOS app with Sparkle" ON)
if (NOT WEBROXI_ENABLE_UPDATE_CHECK)
    # Sparkle only installs the releases that the update check finds.
    set(WEBROXI_ENABLE_SPARKLE OFF)
endif()
option(WEBROXI_GENERATE_DSYM "Generate dSYM bundles for binaries and libraries (macOS only)" OFF)
option(WEBROXI_GENERATE_SYMBOL_FILES "Build with debug info and write the symbols of the installed executables to separate files" OFF)
option(WEBROXI_BASELINE_CPU_TARGET "Use a common CPU baseline for portable binaries and ccache sharing" OFF)

set(WEBROXI_BROWSER_NAME "webroxi" CACHE STRING "Name of the browser built around the webroxi engine")
if (WEBROXI_BROWSER_NAME STREQUAL "")
    set(WEBROXI_BROWSER_NAME "webroxi")
endif()

set(WEBROXI_VERSION "" CACHE STRING "Version of a release, such as 2026.46.0")
set(WEBROXI_BROWSER_VERSION "${PROJECT_VERSION}")

# Development builds have a bundle identifier of their own, so that macOS does not take them for copies of the release.
set(WEBROXI_BUNDLE_IDENTIFIER "org.webroxi.webroxi.Development")
if (NOT WEBROXI_VERSION STREQUAL "")
    set(WEBROXI_BROWSER_VERSION "${WEBROXI_VERSION}")
    set(WEBROXI_BUNDLE_IDENTIFIER "org.webroxi.webroxi")
endif()

# The stage of development that releases are in, if any, such as Alpha or Beta.
set(WEBROXI_RELEASE_STAGE "Alpha")

# Like other browsers, our Linux packages keep webroxi in a directory of its own.
set(WEBROXI_PACKAGE_INSTALL_PREFIX "/opt/webroxi")

option(ENABLE_ADDRESS_SANITIZER "Enable address sanitizer testing in gcc/clang" OFF)
option(ENABLE_MEMORY_SANITIZER "Enable memory sanitizer testing in gcc/clang" OFF)
option(ENABLE_THREAD_SANITIZER "Enable thread sanitizer testing in gcc/clang" OFF)
option(ENABLE_FUZZERS "Build fuzzing targets" OFF)
option(ENABLE_FUZZERS_LIBFUZZER "Build fuzzers using Clang's libFuzzer" OFF)
option(ENABLE_FUZZERS_OSSFUZZ "Build OSS-Fuzz compatible fuzzers" OFF)
option(WEBROXI_ENABLE_CCACHE "Compile through ccache when it is installed" ON)
set(LAGOM_USE_LINKER "" CACHE STRING "The linker to use (e.g. lld, mold) instead of the system default")
set(LAGOM_LINK_POOL_SIZE "" CACHE STRING "The maximum number of parallel jobs to use for linking")
option(WEBROXI_ENABLE_LTO "Enable link-time optimization" OFF)
option(ENABLE_LAGOM_COVERAGE_COLLECTION "Enable code coverage instrumentation for lagom binaries in clang" OFF)

if (ENABLE_FUZZERS_LIBFUZZER)
    # With libfuzzer, we need to avoid a duplicate main() linker error giving false negatives
    set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY CACHE STRING "Type of target to use for try_compile()" FORCE)
endif()

include(${CMAKE_CURRENT_LIST_DIR}/lagom_install_options.cmake)
