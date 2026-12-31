import DeviceKit
import SFSafeSymbols
import SwiftUI

@main
struct DemoApp: App {
  var body: some Scene {
    WindowGroup {
      BuildInfoView(
        info: BuildInfo(Bundle.main.infoDictionary ?? [:]),
        device: Device.current.description
      )
    }
  }
}

struct BuildInfoView: View {
  let info: BuildInfo
  let device: String

  var body: some View {
    NavigationStack {
      List {
        if info.isLocal {
          Label("Local build", systemSymbol: .hammer)
        } else {
          row("Version", info.version, .tag)
          row("Build number", info.number, .number)
          row("Built at", info.builtAt?.formatted(.iso8601) ?? "Unknown", .clock)
          row("Commit", info.shortCommit, .arrowTriangleheadBranch)
        }
        row("Device", device, .iphone)
      }
      .navigationTitle("iOS Pipeline Demo")
    }
  }

  private func row(_ name: String, _ value: String, _ symbol: SFSymbol) -> some View {
    return LabeledContent {
      Text(value)
    } label: {
      Label(name, systemSymbol: symbol)
    }
    .accessibilityElement(children: .combine)  // so VoiceOver reads the name and value together
  }
}
