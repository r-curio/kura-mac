# Kura

A calm Mac library for visual inspiration. Save images, screenshots, GIFs, links, quotes and notes with one shortcut. AI that runs on your Mac sorts them into Spaces. Pay once.

## Build locally

You need macOS 14 or later, Xcode 26 or later and [XcodeGen](https://github.com/yonaskolb/XcodeGen). The Xcode project is generated from `project.yml` and is not checked in.

```sh
brew install xcodegen
xcodegen generate
open Kura.xcodeproj
```

Run the `Kura` scheme. Kura lives in the menu bar and has no Dock icon.

To build and run the tests from the command line:

```sh
xcodebuild test -project Kura.xcodeproj -scheme Kura -destination 'platform=macOS'
```

Run `xcodegen generate` again after pulling changes that add, move or remove files, or that change `project.yml`.

### Signing

- **Debug** builds are ad-hoc signed, so they build and run without an Apple developer account. macOS sees every ad-hoc rebuild as a new app, so permissions such as Screen Recording stop applying after a rebuild. To keep them, copy `Config/Local.xcconfig.example` to `Config/Local.xcconfig` (it's git-ignored), set a signing identity from your keychain (and your team, if it differs) and run `xcodegen generate`.
- **Release** builds are signed with a Developer ID Application certificate for direct distribution, with the hardened runtime on.

The bundle ID is `com.rcurio.Kura`. The team and signing settings live in `project.yml`.

### Requirements at runtime

Kura runs on macOS 14 and later. On-device AI needs macOS 26 or later on Apple Silicon and is checked at runtime (`OnDeviceAI.isSupported`); on other Macs AI features stay hidden unless the user adds their own provider key.

## Repo layout

- `Kura/`: the app
- `KuraTests/`: unit tests
- `project.yml`: XcodeGen project definition

- `spec/Kura v1 spec.md`: what v1 does
- `design/`: design rules and redesign explorations
- `reports/`: competitor research (Eagle, Resurf, mymind), the idea council and naming research
- `research_notes/`: naming research notes

Work on v1 is tracked in the [issues](../../issues) under the **v1** milestone.
