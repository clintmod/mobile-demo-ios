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

  /// The pipeline's build number is the time of the build, in seconds since 1970. Any other kind of
  /// number, like 42 or 20261230, isn't a time, so this is nil.
  var builtAt: Date? {
    // Ten digits: from 2001 to 2286.
    guard let seconds = Int(number), (1_000_000_000...9_999_999_999).contains(seconds) else {
      return nil
    }
    return Date(timeIntervalSince1970: TimeInterval(seconds))
  }

  var shortCommit: String { String(commit.prefix(7)) }
}
