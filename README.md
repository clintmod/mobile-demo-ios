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

mise can't install Xcode. The version CI uses is in [.xcode-version](.xcode-version). On a laptop you can also open `App.xcworkspace`. The project alone doesn't build, because the pod isn't in it.

## Tests

They run inside the app on a simulator, which is the same `fastlane ios test` step on a laptop and in CI.

- [BuildInfoTests](AppTests/BuildInfoTests.swift) covers how the version, build number and commit are read, including when they're missing or wrong.
- [ScreenTests](AppTests/ScreenTests.swift) puts the real screen up and checks the text on it.

## Dependencies

[DeviceKit](https://github.com/devicekit/DeviceKit) turns a model code like `iPhone18,3` into the name people know. iOS has no way to ask for that. It's a Swift package, so Xcode downloads it, at the version in `Package.resolved`. Dependabot updates it, which matters because every new iPhone needs a new version.

[SFSafeSymbols](https://github.com/SFSafeSymbols/SFSafeSymbols) names Apple's icons in code, so a misspelled one doesn't compile. It's a CocoaPods pod, at the version in `Podfile.lock`. The app has both kinds because real apps do while they move to Swift packages.

CocoaPods' central index has been [read-only since December 2026](https://blog.cocoapods.org/CocoaPods-Specs-Repo/), so a pod keeps working but never gets another update there. That's why this one is a library that can stay as it is: the icons it names don't change.

## Releasing

`mise run release v1.0.0` tags `main`, and the tag starts the release. The tag is the version, so there's no file to raise first.

After the scan it waits for someone to approve the `beta` environment, then sends that same file to TestFlight.
