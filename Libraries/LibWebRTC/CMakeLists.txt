build_rust_binary(
    MANIFEST_PATH Rust/Cargo.toml
    CRATE_NAME webroxi_webrtc
    BINARY_NAME webrtc-test
    OUTPUT_PATH_VAR WEBROXI_WEBRTC_TEST_BINARY
    FEATURES test-tools
)
