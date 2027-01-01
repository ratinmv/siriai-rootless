# iOS 26 research for iPod touch 7

An experimental research project for the **iPod touch (7th generation)**: `iPod9,1`, board `N112AP`, A10/T8010, model A2178.

## New finding: iOS 18 on iPhone 7

A genuine iOS 18 port for iPhone 7/7 Plus exists. It adapts iPadOS 18.7.13 from the A10 iPad 7 to iPhone 7 hardware. It combines the newer system/kernel with target-specific device-tree and driver components, adapted boot/security components, and patches for individual hardware subsystems. It is a specialist system port, not a visual theme or a normal app.

Reference: https://github.com/amy-and-nicole/iphone-7-7p-ios-18

## Applying that research to iPod touch 7

The iPod touch 7 also uses A10/T8010, but its identity is different: `iPod9,1` / `N112AP`. It is not an iPhone 7. The iPhone's device tree and hardware drivers cannot simply be copied over. A real port would need independent compatibility work for the iPod's display, touch, Wi-Fi, Bluetooth, audio, cameras, sensors, buttons and power management.

The iOS 18 iPhone port is useful prior art, but does not prove that the iPod port is already solved.

## iOS 26 limitation

The iPad 7 is not compatible with iPadOS 26, so it cannot provide an iOS 26 donor system. The iPod touch 7 is also not officially supported by iOS 26. A genuine iOS 26 port is therefore a separate and substantially harder research problem; it must not be represented as completed or bootable without real-device validation.

## Project scope

This repository can host device research, compatibility records, safe source-level analysis, non-destructive prototypes and automated checks. It does not provide boot exploit steps, security-bypass procedures, firmware flashing automation or recovery commands.

Do not restore the iPod with unofficial firmware or run unknown executables. Keep a current backup and involve an experienced adult before any device-level experimentation.

## Device baseline

- Device: iPod touch (7th generation)
- Identifier: `iPod9,1`
- Board: `N112AP`
- SoC: A10 Fusion / T8010
- Latest official baseline: iOS 15.8.8 (19H422)
- Development: Windows 11 + GitHub

## Status

Research notes updated from the documented iPhone 7 iOS 18 port. No iPod firmware image has been built or tested.
