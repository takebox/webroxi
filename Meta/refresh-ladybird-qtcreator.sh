#!/bin/sh

set -e

if [ -z "$WEBROXI_SOURCE_DIR" ]
then
    WEBROXI_SOURCE_DIR="$(git rev-parse --show-toplevel)"
    echo "webroxi root not set. This is fine! Other scripts may require you to set the environment variable first, e.g.:"
    echo "    export WEBROXI_SOURCE_DIR=${WEBROXI_SOURCE_DIR}"
fi

cd "${WEBROXI_SOURCE_DIR}"

find . \( \
        -name Base \
        -o -name Patches \
        -o -name Ports \
        -o -name Root \
        -o -name Build \
    \) -prune \
    -o \( \
        -name '*.ipc' \
        -o -name '*.cpp' \
        -o -name '*.idl' \
        -o -name '*.c' \
        -o -name '*.h' \
        -o -name '*.in' \
        -o -name '*.css' \
        -o -name '*.cmake' \
        -o -name '*.json' \
        -o -name 'CMakeLists.txt' \
    \) \
    -print > webroxi.files
find Build/release/ \( \
        -name '*.cpp' \
        -o -name '*.idl' \
        -o -name '*.h' \
    \) \
    -print >> webroxi.files  # Append
