# iPod9,1 iOS 26 port feasibility

## 1. Confirmed target identity

| Field | Value |
|---|---|
| Product | iPod touch (7th generation) |
| Identifier | `iPod9,1` |
| Board | `N112AP` |
| Model | A2178 |
| SoC/platform | A10 Fusion / T8010 |
| Architecture | arm64 |
| Official latest baseline | iOS 15.8.8 (19H422) |

Source: https://www.ipswdl.com/info/iPod9%2C1

## 2. New iOS 26 precedent: iPhone 7

The repository https://github.com/amy-and-nicole/iphone-7-7p-ios-26 describes a working iOS 26.7.5 port for iPhone 7 and iPhone 7 Plus. Its README says the port combines:

- iPadOS 26.7.5 system components from an A12X iPad Pro;
- a tvOS 26.6.1 kernel adapted for A10 iPhone hardware;
- iPhone-specific system files from iPhone SE (2nd generation) iOS 26;
- the target iPhone's own drivers and hardware files from iOS 15;
- target-specific device descriptions and compatibility patches.

This establishes that a later iOS release can be adapted to an A10-class device through a carefully constructed hybrid system. It also corrects the earlier assumption that an A10 iPadOS 26 donor would be necessary: the published iPhone 7 project uses an A12X iPad Pro system base and a separate A10-compatible kernel source.

## 3. What is reusable in principle

The architectural idea is reusable: use a supported newer-system base, then supply target-specific hardware support and compatibility adaptations. The iPod touch still needs its own device identity and hardware integration. The iPhone 7's device tree, drivers, and phone-specific services must not be treated as interchangeable with the iPod.

## 4. iPod-specific compatibility requirements

| Subsystem | Required iPod-specific validation |
|---|---|
| Boot/device description | Correct `iPod9,1` identity and board configuration |
| Display | Panel initialization, backlight and resolution |
| Touch | Digitizer and input stack |
| Wireless | Wi-Fi and Bluetooth |
| Audio | Speaker, headphone output, microphone and codec |
| Cameras | Front and rear camera paths |
| Sensors | Accelerometer, gyroscope, compass and proximity/light where present |
| Controls | Home button, volume, sleep/wake |
| Power | Battery reporting, charging, thermal and sleep/wake |
| System services | Remove or adapt assumptions about cellular modem, SIM, calls and other absent iPhone hardware |

No compatibility item should be marked working without a reproducible test on the actual iPod touch 7.

## 5. Environment constraint

The upstream iPhone 7 project's documented workflow uses macOS and a connected target device. Windows 11 plus GitHub is useful for source control, review and static CI, but does not reproduce the full upstream device build and test environment by itself.

## 6. Safety and project boundary

This repository is limited to documentation, compatibility planning, non-destructive software and static validation. It does not provide boot-security exploit procedures, protection bypass instructions, firmware flashing automation, or recovery commands. Do not test unverified firmware on an everyday device.

## 7. References

- iPhone 7/7 Plus iOS 26.7.5 port: https://github.com/amy-and-nicole/iphone-7-7p-ios-26
- iPod9,1 specifications: https://www.ipswdl.com/info/iPod9%2C1
- Apple security release information: https://support.apple.com/en-euro/100100

## Status

Research updated using the published iPhone 7 iOS 26 port as prior art. No iPod-specific firmware build has been produced or validated.
