import Foundation

/// Which build this is, from the values the pipeline passes to Xcode.
struct BuildInfo {
  let version: String
  let number: String
  let commit: String

  init(_ info: [String: Any]) {
    version = info["CFBundleShortVersionString"] as? String ?? ""
    number = info["CFBundleVersion"] as? String ?? ""
    commit = info["GitCommit"] as? String ?? ""
  }

  /// Only the pipeline passes a commit.
  var isLocal: Bool { commit.isEmpty }

  /// The build number is the time of the build, in seconds since 1970.
  var builtAt: Date { Date(timeIntervalSince1970: TimeInterval(number) ?? 0) }

  var shortCommit: String { String(commit.prefix(7)) }
}
