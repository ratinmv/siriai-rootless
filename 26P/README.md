# 26P — iOS 26 Feature Port

26P is an experimental rootless tweak project that ports selected iOS 26-inspired behaviours to iOS 15+ using APIs available on the older operating system.

## Included in this build

- Live UIKit blur material on navigation and tab bars (not static screenshots).
- Optional glass edge highlight.
- Per-app switches for SpringBoard, Settings, Safari, Messages, Phone, Photos, and Music.
- A master enable switch.
- A Settings pane registered with PreferenceLoader.
- A confirmation-protected Respring action.

## Settings

Open Settings and find **26P**. Toggle features and app support, then use **Respring** to restart SpringBoard. Respring restarts the Home Screen process; it is not a full device reboot.

## Compatibility limits

This is not a complete iOS 26 conversion. Apple's native Liquid Glass renderer, iOS 26-only frameworks, private system services, and hardware-dependent features are not available on iOS 15. Home Screen redesign, Lock Screen, Control Center, notifications, widgets, app switcher, and other system subsystems need separate implementations and device-specific testing. Do not assume a feature is supported merely because a setting exists.

## Build

Run **Build 26P rootless package** in GitHub Actions or build locally:

```sh
make clean
make package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=rootless
```

Target: rootless iOS 15.0+, arm64/arm64e.

## Safety and testing

A successful CI build verifies compilation and package structure only. Runtime testing is still required on each iOS version and device. Install only on a test device with a current backup. System UI tweaks can make SpringBoard or Settings unstable.
