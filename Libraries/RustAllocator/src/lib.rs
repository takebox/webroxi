/*
 * Copyright (c) 2026-present, the webroxi developers.
 *
 * SPDX-License-Identifier: BSD-2-Clause
 */

// Standalone Rust tests use the test harness allocator without linking the C++ runtime, so crates only depend on this
// one through an "allocator" feature that the CMake build enables.
#![cfg(not(test))]

use std::alloc::GlobalAlloc;
use std::alloc::Layout;

// Keep allocator selection in AK, including overrides used for memory profiling.
/// cbindgen:ignore
mod ffi {
    unsafe extern "C" {
        pub(super) fn webroxi_alloc(size: usize, alignment: usize) -> *mut u8;
        pub(super) fn webroxi_alloc_zeroed(size: usize, alignment: usize) -> *mut u8;
        pub(super) fn webroxi_realloc(pointer: *mut u8, old_size: usize, new_size: usize, alignment: usize)
        -> *mut u8;
        pub(super) fn webroxi_dealloc(pointer: *mut u8, alignment: usize);
    }
}

use ffi::{webroxi_alloc, webroxi_alloc_zeroed, webroxi_dealloc, webroxi_realloc};

struct webroxiAllocator;

#[global_allocator]
static WEBROXI_ALLOCATOR: webroxiAllocator = webroxiAllocator;

unsafe impl GlobalAlloc for webroxiAllocator {
    unsafe fn alloc(&self, layout: Layout) -> *mut u8 {
        unsafe { webroxi_alloc(layout.size(), layout.align()) }
    }

    unsafe fn alloc_zeroed(&self, layout: Layout) -> *mut u8 {
        unsafe { webroxi_alloc_zeroed(layout.size(), layout.align()) }
    }

    unsafe fn dealloc(&self, pointer: *mut u8, layout: Layout) {
        unsafe { webroxi_dealloc(pointer, layout.align()) };
    }

    unsafe fn realloc(&self, pointer: *mut u8, layout: Layout, new_size: usize) -> *mut u8 {
        unsafe { webroxi_realloc(pointer, layout.size(), new_size, layout.align()) }
    }
}
