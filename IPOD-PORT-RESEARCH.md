# iPod9,1 port feasibility notes

## Finding: why iOS 18 on iPhone 7 is real

The current iPhone 7/7 Plus port is a hardware adaptation of iPadOS 18.7.13, not an ordinary iOS theme. Its README says it uses the iPad 7 system/kernel as a base, then layers in iPhone-specific kernel drivers, device tree information, iPhone apps/resources and targeted compatibility patches. It also documents a tethered boot workflow and a Mac host requirement.

The upstream project describes these broad engineering pieces:
- newer iPadOS system components adapted to target hardware;
- target-specific device-tree and driver components;
- adapted boot/security components;
- separate compatibility work for camera, audio, sensors, power and cellular;
- a per-device boot environment.

Source: https://github.com/amy-and-nicole/iphone-7-7p-ios-18

## What transfers conceptually to iPod touch 7

The iPod touch 7 is `iPod9,1`, board `N112AP`, model `A2178`, using A10/T8010. It is in the same A10 family as iPhone 7 and iPad 7. That makes the iPad 7/iPhone 7 work relevant prior art, but not a drop-in solution.

The iPod has a different board and hardware configuration. A port would need its own device-specific compatibility analysis, particularly for:
- display panel and backlight;
- touchscreen and input;
- Wi-Fi and Bluetooth;
- audio codec, speaker and microphone;
- rear and front cameras;
- sensors, buttons, charging and power management;
- system services that assume cellular, Touch ID or other absent hardware.

The target's actual device tree and drivers must be treated as authoritative. Do not substitute iPhone 7 files merely because both products use A10.

## Why iOS 26 is a separate, harder target

The iPhone 7 port uses iPadOS 18 because the A10 iPad 7 can run iPadOS 18. The iPad 7 is not compatible with iPadOS 26, and the iPod touch 7 is not on Apple's iOS 26 support list. Therefore the successful iOS 18 port does not provide an iOS 26 system image or a compatible donor base.

The technically honest sequence is to study the iOS 18 adaptation first, then separately assess whether any later-system base can support T8010. Do not label an iOS 18 experiment as iOS 26.

## Development boundary

This project may maintain:
- device compatibility matrices;
- source-level analysis of public documentation;
- non-destructive test applications;
- CI checks and build metadata;
- clear records of supported and unsupported functions.

It must not pretend to have produced a bootable firmware image before one has been independently validated. This documentation does not include boot exploit procedures, security bypass instructions, firmware flashing steps, or recovery commands.

## Primary references

- https://github.com/amy-and-nicole/iphone-7-7p-ios-18
- https://ipsw.me/iPod9%2C1/info/
- https://theapplewiki.com/wiki/IPod_touch_%287th_generation%29
- https://support.apple.com/guide/ipad/ipad-models-compatible-with-ipados-26-ipad213a25b2/26/ipados/26
