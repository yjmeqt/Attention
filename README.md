<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/icon-dark.png">
    <img src="docs/images/icon-default.png" alt="Attention app icon" width="128" height="128">
  </picture>
</p>

# Attention

Links from YouTube, X and many other sites show up in WeChat as a bare URL, with no title and no thumbnail. Attention unfurls the link on the device, renders a card image with the title, cover, site icon and a QR code, copies the cleaned link, and hands both to the system share sheet.

中文：让微信也能"预览"链接。把 YouTube、X、B 站和各类网页链接变成带标题、封面和二维码的图片卡片。

## Repository layout

| Path | Platform | Status |
|---|---|---|
| [`ios/`](ios) | iOS 26+, iPhone, iPad and iPhone Duo (SwiftUI, Swift 6) | Main app, feature complete for 1.0 |
| [`ios/Mac/`](ios/Mac) | macOS 26+: library window and menu bar item (SwiftUI, AppKit), same Xcode project and App Store record | New |
| [`android/`](android) | Android 12+ (Kotlin, Jetpack Compose, Material 3) | In progress |
| [`web/`](web) | Website, and the pages of lists shared from 1.0.3 (Cloudflare Worker, TypeScript). New uploads are off | Deployed |
| [`docs/`](docs) | App Store preparation, privacy policy | |

HarmonyOS is planned as a sibling `harmony/` folder. Each platform is a self-contained native project; behaviour is kept in sync by porting from the iOS implementation, which is the reference.

## How it works

1. **Unfurl**: site-specific sources first (YouTube oEmbed, Bilibili's public API, FxTwitter for X), then the page's Open Graph and Twitter tags, then the system link-metadata provider as a fallback. Pages that answer with a captcha or login wall are detected and get a QR-only card instead of a broken preview.
2. **Icon**: the page's `apple-touch-icon` or largest `rel=icon`, then `/apple-touch-icon.png` and `/favicon.ico`, upgraded from Google's favicon service when the result is tiny.
3. **Render**: one of three templates: a card with the cover photo and its color (the default when there's a preview), text, or QR (the default when there isn't). Every card is 1080 px wide and as tall as its content. The card text is always Simplified Chinese, because it's read in WeChat.
4. **Share**: tracking parameters are stripped (`youtu.be/ID` for YouTube, no query for X, no `utm_*` elsewhere), the link goes to the clipboard and the image to the share sheet.

Everything runs on the device. There is no backend and no account: the library syncs between a person's iPhone, iPad and Mac through their own iCloud (CloudKit private database).

## iOS

Requirements: Xcode 27 or later. `Attention.xcodeproj` is in Xcode 27's JSON project format (`project.xcproj`), and its source folders are synchronized, so new files join their targets without a project edit.

```sh
open ios/Attention.xcodeproj
```

Command-line builds put their output in the repo-level `build/` folder, which is git-ignored:

```sh
xcodebuild -project Attention.xcodeproj -scheme Attention \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath ../build/ios build
```

| Target | What it is |
|---|---|
| `Attention` | The app (`App/`, plus everything in `Shared/`) |
| `AttentionExtension` | Share extension, so links can be shared from Safari, YouTube, X, etc. (`ShareExtension/`) |
| `AttentionTests` | Swift Testing suites (`Tests/`) |
| `AttentionMac` | The Mac app (`Mac/`, plus the library, unfurler, card templates and feed tiles from `Shared/`) |

- Code shared by the app and the extension lives in `Shared/`. They exchange history through the App Group `group.<bundle ID>.shared`.
- The Mac app compiles only the parts of `Shared/` it needs (all of `Shared/Card` and `Shared/Intake`, plus the files listed for `AttentionMac` in `Attention.xcodeproj/project.xcproj`); `Shared/Platform.swift` gives `NSImage` the few `UIImage` members they use, so shared code says `PlatformImage` and `Image(platformImage:)`. Its library window has sites and tags in the sidebar, the feed as a grid, and the selected card in an inspector; ⌘V or a drop saves a link or image. The menu bar panel makes a card from a copied link, and ⌃⌥⌘A anywhere turns the link on the clipboard into a card image on the clipboard, ready to paste into WeChat. It shows in the Dock only while the library window is open. `xc-dev run-mac` builds and opens it.
- **iCloud**: the library (`LibraryItem`, with its images as external-storage attributes) syncs through the container `iCloud.<bundle ID>`. CloudKit rules out unique attributes, so `Library.mergeDuplicates()` folds together copies of the same link saved on two devices before they synced. The share extension writes to the store without syncing; the app uploads its changes. Feed thumbnails are a local cache each device rebuilds. Before a release that adds a model or a field, deploy the schema from Development to Production in the [CloudKit Console](https://icloud.developer.apple.com/). Debug builds use their own container (`iCloud.com.yjmeqt.attn.dev`), so first run the Release configuration on a phone signed in to iCloud (`xc-dev run-device <id> Release`; a development-signed build talks to the Development environment), save an item and share a list, so every record type and field exists in `iCloud.com.yjmeqt.attn`'s Development schema. `SharedListRecord` holds the lists a user shared and their take-down tokens.
- The Mac app ships through the same App Store record as iOS (same bundle ID, one purchase): `Tools/release.sh beta --mac` uploads a build, `Tools/release.sh metadata --mac` pushes the listing and `mac-*.png` screenshots to the macOS version.
- Debug and Release install side by side: Debug is `com.yjmeqt.attn.dev` ("Attention Dev"), Release is `com.yjmeqt.attn` ("Attention"). The extension and tests append `.share` and `.tests`.
- Signing uses automatic provisioning with team `M3V5P234X3`. To build under a different Apple ID, change `DEVELOPMENT_TEAM` and `APP_BUNDLE_ID` in the project's build settings.
- UI strings are in `Shared/Localizable.xcstrings` (English source; Simplified Chinese, Korean, Japanese, Russian, Vietnamese, Arabic, French, German and Spanish). The app icon is an Icon Composer document (`App/Attention.icon`), so iOS derives the dark, tinted and clear appearances itself.

Tests: the `UnfurlTests` suite fetches about 30 real Chinese and US sites, so it needs network access and is slow. Run everything else with:

```sh
xcodebuild test -project Attention.xcodeproj -scheme Attention -destination 'platform=iOS Simulator,name=<simulator>' \
  -derivedDataPath ../build/ios -skip-testing:AttentionTests/UnfurlTests
```

## Android

Requirements: JDK 17 and the Android SDK (platform 36), or simply Android Studio.

```sh
cd android
./gradlew assembleDebug testDebugUnitTest
./gradlew installDebug     # to a running emulator or device
```

Package and application ID: `com.yijiang.attention`. The launcher icon is an adaptive icon with a monochrome layer for themed icons.

## Docs

- [App Store submission](docs/app-store.md): identifiers, listing copy, screenshots, privacy answers, checklist
- [Privacy policy](web/public/privacy.html): published at https://attentioncard.com/privacy
