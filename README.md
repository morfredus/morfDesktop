# morfDesktop

*Read in another language: **English** (this document) · [Français](README.fr.md).*

[![Version](https://img.shields.io/badge/version-0.5.0-blue)](CHANGELOG.md)
![C++](https://img.shields.io/badge/C%2B%2B-17-00599C?logo=cplusplus)
![Qt](https://img.shields.io/badge/Qt-6%20Quick-41CD52?logo=qt)
![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Linux%20%7C%20Android-lightgrey)
![License](https://img.shields.io/badge/License-GPL--3.0--only-blue)

**morfDesktop controls the connected objects of the home from a terminal set in a room.**

It knows no vendor: everything goes through the morfIoT service, discovered on the local network
by its `iot_control` capability.

<img src="docs/terminal.png" alt="morfDesktop: a LED strip, a heater and a plug" width="260" /> <img src="docs/terminal-capteurs.png" alt="morfDesktop: detectors with their status dot and a camera" width="260" />

*Screenshots taken with demonstration data. The interface is in French.*

## What the cards show

Each card only offers what the device can do, and is as tall as its content: switch, brightness,
white and colour of a lamp, heating setpoint, temperature and humidity of a probe, latest image,
motion count and battery of a camera. For a camera, you can refresh the image, pick the latest one
or the latest event one, and open the live view in the browser. The scenes and ambiances of a light are in a drop-down
list.

Sensors and cameras carry a status dot:

| Dot | Meaning |
|---|---|
| green | online, all good |
| orange | low battery, fault, end of life or muted siren |
| red | alarm, or offline |


## Use

Pick the room at the top; the terminal remembers it. If discovery does not reach this network,
type the morfIoT address in the settings (⚙).
At launch, the last morfIoT that answered is tried at once; an animation shows the search while
nothing answers.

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

## Android

Each release carries the APK (arm64, Android 9 and later), built by CI: download it on the phone
and allow the install from that source. It also builds on Ubuntu, WSL included, signed there with a
test key (not compatible with the released one: uninstall before switching from one to the other):

```bash
sudo apt install openjdk-17-jdk-headless python3-venv ninja-build cmake unzip
bash scripts/android/setup-wsl.sh     # once, about 5 GB
bash scripts/android/build-apk.sh     # produces ~/android/morfDesktop.apk
```

Enable USB debugging on the phone, then install with `adb install -r morfDesktop.apk`. For a
terminal left on its charger, the developer option "Stay awake" keeps the screen on.

## Limits

- The Android package is not part of the releases: build it yourself, it is signed with a test key.
- Devices are configured in the morfIoT administration page, not here.

## License

GPL-3.0-only - © 2026 morfredus.
