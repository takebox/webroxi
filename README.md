# Webroxi

[Webroxi](https://takebox.github.io/webroxi) is a truly independent web browser, using a novel engine based on web standards. Webroxi is a child application of the **Vinbox** desktop and operating system, running on Windows, Linux, macOS, and vinboxOS, sharing the same virtual filesystem (`vinbox_fs`) model as Manfil, Shemu, NTzshell, Teli, and Notevi.

> [!IMPORTANT]
> Webroxi is alpha software, so some websites won't work, and it will crash sometimes.
> When that happens, tell us! You can report a broken site from inside the browser.
> After a crash, you can read the crash report and decide whether to send it.
> Our [privacy policy](https://takebox.github.io/webroxi/privacy/) has the details.

## Features

We aim to build a complete, usable browser for the modern web.

Webroxi uses a [multi-process architecture](Documentation/ProcessArchitecture.md) with a main UI process,
WebContent renderer processes, and helper processes for tasks such as networking, image decoding, compositing and media.

Documents from different sites run in separate renderer processes, each sandboxed from the rest of the system.
Image decoding and network connections are done out of process, separately for each site, to be more robust against
malicious content.

At the moment, many core library support components are inherited from SerenityOS:

- LibWeb: Web rendering engine
- LibJS: JavaScript engine
- LibWasm: WebAssembly implementation
- LibCrypto/LibTLS: Cryptography primitives and Transport Layer Security
- LibHTTP: HTTP/1.1 client
- LibGfx: 2D Graphics Library, Image Decoding and Rendering
- LibUnicode: Unicode and locale support
- LibMedia: Audio and video playback
- LibCore: Event loop, OS abstraction layer
- LibIPC: Inter-process communication

## How do I run this?

Download the alpha release for Linux or macOS from [takebox.github.io/webroxi](https://takebox.github.io/webroxi/download/).

To build it yourself, see the [build instructions](Documentation/BuildInstructionsWebroxi.md).

Webroxi runs on Linux, macOS, Windows (with WSL2), and many other *Nixes, as well as natively on vinboxOS.

## How do I read the documentation?

Code-related documentation can be found in the [documentation](Documentation/) folder.

## Get in touch and participate!

Join [our Discord server](https://discord.gg/nvfjVJ4Svh) to participate in issue and development discussions.

Please read [Getting involved with Webroxi](Documentation/GettingStartedContributing.md) if you're new to Webroxi and want to help.

Before opening an issue, please see the [issue policy](CONTRIBUTING.md#issue-policy) and the [detailed issue-reporting guidelines](ISSUES.md).

The project participation guidelines can be found in [`CONTRIBUTING.md`](CONTRIBUTING.md).

## License

Webroxi is licensed under a 2-clause BSD license.
