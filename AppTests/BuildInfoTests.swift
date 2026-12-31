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
    #expect(info.number == "1790000000")
    #expect(info.shortCommit == "abcdef1")
    #expect(info.builtAt == Date(timeIntervalSince1970: 1_790_000_000))
  }

  @Test func aBuildWithoutACommitIsLocal() {
    #expect(BuildInfo(["CFBundleVersion": "1", "GitCommit": ""]).isLocal)
    #expect(BuildInfo([:]).isLocal)
  }

  @Test func missingValuesAreEmpty() {
    let info = BuildInfo([:])
    #expect(info.version == "")
    #expect(info.number == "")
    #expect(info.shortCommit == "")
    #expect(info.builtAt == nil)
  }

  @Test func valuesThatAreNotTextCountAsMissing() {
    let info = BuildInfo(["CFBundleVersion": 1_790_000_000, "GitCommit": 1_234_567])
    #expect(info.number == "")
    #expect(info.isLocal)
  }

  @Test(arguments: ["", "1", "1.2.3", "20261230", "261230120000", "-1790000000", "abc"])
  func aBuildNumberThatIsNotATimestampHasNoTime(number: String) {
    #expect(BuildInfo(["CFBundleVersion": number]).builtAt == nil)
  }

  @Test(arguments: ["1000000000", "9999999999"])
  func theFirstAndLastTenDigitTimestampsAreTimes(number: String) {
    #expect(BuildInfo(["CFBundleVersion": number]).builtAt != nil)
  }

  @Test func aShortCommitStaysWhole() {
    #expect(BuildInfo(["GitCommit": "abc"]).shortCommit == "abc")
  }
}
