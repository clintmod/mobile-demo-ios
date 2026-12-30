# mobile-demo-ios

A tiny native iOS app that ships through the same pipelines as [the Flutter one](https://github.com/clintmod/mobile-demo-flutter). They're in [mobile-workflows](https://github.com/clintmod/mobile-workflows).

Each platform has its own check and release workflow, and every release has the same steps: one build number, sign, prove where it came from, scan, approve, upload.

| File | When it runs |
|---|---|
| [check.yml](.github/workflows/check.yml) | Every pull request, and again on `main` after the merge |
| [release.yml](.github/workflows/release.yml) | When someone tags `main` with a version, like `v1.0.0` |
| [test-pipelines.yml](.github/workflows/test-pipelines.yml) | Before a change to the shared pipelines merges. `mise run test-release` in that repo starts it |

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

After the scan it waits for someone to approve the `beta` environment, then sends that same file to TestFlight.
