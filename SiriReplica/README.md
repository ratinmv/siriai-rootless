# SiriReplica (experimental rootless tweak)

SiriReplica adds an Apple Intelligence-inspired animated edge glow and a Gemini-powered assistant surface to the native Siri presentation on supported jailbroken iOS devices. It is a separate project inside this repository; the existing SiriAI project is not overwritten.

## What is included

- Logos hooks for `SiriUIBackgroundBlurViewController` and `SUICOrbView`, following the runtime-overlay pattern documented by LiquidSiri.
- An original animated edge-light treatment drawn with Core Animation. It does not redistribute Apple's marketing screenshots or artwork.
- Gemini 3.8 Flash through the Gemini Developer API. Add the API key from the overlay's Settings button; the key is stored in Keychain.
- Structured JSON responses with a small, explicit action allow-list: normal answers, YouTube search, HTTPS link opening, and email-draft creation.
- Image selection through the system photo picker and image analysis through Gemini.
- Confirmation before opening a website, searching YouTube, or opening a mail draft. Email is never sent automatically.
- A Theos rootless package for arm64/arm64e, targeting iOS 15.0 and later.

## Important limits

This does not install Apple's Apple Intelligence models on older hardware, and it cannot reproduce every iOS 18.2+ system capability. It provides a similar visual treatment and a cloud-based assistant. Private Siri classes are undocumented and change between iOS releases; the hooks are experimental and must be device-tested on each target version. A successful compile does not prove that the private hooks work on every iOS 15–18 build.

The assistant is not an unrestricted code executor. Gemini may return JSON describing an action, but the tweak only understands the four action types listed above. It never evaluates model-generated source code, runs shell commands, silently sends email, or performs an unconfirmed external action. YouTube search opens YouTube's current search results; it does not claim to rank or verify the best videos by itself.

Images selected in the picker are sent to Gemini when the user submits a request that includes them. Do not select private images unless you are comfortable sending them to Google's API.

## Build locally

Install Theos and an iOS SDK, then run:

    cd SiriReplica
    make clean package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=rootless

The package appears in `SiriReplica/packages/`.

## GitHub Actions

The workflow at `.github/workflows/build-sirireplica.yml` builds the project on Ubuntu 24.04 and uploads the rootless `.deb` as `SiriReplica-rootless-deb`. This repository uses SHA-256 Git object IDs, so CI creates a SHA-256-compatible checkout before fetching the `sirireplica` branch; the normal SHA-1 checkout action cannot read this repository.

## Reference

The LiquidSiri source describes hooks for `SUICOrbView` and `SiriUIBackgroundBlurViewController` and uses the existing Siri view controller as the host for its custom orb. SiriReplica independently implements a simpler overlay; it does not copy LiquidSiri's implementation.
