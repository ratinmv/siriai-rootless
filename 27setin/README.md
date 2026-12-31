# 27setin

A rootless jailbreak tweak that extends the existing Apple Settings app with an iOS 27-inspired hierarchy and appearance. It does not install a second Settings application.

## Included in version 0.2.0

- PreferenceLoader entry named 27setin, visible inside the native Settings app.
- A custom category page for every top-level section in the supplied iOS 27 outline.
- Subpage lists for Apple Account, General, Accessibility, Appearance, Siri, Camera, Privacy & Security, Apps, and the other requested categories.
- Working 27setin appearance preferences: Liquid Glass material, tinted Settings, and a dark appearance override.
- Preferences are saved in /var/mobile/Library/Preferences/com.ratin.27setin.plist.
- The tweak injects only into com.apple.Preferences.
- Existing Apple Settings controllers and system-owned preference panes are not replaced.

## Build

From this directory, run:

    make package

The build requires Theos, a rootless iOS toolchain, and an iOS SDK. The GitHub Actions workflow .github/workflows/build-27setin.yml builds the package and uploads a Debian artifact.

## Compatibility

The category hierarchy is a visual/navigation framework. Its descriptive rows do not pretend to change system settings. Existing settings remain controlled by Apple's native iOS 15 preference panes.

The three 27setin appearance switches are real tweak preferences. Other rows are informational placeholders until connected to a verified iOS 15-compatible preference domain, public API, or native Settings pane.

Features requiring iOS versions newer than 15, newer hardware, Apple Intelligence services, or unavailable private entitlements cannot be made functional on iOS 15 by reproducing their screens. Examples include newer Siri/Apple Intelligence functions, Visual Intelligence, newer camera hardware controls, and future-only privacy services.

## Safety and stability

The tweak avoids replacing the Settings application, changing passcodes, modifying account credentials, or silently changing privacy permissions. Unsupported settings are not represented as working controls. Test on a device with a recovery path before installing any jailbreak package.
