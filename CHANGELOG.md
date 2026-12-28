# Changelog - morfDesktop

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and
[semantic versioning](https://semver.org/).

## [0.6.0] - 2026-12-29

### Added

- The application version, shown at the bottom of the settings dialog on every platform.

## [0.5.0] - 2026-12-25

### Added

- Cameras: refresh button, choice between the latest image and the latest event image, image time.
- A "Direct" button opening the live view of morfIoT (0.7.0) in the browser.

## [0.4.0] - 2026-12-25

### Added

- Scenes and ambiances of a light, in a drop-down list.
- A busy indicator while morfIoT is being searched.
- Android APK built by CI and attached to each release.

### Changed

- The last morfIoT that answered is remembered and tried at once; discovery still replaces it.

## [0.3.4] - 2026-12-25

### Fixed

- Unreadable display on a Pixel 10 Pro (PowerVR GPU) after a relaunch: the Android app no longer
  keeps compiled GPU programs on disk.

## [0.3.3] - 2026-12-25

### Fixed

- `build-apk.sh` no longer fails when two clones of the repository are built on the same machine.

## [0.3.2] - 2026-12-25

### Changed

- Documentation: what the cards and status dots show, Android in the platforms, new screenshots
  taken with demonstration data.

## [0.3.1] - 2026-12-25

### Changed

- Sensor and camera cards carry a status dot: green (online, all good), orange (low battery,
  fault, end of life, muted) or red (alarm or offline).

## [0.3.0] - 2026-12-25

### Added

- An application logo, used on Android, Windows and Linux.
- Detector cards show the alarm state and a low battery warning.

### Changed

- Each card is as tall as what it shows; camera thumbnails take the full card width.

## [0.2.1] - 2026-12-25

### Added

- Camera cards show the latest thumbnail, the motion count and the battery level.

### Fixed

- The Android package ships OpenSSL, without which HTTPS thumbnails could not load.

## [0.2.0] - 2026-12-25

### Added

- Android package (arm64, Android 9 and later), built in WSL with `scripts/android/setup-wsl.sh`
  and `scripts/android/build-apk.sh`. Tried on a Pixel 3 XL.

### Fixed

- The buttons of the settings dialog are in French.

## [0.1.0] - 2026-12-24

### Added

- First version: Qt Quick room terminal for morfIoT (switch, brightness, white temperature,
  colour, heating setpoint), remembered room, discovery through morfBeacon with a manual address
  fallback, full screen mode.
