# iOS 26-inspired port research — iPod touch 7

Research branch for investigating a modern iOS experience on the iPod touch (7th generation).

**Target:** iPod touch 7 · `iPod9,1` · board `N112AP` · A10/T8010 · iOS 15.8.8 baseline.

## Important distinction

A real iOS 18 port for iPhone 7 now exists. It adapts iPadOS 18.7.13 from the A10-based iPad 7 to iPhone 7 hardware, combining newer system components with device-specific older drivers, boot components and compatibility patches. The upstream project documents a tethered boot and a Mac-based environment.

That proves an A10-era device can be made to run a later system with substantial specialist work. It does **not** mean an iOS 26 port is immediately available for the iPod touch. iPad 7 itself is excluded from iPadOS 26, so it cannot serve as an iOS 26 donor system. Apple's current compatibility list also excludes the iPod touch 7.

## What the iPhone 7 port demonstrates

The upstream iPhone 7 project describes these broad engineering pieces:

- A newer iPadOS system and kernel as the software base.
- The target phone's own device tree and hardware drivers.
- Adapted boot and security components.
- Separate compatibility work for hardware such as camera, audio, power, sensors and cellular.
- A per-device boot process; the project is not a conventional IPSW restore.

Reference implementation: [amy-and-nicole/iphone-7-7p-ios-18](https://github.com/amy-and-nicole/iphone-7-7p-ios-18).

## Differences that matter for iPod touch 7

The iPod touch is not an iPhone 7 with its cellular parts removed. It has a different board identity (`N112AP`, `iPod9,1`) and its own display, camera, audio, power and device-tree configuration. Its A10/T8010 processor is in the same family, but matching processor architecture alone does not make another device's firmware compatible.

The iPod-specific investigation would need to establish, independently:

1. Whether a supported research boot environment can target `iPod9,1`.
2. Whether the newer system's kernel can be made compatible with the iPod's device tree and hardware.
3. Which iPod 15.8.8 drivers and firmware components are needed for display, touch, Wi-Fi, Bluetooth, audio, camera, buttons and power management.
4. Which newer-system services assume iPhone/iPad-only hardware and must be excluded or adapted.
5. Whether the result is stable enough to test without risking the user's everyday device.

This repository does not include or automate boot exploits, security bypasses, firmware installation, or device restore operations. Those steps can permanently disrupt a device and require specialist hardware research and recovery capability.

## Realistic project target

- **iOS 18 research:** a more plausible first research target because an A10 iPad 7 runs iPadOS 18 and an iPhone 7 port is documented.
- **iOS 26:** not a direct porting target from iPad 7; the A10 iPad 7 is not supported by iPadOS 26. A genuine port would require a compatible newer-system base and much more extensive architecture work.
- **Windows 11 + GitHub:** suitable for source control, documentation, static checks and some automated builds. They do not replace the specialist device-side boot and validation environment used by the upstream project.

## Device facts

| Property | Target |
|---|---|
| Product | iPod touch (7th generation) |
| Product identifier | `iPod9,1` |
| Board | `N112AP` |
| SoC | Apple A10 Fusion / T8010 |
| Model number | A2178 |
| Official baseline | iOS 15.8.8 (19H422) |

## References

- [Upstream iPhone 7 / 7 Plus iOS 18 port](https://github.com/amy-and-nicole/iphone-7-7p-ios-18)
- [iPod touch 7 device identifiers](https://ipsw.me/iPod9%2C1/info/)
- [Apple: iPad models compatible with iPadOS 26](https://support.apple.com/guide/ipad/ipad-models-compatible-with-ipados-26-ipad213a25b2/26/ipados/26)
- [Apple: security releases and supported devices](https://support.apple.com/en-us/100100)

## Status

Research baseline documented. No firmware has been built, installed, or modified by this repository.
