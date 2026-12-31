import SwiftUI
import Testing
import UIKit

@testable import App

/// Puts the real screen in a window, and reads it the way VoiceOver would.
@MainActor
@Suite(.serialized)  // one window at a time
struct ScreenTests {
  @Test func aPipelineBuildShowsWhichBuildItIs() async throws {
    let info = BuildInfo([
      "CFBundleShortVersionString": "1.2.3",
      "CFBundleVersion": "1790000000",
      "GitCommit": "abcdef1234567890",
    ])
    let screen = try await show(BuildInfoView(info: info, device: "iPhone 17"))
    #expect(
      screen == [
        "iOS Pipeline Demo",
        "Version, 1.2.3",
        "Build number, 1790000000",
        "Built at, 2026-09-21T14:13:20Z",
        "Commit, abcdef1",
        "Device, iPhone 17",
      ])
  }

  @Test func aBuildNumberThatIsNotATimeShowsAnUnknownTime() async throws {
    let info = BuildInfo(["CFBundleVersion": "42", "GitCommit": "abcdef1"])
    let screen = try await show(BuildInfoView(info: info, device: "iPhone 17"))
    #expect(screen.contains("Build number, 42"))
    #expect(screen.contains("Built at, Unknown"))
  }

  @Test func aLocalBuildSaysSoAndShowsNoVersion() async throws {
    let info = BuildInfo(["CFBundleShortVersionString": "0.0.0", "CFBundleVersion": "1"])
    let screen = try await show(BuildInfoView(info: info, device: "iPhone 17"))
    #expect(screen == ["iOS Pipeline Demo", "Local build", "Device, iPhone 17"])
  }

  /// The tests run inside the app, so its own window is already up.
  @Test func theAppStartsAndNamesTheDevice() async throws {
    let window = try #require(try scene().windows.first)
    let screen = try await read(window)
    #expect(screen.contains("Local build"))
    #expect(screen.contains { $0.hasPrefix("Device, Simulator (") }, "\(screen)")
  }

  private func scene() throws -> UIWindowScene {
    return try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
  }

  private func show(_ view: BuildInfoView) async throws -> [String] {
    let window = UIWindow(windowScene: try scene())
    window.rootViewController = UIHostingController(rootView: view)
    window.makeKeyAndVisible()
    defer { window.isHidden = true }
    return try await read(window)
  }

  /// Everything on the screen, from top to bottom. The title and the list don't appear at the same
  /// moment, and a busy CI runner is slow, so this waits up to 30 seconds for both.
  private func read(_ window: UIWindow) async throws -> [String] {
    try turnOnAccessibility()
    let deadline = ContinuousClock.now + .seconds(30)
    var found = labels(in: window)
    while !isComplete(found) && ContinuousClock.now < deadline {
      try await Task.sleep(for: .milliseconds(100))
      found = labels(in: window)
    }
    return found
  }

  private func isComplete(_ screen: [String]) -> Bool {
    return screen.contains("iOS Pipeline Demo") && screen.contains { $0.hasPrefix("Device") }
  }

  private func labels(in window: UIWindow) -> [String] {
    return elements(in: window)
      .sorted { $0.accessibilityFrame.minY < $1.accessibilityFrame.minY }
      .map { $0.accessibilityLabel ?? "" }
  }

  private func elements(in parent: NSObject) -> [NSObject] {
    let view = parent as? UIView
    if let view, view.isHidden || view.alpha == 0 {
      return []  // like the small title, which only appears after scrolling
    }
    if parent.isAccessibilityElement {
      return [parent]
    }
    let nodes = (parent.accessibilityElements as? [NSObject] ?? []).filter { !($0 is UIView) }
    return ((view?.subviews ?? []) + nodes).flatMap { elements(in: $0) }
  }

  /// SwiftUI only describes its views when something like VoiceOver is on. Apple has no public way to
  /// turn that on from a test, so this calls the function that its own UI tests use.
  private func turnOnAccessibility() throws {
    typealias SetEnabled = @convention(c) (Int32) -> Void
    let library = dlopen("/usr/lib/libAccessibility.dylib", RTLD_NOW)
    let function = try #require(dlsym(library, "_AXSSetAutomationEnabled"))
    unsafeBitCast(function, to: SetEnabled.self)(1)
  }
}
