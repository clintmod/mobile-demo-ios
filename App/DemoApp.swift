import SwiftUI

@main
struct DemoApp: App {
  var body: some Scene {
    WindowGroup {
      BuildInfoView(info: BuildInfo(Bundle.main.infoDictionary ?? [:]))
    }
  }
}

struct BuildInfoView: View {
  let info: BuildInfo

  var body: some View {
    NavigationStack {
      List {
        if info.isLocal {
          Text("Local build")
        } else {
          LabeledContent("Version", value: info.version)
          LabeledContent("Build number", value: info.number)
          LabeledContent("Built at", value: info.builtAt.formatted(.iso8601))
          LabeledContent("Commit", value: info.shortCommit)
        }
      }
      .navigationTitle("iOS Pipeline Demo")
    }
  }
}
