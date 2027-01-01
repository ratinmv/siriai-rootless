# iOS 26 research — iPod touch 7

Research project for assessing whether the iPod touch (7th generation) can be adapted to run a later iOS release.

**Target:** iPod touch 7 · `iPod9,1` · board `N112AP` · A10/T8010 · model A2178 · official baseline iOS 15.8.8 (19H422).

## Important new prior art

A public iOS 26.7.5 port for iPhone 7 and 7 Plus was published on 30 December 2026: [amy-and-nicole/iphone-7-7p-ios-26](https://github.com/amy-and-nicole/iphone-7-7p-ios-26).

Its README describes a hybrid port assembled from:
- iPadOS 26.7.5 system components originally built for an A12X iPad Pro;
- a tvOS 26.6.1 kernel adapted for A10 iPhone hardware;
- iPhone-only system files from the iPhone SE (2nd generation);
- the target iPhone 7's own iOS 15 drivers and hardware-specific files;
- model-specific device descriptions and compatibility patches.

This is significant: the iPhone 7 port does **not** simply install an iPad 7 build, and it does not use the A10 iPad 7 as the iOS 26 donor. It combines components from several Apple platforms and versions.

## Why the iPod port is not a copy-and-paste job

The iPod touch 7 shares the A10/T8010 family, but its product identity and hardware configuration are different: `iPod9,1` / `N112AP`. The iPhone 7 port's device-specific files are not interchangeable with iPod files.

A credible iPod adaptation would require independent compatibility research for:
- display, backlight and touchscreen;
- Wi-Fi and Bluetooth;
- audio input/output;
- front and rear cameras;
- sensors, buttons, charging and power management;
- iPod-specific device description and boot configuration;
- system services that expect phone-only hardware, such as cellular telephony.

The iPhone 7 port is useful prior art, not proof that an iPod build already exists.

## Scope of this repository

This branch is for documenting compatibility, maintaining a device-specific requirements matrix, and developing non-destructive software that can be validated without altering firmware. It does not claim to contain a bootable iOS 26 image.

I will not include instructions or automation for exploiting boot security, bypassing device protections, or flashing an unverified system image. Those are device-level operations with a real risk of data loss or an unusable device.

## Development environment

Windows 11 and GitHub can be used for source control, documentation, static analysis and some automated builds. The upstream iPhone 7 project documents a Mac-based build/install environment. The current Windows-only setup is therefore not sufficient to reproduce that complete workflow.

## Device facts

| Property | Target |
|---|---|
| Product | iPod touch (7th generation) |
| Product identifier | `iPod9,1` |
| Board | `N112AP` |
| SoC | Apple A10 Fusion / T8010 |
| Model | A2178 |
| Official baseline | iOS 15.8.8 (19H422) |

## References

- [iOS 26.7.5 port for iPhone 7 / 7 Plus](https://github.com/amy-and-nicole/iphone-7-7p-ios-26)
- [iPod touch 7 device information](https://www.ipswdl.com/info/iPod9%2C1)
- [Apple security releases](https://support.apple.com/en-euro/100100)

## Status

Prior-art analysis updated. No iPod firmware has been built, installed, or modified by this repository.
