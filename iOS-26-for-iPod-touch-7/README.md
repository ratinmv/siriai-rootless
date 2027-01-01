# iOS 26 for iPod touch 7

An experimental compatibility and interface project for the **iPod touch (7th generation)**, whose latest official iOS release is **iOS 15.8.8**.

## What this project is

The goal is to investigate how much of the iOS 26 experience can be brought to this device using:
- GitHub for source control and automated builds;
- Windows 11 as the development computer;
- the iPod touch connected by USB for supported installation and testing.

This is **not** an iOS 26 firmware port. The iPod touch 7 cannot boot Apple's iOS 26 firmware: it is not a supported device, and iOS system firmware is cryptographically signed. A GitHub repository cannot change the device's hardware support or make an unsigned modern IPSW boot.

## Project approach

The project will use a staged approach:

1. **Device and compatibility research** — record the exact model identifier, current iOS build, available storage, and hardware capabilities. Do not publish device serial numbers or other identifiers.
2. **Standalone interface prototype** — build an iOS 15-compatible app that demonstrates selected iOS 26-inspired interface elements using public UIKit APIs.
3. **Optional system-wide layer** — only investigate supported, reversible customisation methods if the device is already in a compatible, legally obtained development environment. This is separate from the non-jailbreak app and is not required for the prototype.
4. **Automated validation** — use GitHub Actions to compile and validate project files where possible.
5. **Real-device testing** — test on the iPod touch and document what works, what is limited, and what cannot be supported.

## What may be possible

- A standalone app with a modern translucent interface, updated controls, animations, and redesigned screens.
- Custom wallpapers and visual assets.
- Selected interface changes inside the app itself.
- Build automation through GitHub Actions.

## What cannot be promised

- Replacing the actual iOS 15 operating system with iOS 26.
- Changing the version reported by Settings to iOS 26.
- Replacing Apple's system apps or system frameworks on a non-jailbroken device.
- Bringing hardware-dependent features or Apple services to unsupported hardware.
- Installing an unofficial IPSW and expecting it to boot like an official update.

## Safety and recovery

Do not restore the iPod with an unofficial IPSW, unknown configuration profile, or random executable. Keep a current backup before testing software. Do not share device serial numbers, UDIDs, Apple Account credentials, or pairing records in issues or logs.

## Initial target

- Device: iPod touch (7th generation)
- Current baseline: iOS 15.8.8
- Development host: Windows 11
- Source and build automation: GitHub
- First deliverable: a working, installable iOS 15 app prototype — not a modified operating system.

## Status

Project initialisation only. No firmware has been modified and no iOS 26 build exists.
