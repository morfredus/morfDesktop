# morfDesktop

*Read in another language: **English** (this document) · [Français](README.fr.md).*

[![Version](https://img.shields.io/badge/version-0.1.0-blue)](CHANGELOG.md)
![C++](https://img.shields.io/badge/C%2B%2B-17-00599C?logo=cplusplus)
![Qt](https://img.shields.io/badge/Qt-6%20Quick-41CD52?logo=qt)
![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Linux-lightgrey)
![License](https://img.shields.io/badge/License-GPL--3.0--only-blue)

**morfDesktop controls the connected objects of the home from a terminal set in a room.**

It knows no vendor: everything goes through the morfIoT service, discovered on the local network
by its `iot_control` capability.

<img src="docs/terminal.png" alt="morfDesktop: a LED strip, a heater and a plug" width="260" />

## Use

Pick the room at the top; the terminal remembers it. If discovery does not reach this network,
type the morfIoT address in the settings (⚙).

```sh
morfdesktop --fullscreen
```

## Build

Qt 6 (Gui, Network, Qml, Quick, Quick Controls 2).

```sh
cmake --preset mingw        # or linux / linux-arm64
cmake --build --preset mingw
ctest --test-dir build-mingw
```

## Limits

- No Android package yet: nothing in the code is desktop-only, but the Android toolchain is still
  to be set up.
- Devices are configured in the morfIoT administration page, not here.

## License

GPL-3.0-only - © 2026 morfredus.
