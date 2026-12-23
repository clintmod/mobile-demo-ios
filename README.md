# mobile-demo-ios

A tiny native iOS app that ships through the same pipelines as [the Flutter one](https://github.com/clintmod/mobile-demo-flutter). They're in [mobile-workflows](https://github.com/clintmod/mobile-workflows).

Only the pull request check is different for a native app. The release is the same workflow: one build number, sign, prove where it came from, scan, approve, upload.

| File | When it runs |
|---|---|
| [check.yml](.github/workflows/check.yml) | Every pull request, and again on `main` after the merge |
| [release.yml](.github/workflows/release.yml) | When someone tags `main` with a version, like `v1.0.0` |

What this app keeps for itself: `Appfile` and `Matchfile`, its ID and where its certificates live. Its [Fastfile](fastlane/Fastfile) is two lines.

## Trying it

```sh
mise install
mise run setup
mise run check
```

mise can't install Xcode. The version CI uses is in [.xcode-version](.xcode-version). On a laptop you can also just open `App.xcodeproj`.

## Releasing

`mise run release v1.0.0` tags `main`, and the tag starts the release. The tag is the version, so there's no file to raise first.

**It stops after the scan.** This app has no TestFlight listing, so nothing is uploaded. The Flutter app shows the rest of the way, to TestFlight.
