/*
 * Copyright (c) 2026-present, the webroxi developers.
 *
 * SPDX-License-Identifier: BSD-2-Clause
 */

//! LibWebRTC: a thin webroxi-shaped faÃ§ade around the `webrtc` crate.

pub mod ipc;
#[cfg(feature = "test-tools")]
pub mod media;
pub mod peer;
pub mod service;
pub mod signal;
pub mod video;
pub mod video_sender;

pub(crate) use ipc::ipc_types;
pub use webrtc;
