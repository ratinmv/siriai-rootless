# 26P — iOS 26 Interface Port

26P is a separate rootless Theos project for exploring an iOS 26-inspired interface layer on iOS 15+.

## What this first port actually does

- Uses live `UIVisualEffectView` blur, not screenshots or static mockups.
- Adds a subtle composited highlight rim to standard UIKit navigation and tab bars.
- Hooks only standard `UINavigationBar` and `UITabBar` layout on a small allow-list of Apple apps.
- Keeps the original app content and controls interactive.

## Important compatibility boundary

Apple's native Liquid Glass implementation and iOS 26 system frameworks are not available to an iOS 15 process. This project therefore uses public UIKit/Core Animation APIs available on older iOS releases to create a live, background-reactive material. It is not Apple's exact renderer and cannot turn iOS 15 into iOS 26.

This initial release does **not** replace SpringBoard, the Lock Screen, Home Screen, Control Center, Notification Center, widgets, app icons, Dynamic Island, or system intelligence. Those are separate OS subsystems and require independent, version-specific work. No feature is described as implemented until it has code and device testing.

## Build

Run the GitHub Actions workflow **Build 26P rootless package** or build locally with Theos:

```sh
make clean
make package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=rootless
```

Target: rootless iOS 15.0+, arm64/arm64e.

## Testing

A successful CI compile verifies compilation and package structure only. Runtime testing is still required on each supported iOS version and device. Install only on a test device with a current backup; a system UI tweak can cause SpringBoard or app instability.

## Design references

- [Apple: Liquid Glass overview](https://developer.apple.com/documentation/technologyoverviews/liquid-glass)
- [Apple: Adopting Liquid Glass](https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass)
- [Apple Human Interface Guidelines: Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
