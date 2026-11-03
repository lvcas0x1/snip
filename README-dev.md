# Snip: developer guide

Snip is a native macOS menu-bar app written in Swift (AppKit + SwiftUI) and built with Swift Package Manager. Its only third-party package is [Sparkle](https://sparkle-project.org/) for in-app updates.
The planning artifacts are in `openspec/changes/add-screenshot-app/` (proposal, specs, design, tasks).

## Requirements

- macOS 14 or later.
- Xcode (built and tested with Xcode 27.0, Swift 6.4). The scripts set `DEVELOPER_DIR` to `/Applications/Xcode.app/Contents/Developer` unless you override it, so the active developer directory may be the Command Line Tools.

## Build and run

```bash
Scripts/build-app.sh          # release build -> build/Snip.app
Scripts/build-app.sh debug    # debug build
open build/Snip.app
```

`Scripts/build-app.sh` reads these optional environment variables:

| Variable | Effect |
|---|---|
| `APP_VERSION` | `CFBundleShortVersionString` of the bundle |
| `BUILD_NUMBER` | `CFBundleVersion` of the bundle |
| `SIGN_IDENTITY` | Code-signing identity (default `Snip Code Signing`) |
| `DEVELOPER_DIR` | Developer directory (default `/Applications/Xcode.app/Contents/Developer`) |

### Signing and the Screen Recording permission

macOS ties the Screen Recording permission to the app's code signature. With ad-hoc signing (`codesign --sign -`) the designated requirement is the code hash, which changes on every build, so the permission is lost after each rebuild or update.
Snip is therefore signed with a self-signed certificate, **Snip Code Signing** (valid until 2036-10-31). The designated requirement is then `identifier "dev.lvcas0x1.snip" and certificate leaf = H"5943e3d2…"`, which stays the same across builds as long as the same certificate is used.

- **Local builds:** `Scripts/build-app.sh` signs with `Snip Code Signing` from your login keychain, and falls back to ad-hoc signing with a warning when it is missing. Use another identity with `SIGN_IDENTITY="My Identity" Scripts/build-app.sh`.
- **CI:** the same certificate is imported from the `SIGNING_CERTIFICATE_P12` and `SIGNING_CERTIFICATE_PASSWORD` secrets into a temporary keychain, so releases and local builds have the same designated requirement.
- Sparkle.framework is embedded in `Contents/Frameworks` without its XPC services (needed only by sandboxed apps) and every nested component is signed inside-out with the same identity ([Sparkle: sandboxing](https://sparkle-project.org/documentation/sandboxing/)). Do not enable the hardened runtime: library validation would reject the framework, because a self-signed certificate has no Team ID.

Keep a backup of the certificate (with its private key) outside the keychain. A new certificate changes the designated requirement, so every user would have to grant Screen Recording once more.

There is no notarization and no App Store packaging.

### DMG

```bash
Scripts/make-dmg.sh 0.1.0     # build/Snip-0.1.0.dmg from build/Snip.app
```

## Tests

```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test
```

Per-scenario verification status for every spec scenario: [`docs/verification-checklist.md`](docs/verification-checklist.md).

## Release

`.github/workflows/release.yml` runs on every push to `main` that changes `Sources/`, `Tests/`, `Package.swift`, `Package.resolved`, the build scripts, `Scripts/Info.plist`, or the workflow itself (and on manual dispatch). It runs the tests, imports the signing certificate, builds and signs the app for Apple Silicon, packages a DMG, writes the Sparkle update feed, publishes a GitHub release tagged `v<version>` with the DMG and `appcast.xml`, and deletes all older releases.

### In-app updates (Sparkle)

- The app reads the feed from `SUFeedURL` = `https://github.com/lvcas0x1/snip/releases/latest/download/appcast.xml`. Only the newest release is kept, so this URL always points to the current feed.
- `Scripts/make-appcast.sh` writes `build/appcast.xml` with the DMG's EdDSA signature from Sparkle's `sign_update`. In CI the private key comes from the `SPARKLE_ED_PRIVATE_KEY` secret; locally it is read from the login keychain (account `dev.lvcas0x1.snip`). The public key is `SUPublicEDKey` in `Scripts/Info.plist`.
- Sparkle installs an update only if its EdDSA signature matches `SUPublicEDKey`. If the private key is lost, existing installs cannot be updated any more, so keep a backup of it.
- `CFBundleVersion` is the workflow run number, so every release has a higher build number than the previous one, which Sparkle uses to compare versions.
- Automatic checks are on (`SUEnableAutomaticChecks`); the menu also has **Update**.

The version comes from `Scripts/next-version.sh`: `Info.plist`'s major.minor, with a patch one above the highest released patch for that major.minor. To start a new minor or major version, change `CFBundleShortVersionString` in `Scripts/Info.plist`.

## Project layout

```
Sources/
  Capture/       screen capture, geometry, window detection, selection logic, rendering, file output
  Annotation/    annotation model, drawing tools, redaction (Core Image), text, undo/redo
  Pinning/       pin windows
  Settings/      settings store, hotkey registration (Carbon)
  DesignSystem/  toolbar components, interface font
  Snip/          app, overlay, toolbar, Preferences
Tests/           one XCTest target per library module
Scripts/         build-app.sh, make-dmg.sh, next-version.sh, Info.plist
docs/            verification checklist, README images
openspec/        planning artifacts
```

## Dependencies

The only package dependency is Sparkle, pinned to an exact version in `Package.swift` and `Package.resolved`. The repository contains no vendored third-party code.
The app also links Apple system frameworks from the macOS SDK, which are proprietary. The other open-source components are the Swift toolchain and the CI tooling.

### Packages

| Package | Version | Use | License | Open source |
|---|---|---|---|---|
| [Sparkle](https://github.com/sparkle-project/Sparkle) | 2.10.1 | In-app updates (framework embedded in the app; `sign_update` in CI) | [MIT](https://github.com/sparkle-project/Sparkle/blob/2.x/LICENSE) | Yes |

Sparkle's license (with the notices of the code it includes) ships in the app at `Contents/Resources/licenses/Sparkle-LICENSE`, copied from `Scripts/licenses/`, as the MIT license requires.

### Toolchain

| Component | Use | License | Open source |
|---|---|---|---|
| [Swift](https://www.swift.org/) 6 compiler and standard library | Language, `swift-tools-version:6.0`, Swift 5 language mode | [Apache 2.0 with Runtime Library Exception](https://www.swift.org/legal/license.html) | Yes |
| [Swift Package Manager](https://github.com/swiftlang/swift-package-manager) | Build and test | [Apache 2.0 with Runtime Library Exception](https://www.swift.org/legal/license.html) | Yes |
| [Xcode](https://developer.apple.com/xcode/) and the macOS SDK | Developer directory, SDK, `xctest` runner | [Xcode and Apple SDKs Agreement](https://www.apple.com/legal/sla/docs/xcode.pdf) | No |

### Apple frameworks (macOS SDK)

All are covered by the [Xcode and Apple SDKs Agreement](https://www.apple.com/legal/sla/docs/xcode.pdf) ([agreements overview](https://developer.apple.com/support/terms/)).

| Framework | Used for |
|---|---|
| [AppKit](https://developer.apple.com/documentation/appkit) | Menu-bar item, overlay, pin and Preferences windows |
| [SwiftUI](https://developer.apple.com/documentation/swiftui) | Toolbar, Preferences, and onboarding views |
| [Foundation](https://developer.apple.com/documentation/foundation) | Settings, files, date formatting |
| [ScreenCaptureKit](https://developer.apple.com/documentation/screencapturekit) | Screen capture |
| [Core Graphics](https://developer.apple.com/documentation/coregraphics) | Geometry, window list, drawing |
| [Core Image](https://developer.apple.com/documentation/coreimage) | Mosaic and blur redaction |
| [Core Text](https://developer.apple.com/documentation/coretext) | Text annotations |
| [Image I/O](https://developer.apple.com/documentation/imageio) | PNG and JPEG encoding |
| [Uniform Type Identifiers](https://developer.apple.com/documentation/uniformtypeidentifiers) | File types for saving |
| [Carbon](https://developer.apple.com/documentation/carbon) (`Carbon.HIToolbox`) | Global hotkey registration |
| [os](https://developer.apple.com/documentation/os/logging) | Logging (`Logger`) |
| [XCTest](https://developer.apple.com/documentation/xctest) | Unit tests (the copy bundled with Xcode) |

### Build, packaging, and CI tools

| Tool | Use | License | Open source |
|---|---|---|---|
| `codesign`, `security`, `plutil`, `diskutil` (macOS) | Signing, bundle versioning, DMG creation | Part of macOS | No |
| zsh | Build scripts | [Berkeley-style](https://zsh.sourceforge.io/FAQ/zshfaq01.html) | Yes |
| [actions/checkout](https://github.com/actions/checkout) v7.0.1 | Check out the repository in CI | [MIT](https://github.com/actions/checkout/blob/main/LICENSE) | Yes |
| [GitHub CLI](https://github.com/cli/cli) (`gh`) | Create and prune releases in CI | [MIT](https://github.com/cli/cli/blob/trunk/LICENSE) | Yes |
| GitHub-hosted runner `macos-26` | CI machine | [GitHub Terms of Service](https://docs.github.com/en/site-policy/github-terms/github-terms-of-service) | No |
