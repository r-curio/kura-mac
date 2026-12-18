# Nen

A calm Mac library for visual inspiration. Save images, screenshots, GIFs, videos, PDFs, links, quotes and notes with one shortcut. AI that runs on your Mac sorts them into Spaces. Pay once.

## Build locally

You need macOS 14 or later, Xcode 26 or later and [XcodeGen](https://github.com/yonaskolb/XcodeGen). The Xcode project is generated from `project.yml` and is not checked in.

```sh
brew install xcodegen
xcodegen generate
open Nen.xcodeproj
```

Run the `Nen` scheme. Nen opens its library window and shows in the Dock, with an icon in the menu bar for quick saves.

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

### Chrome extension

`extension/` is plain JavaScript with nothing to build. To try it:

1. Build and open Nen once. At every launch it tells Chrome where it is, in `~/Library/Application Support/Google/Chrome/NativeMessagingHosts/com.rcurio.nen.json`. The last copy of Nen opened is the one Chrome uses.
2. In Chrome, open `chrome://extensions`, turn on Developer mode, choose **Load unpacked** and pick the `extension` folder.
3. Click the Nen button or press ⌘⇧S to save the page, or what is selected on it. Right-click an image, video, link or selected words and choose **Save to Nen** to save just that. A selected hex code, such as `#A4502B`, is saved as a colour. Posts on X, Reddit, Bluesky and Hacker News, and open posts on Instagram, Threads and LinkedIn, are saved with their author, words, date and photos or video. A post that can't be read is saved as a link. Right-click the Nen button to screenshot an area, what's on screen or the whole page, to choose from every image on the page, or to pick a colour off it.

A page is saved as a link with its picture: the video's from YouTube, Vimeo, TikTok and Loom, else the one it shares, else a screenshot of what is on screen. A link to a page that isn't open is read by Nen itself. Videos are saved whole, whatever their size, unless the site streams them in pieces, when the page is saved instead. Pages Chrome keeps extensions out of, like PDFs and the Chrome Web Store, show how the save went on the Nen button.

To keep a YouTube video for offline playback, right-click a YouTube video page or a link to a video and choose **Save YouTube video to Nen**. The first time, install the local download tools with `brew install yt-dlp ffmpeg deno`. Nen saves a finished MP4 with the YouTube source URL in Unsorted. This action takes one video at a time. The regular **Save to Nen** action saves a bookmark.

Chrome starts Nen itself for each save (native messaging), so Nen doesn't have to be open and there is no server. The code is in `Nen/Browser/`; `BrowserSession` lists the messages. Only the extension whose id is in `BrowserConnection` can connect. The id follows from `key` in `extension/manifest.json`, so when the Chrome Web Store gives the published extension its own key, update both.

## Repo layout

- `Nen/`: the app
- `extension/`: the Chrome extension
- `NenTests/`: unit tests
- `project.yml`: XcodeGen project definition

- `spec/Nen v1 spec.md`: what v1 does
- `design/`: design rules and redesign explorations
- `reports/`: competitor research (Eagle, Resurf, mymind), the idea council and naming research
- `research_notes/`: naming research notes

Work on v1 is tracked in the [issues](../../issues) under the **v1** milestone.
