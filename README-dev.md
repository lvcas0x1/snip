# Snip: developer guide

Snip is a native macOS menu-bar app written in Swift (AppKit + SwiftUI) and built with Swift Package Manager. It has no third-party package dependencies.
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
| `SIGN_IDENTITY` | Code-signing identity (default `Screenshot Dev`) |
| `DEVELOPER_DIR` | Developer directory (default `/Applications/Xcode.app/Contents/Developer`) |

### Signing and the Screen Recording permission

macOS ties the Screen Recording permission to the app's code signature. With ad-hoc signing (`codesign --sign -`) the signature changes on every build, so the permission is lost after each rebuild.
`Scripts/build-app.sh` therefore signs with a local code-signing identity named `Screenshot Dev` when one exists in your keychain, and falls back to ad-hoc signing with a warning otherwise. Use another identity with `SIGN_IDENTITY="My Identity" Scripts/build-app.sh`.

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

`.github/workflows/release.yml` runs on every push to `main` that changes `Sources/`, `Tests/`, `Package.swift`, the build scripts, `Scripts/Info.plist`, or the workflow itself (and on manual dispatch). It runs the tests, builds the app for Apple Silicon, packages a DMG, publishes a GitHub release tagged `v<version>`, and deletes all older releases.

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

The package declares no external dependencies (`Package.swift` has no `dependencies:`), so there is no `Package.resolved`.
Not everything the app uses is open source: the app links only Apple system frameworks from the macOS SDK, which are proprietary. Open-source components are the Swift toolchain and the CI tooling.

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
