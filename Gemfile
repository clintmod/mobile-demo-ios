source "https://rubygems.org"

# The shared lanes and Fastlane, for a laptop. CI uses the ones on main, not this file.
gem "mobile_lanes", git: "https://github.com/clintmod/mobile-workflows", branch: "main"

# CI does take this one from here, to run `pod install`. Without a version, Bundler goes back to
# 1.10 from 2021, because newer ones need an older public_suffix than Fastlane's.
gem "cocoapods", "~> 1.17"

# The released cocoapods-core needs activesupport 7, which has a known vulnerability
# (GHSA-8474-xrp6-wh69). This commit from CocoaPods' own repo allows the fixed version, but isn't
# released yet. Remove this line once rubygems.org has a cocoapods-core newer than 1.17.0.
gem "cocoapods-core", git: "https://github.com/CocoaPods/Core", ref: "192be1ad00bc6b5744183bbea4cd4d71e87a8c5b"
