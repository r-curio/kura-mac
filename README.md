# Nen

A calm Mac library for visual inspiration. Save images, screenshots, GIFs, links, quotes and notes with one shortcut. AI that runs on your Mac sorts them into Spaces. Pay once.

## Build locally

You need macOS 14 or later, Xcode 26 or later and [XcodeGen](https://github.com/yonaskolb/XcodeGen). The Xcode project is generated from `project.yml` and is not checked in.

```sh
brew install xcodegen
xcodegen generate
open Nen.xcodeproj
```

Run the `Nen` scheme. Nen lives in the menu bar and has no Dock icon.

To build and run the tests from the command line:

```sh
xcodebuild test -project Nen.xcodeproj -scheme Nen -destination 'platform=macOS'
```

Run `xcodegen generate` again after pulling changes that add, move or remove files, or that change `project.yml`.

### Signing

- **Debug** builds are ad-hoc signed, so they build and run without an Apple developer account. macOS sees every ad-hoc rebuild as a new app, so permissions such as Screen Recording stop applying after a rebuild. To keep them, copy `Config/Local.xcconfig.example` to `Config/Local.xcconfig` (it's git-ignored), set a signing identity from your keychain (and your team, if it differs) and run `xcodegen generate`.
- **Release** builds are signed with a Developer ID Application certificate for direct distribution, with the hardened runtime on.

The bundle ID is `com.rcurio.Nen`. The team and signing settings live in `project.yml`.

### Requirements at runtime

Nen runs on macOS 14 and later. On-device AI needs macOS 26 or later on Apple Silicon and is checked at runtime (`OnDeviceAI.isSupported`); on other Macs AI features stay hidden unless the user adds their own provider key.

### MCP server

Nen can let AI apps search the library through a read-only [MCP](https://modelcontextprotocol.io) server with two tools, `find` and `read`. It is off until it is turned on in Settings, under AI, which also has a prompt that asks an AI app to set up the connection and the configuration to paste by hand. The AI app starts it as `Nen.app/Contents/MacOS/Nen mcp` and talks to it over stdin and stdout. The code is in `Nen/MCP/`; `LibraryReader` is the only way it reaches the library and has no way to write to it.

Debug builds accept `-NenLibraryPath <folder>` after `mcp`, as the app does.

## Repo layout

- `Nen/`: the app
- `NenTests/`: unit tests
- `project.yml`: XcodeGen project definition

- `spec/Nen v1 spec.md`: what v1 does
- `design/`: design rules and redesign explorations
- `reports/`: competitor research (Eagle, Resurf, mymind), the idea council and naming research
- `research_notes/`: naming research notes

Work on v1 is tracked in the [issues](../../issues) under the **v1** milestone.
