/*
 * Copyright (c) 2026-present, the webroxi developers.
 *
 * SPDX-License-Identifier: BSD-2-Clause
 */

#[cfg(feature = "allocator")]
extern crate webroxi_allocator;

#[path = "../../../RustDemangle.rs"]
mod rust_demangle;

#[path = "../../../RustPanic.rs"]
mod rust_panic;

#[cfg(test)]
mod ffi_test_stubs;

pub mod fetch;
pub mod html;
pub mod indexed_db;
pub mod infra;
pub mod mime_sniff;
pub mod web_extensions;
