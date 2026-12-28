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

pub mod dnssec;
pub mod ffi;
pub mod message;
pub mod resolver;
pub mod transport;
