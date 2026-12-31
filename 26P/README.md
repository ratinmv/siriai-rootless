# 26P — iOS 26-style Feature Port (build revision)

26P is a rootless jailbreak tweak for iOS 15+ that recreates selected modern iOS visual behaviours with UIKit APIs available on older releases. It is an actual runtime tweak, not a screenshot or static mockup.

## Features in this build

- Live translucent material on navigation bars, tab bars, and toolbars.
- Transparent bar backgrounds so the blur layer is visible instead of hidden behind an opaque system background.
- Optional glass-like rim highlights.
- Rounded search fields.
- Optional subtle Home Screen icon shadow polish (SpringBoard).
- Per-feature and per-app switches.
- Settings preference pane with a built-in Setup Tutorial and confirmation-protected Respring button.
- Preference-change notification so settings changes are broadcast immediately; a respring is recommended after changing injected UI settings.

## Settings and tutorial

Open **Settings → 26P**. Enable 26P, choose the visual effects, and select supported apps. Tap **Setup Tutorial** for the installation and usage walkthrough. Tap **Respring** after changing the injection or app-support options.

## Supported process targets

SpringBoard, Settings, Safari, Messages, Phone, Photos, and Music. Actual visible elements depend on the app's UIKit hierarchy and the installed iOS version.

## Important platform limits

This is not Apple's native iOS 26 and cannot load iOS 26-only frameworks or reproduce every private system service. Features such as the complete Lock Screen, Control Center, notification engine, widgets, app switcher, and native Liquid Glass compositor require deeper OS-specific implementations and are not claimed as implemented by this build.

## Build

```sh
make clean
make package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=rootless
```

Target: rootless iOS 15.0+, arm64/arm64e.

## Testing

CI compilation and package inspection do not prove runtime stability. Test on a backed-up test device. If a bar becomes unreadable, disable the relevant effect or app in Settings → 26P and respring. A system UI tweak can cause instability on unsupported firmware.
