# iOS 26.7.5 Complete

Rootless Sileo package project for an iOS 26.7.5-inspired interface experience on iPod touch 7 (iPod9,1 / A2178 / N112AP), running iOS 15.8.8.

## Package identity

- Debian package: `com.ratinmv.ios26-complete`
- Display name: `iOS 26.7.5 Complete`
- Initial version: `0.1.0`
- Package format: rootless `.deb`
- Target architecture: `iphoneos-arm64`
- Target firmware range: iOS 15.x

## Engineering scope

The project aims to implement compatible, device-appropriate interface customizations across the Home Screen, Lock Screen, Control Center, Settings presentation, notifications, app-switching presentation, status bar styling, wallpapers and visual effects.

Each feature must be implemented and tested individually. Features that require unavailable iOS 26 system frameworks, private services, or unsupported hardware behavior must be clearly marked unsupported rather than simulated as working.

## Safety and compatibility

- This package does not replace iOS, its kernel, boot chain, or firmware.
- It must not overwrite Apple system binaries or modify the boot process.
- Keep changes rootless and confined to package-owned files and supported tweak mechanisms.
- Do not install on a device unless its jailbreak and rootless environment are confirmed compatible.
- Keep an uninstall path and avoid destructive package scripts.
- Back up the device before testing any system-interface tweak.

## Build

The repository CI workflow builds the Debian archive from this directory. The resulting package is an early packaging artifact, not a complete iOS 26 implementation.

## Status

Scaffold only. The current Debian archive contains package metadata and documentation, not an active SpringBoard tweak or implemented iOS 26 interface features. The archive is therefore a packaging proof, not a finished user-facing port. Feature implementation remains outstanding; device testing is not required to write that code, but compatibility claims must remain unverified until tested.
