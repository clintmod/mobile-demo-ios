import Foundation
import Testing

@testable import App

struct BuildInfoTests {
  @Test func readsWhatThePipelinePassed() {
    let info = BuildInfo([
      "CFBundleShortVersionString": "1.2.3",
      "CFBundleVersion": "1790000000",
      "GitCommit": "abcdef1234567890",
    ])
    #expect(!info.isLocal)
    #expect(info.version == "1.2.3")
    #expect(info.shortCommit == "abcdef1")
    #expect(info.builtAt == Date(timeIntervalSince1970: 1_790_000_000))
  }

  @Test func aBuildWithoutACommitIsLocal() {
    #expect(BuildInfo(["CFBundleVersion": "1", "GitCommit": ""]).isLocal)
    #expect(BuildInfo([:]).isLocal)
  }
}
