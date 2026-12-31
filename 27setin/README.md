# 27setin

27setin is a rootless jailbreak customization project for iOS 15.8+. Its goal is a unified Settings-style control surface with appearance preferences that apply beyond the Settings app.

## Current implementation

- A PreferenceLoader entry named 27setin inside Apple's Settings app.
- A custom category hierarchy for the requested Settings sections.
- A system-wide UIKit appearance layer loaded into UIKit processes by the jailbreak tweak loader.
- Global window tint customization.
- A per-window light/dark appearance override.
- A Liquid Glass intensity slider that maps UIKit blur-effect requests to ultra-thin, regular, or thick system materials.
- Darwin notifications propagate preference changes to running app processes.
- Preferences are saved in /var/mobile/Library/Preferences/com.ratin.27setin.plist.

## Important scope limits

This is **not yet a literal replacement of Apple's entire Settings application or its private root navigation controller**. The PreferenceLoader pane remains the current control surface. Replacing the protected native Settings root requires additional version-specific private Preferences integration and must be validated on-device before being treated as complete.

The glass slider affects UIKit effects created through UIBlurEffect. It does not reproduce Apple's newer native Liquid Glass engine, alter every private SpringBoard material, or guarantee that every third-party app uses the same blur API. Tint and interface-style overrides are also subject to app-specific overrides and iOS restrictions.

The category pages contain descriptive entries for many Apple settings. Those entries are not functional system controls unless explicitly implemented and connected to a supported preference domain or native Settings controller. 27setin does not claim that informational rows change Wi-Fi, accounts, privacy permissions, passcodes, cellular plans, or other protected settings.

Features requiring newer iOS versions, hardware, Apple Intelligence services, or unavailable private entitlements cannot be enabled on iOS 15 merely by recreating their screens.

## Build

From this directory, run:

    make package

The GitHub Actions workflow builds the rootless Debian package and uploads it as an artifact when compilation succeeds.

## Installation caution

This is jailbreak-level system software. Test on a device with a recovery path, and keep a way to disable or uninstall the tweak if an app becomes unstable.
