# 27setin

A rootless jailbreak tweak that applies an iOS 27-inspired appearance to the **existing Apple Settings app** on iOS 15.8 and later.

## Current implementation

- Injects only into `com.apple.Preferences`.
- Keeps Apple's Settings app, native navigation controllers, preference panes, and system actions.
- Applies a dynamic blue/indigo tint by default.
- Adds a UIKit translucent material layer behind native preference tables by default.
- Uses UIKit material APIs available on iOS 15.

## Build

This directory is a standalone Theos tweak project:

```sh
cd 27setin
make package
```

Theos must be configured for a rootless jailbreak toolchain.

## Compatibility and scope

This is an initial visual compatibility layer, not a complete recreation of every future iOS 27 Settings feature. Existing settings remain functional because the tweak decorates Apple's native controllers rather than replacing them.

A setting is only fully functional when the installed iOS version, device hardware, and Apple's underlying service support it. iOS 27-only APIs, newer hardware features, and unavailable Apple services cannot be made real on iOS 15 by drawing a matching screen. Such entries must not be shown as working controls.

The uploaded screenshots are the visual direction: compact native Settings rows, familiar Apple navigation, clean grouped panels, and light/dark appearance. Further work should add panes incrementally and bind each control to a verified iOS 15-compatible system preference or API.
