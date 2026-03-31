cmake_minimum_required(VERSION 3.18.1)

project("native_pty")

add_library(
    native_pty
    SHARED
    native_pty.c
)

# In Android NDK, JNI headers are already included in the toolchain
# Just link against log library
target_link_libraries(
    native_pty
    log
)
