import DeviceKit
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
          Text("Local build")
        } else {
          LabeledContent("Version", value: info.version)
          LabeledContent("Build number", value: info.number)
          LabeledContent("Built at", value: info.builtAt?.formatted(.iso8601) ?? "Unknown")
          LabeledContent("Commit", value: info.shortCommit)
        }
        LabeledContent("Device", value: device)
      }
      .navigationTitle("iOS Pipeline Demo")
    }
  }
}
