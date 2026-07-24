// swift-tools-version: 6.0

import PackageDescription

let package = Package(
  name: "KanningemSwitcher",
  platforms: [
    .macOS(.v14)
  ],
  products: [
    .library(name: "SwitcherCore", targets: ["SwitcherCore"]),
    .library(name: "SwitcherLocalization", targets: ["SwitcherLocalization"]),
    .executable(name: "KanningemSwitcher", targets: ["KanningemSwitcherApp"]),
  ],
  targets: [
    .target(
      name: "SwitcherCore",
      resources: [
        .process("Resources")
      ]
    ),
    .target(name: "SwitcherLocalization"),
    .executableTarget(
      name: "KanningemSwitcherApp",
      dependencies: ["SwitcherCore", "SwitcherLocalization"],
      linkerSettings: [
        .linkedFramework("AppKit"),
        .linkedFramework("ApplicationServices"),
        .linkedFramework("Carbon"),
        .linkedFramework("CoreGraphics"),
      ]
    ),
    .testTarget(
      name: "SwitcherCoreTests",
      dependencies: ["SwitcherCore"]
    ),
    .testTarget(
      name: "SwitcherLocalizationTests",
      dependencies: ["SwitcherLocalization"]
    ),
  ],
  swiftLanguageModes: [.v5]
)
