<img width="2560" height="1280" alt="atwork-2560" src="https://github.com/user-attachments/assets/65087ed8-9bd2-4f55-b3fd-626512831767" />

# P3

A tiny, focused tool for previewing, saving and sharing **Display P3** colors on iPhone, iPad, and Mac.

Pick a color with the RGB sliders and watch it fill the screen. Flip on **EDR** to push components above `1.0`, rendering brighter than SDR white on XDR/HDR displays. Save the colors you like to a palette, add notes, and come back to them later.

## Features

- EDR mode - values above `1.0` render beyond standard display white on capable hardware
- Tap anywhere to toggle an immersive fullscreen color view
- Save colors to a local palette with optional notes
- Use templates with saved colors in code
- Use the Menu Bar utility to access P3 from anywhere

> **Note:** EDR values above `1.0` only do anything on XDR/HDR displays. On other screens they clamp to SDR white.

## Downloads
#### Link to [Releases](https://github.com/neon3k343/p3/releases).

| File | Platform | Min version |
|---|---|---|
| `P3-1.1-macOS-universal.dmg` | macOS (universal: Apple Silicon + Intel) | macOS 14.0 |
| `P3-1.1-iOS.ipa` | iOS / iPadOS | iOS 17.0 |

## Installing

### macOS

1. Open `P3-1.1-macOS-universal.dmg` and drag **P3** onto the **Applications** folder.
2. First launch: the app isn't notarized, so **right-click → Open** (or System Settings → Privacy & Security → "Open Anyway"). macOS only asks once.

### iOS / iPadOS

A free-account app can't be installed straight from the browser, you need a signing tool:

- **Easiest:** use [Sideloadly](https://sideloadly.io) or [AltStore](https://altstore.io) with your own (free) Apple ID. Point it at the `.ipa` and it re-signs and installs in a couple of clicks.

## Building it yourself

**Requirements:** macOS with Xcode 15 or newer. The project is a single multiplatform target.

### macOS (.dmg)

```bash
./scripts/make-dmg.sh
```

The script builds a Release macOS app, ad-hoc signs it, and packages `P3-1.1-macOS-universal.dmg` in the project root.

### iOS (.ipa)

Unsigned build + package:

```bash
./scripts/make-ipa.sh
```

The script builds a Release iOS app, and packages `P3-1.1-iOS.ipa` in the project root.

Signed build (free account): open the project in Xcode, sign in with your Apple ID under *Settings → Accounts*, set the team on the P3 target, then **Product → Destination → Any iOS Device** → **Product → Archive**, and export. Or drive it from the CLI with `-allowProvisioningUpdates` (Xcode must be signed in).
