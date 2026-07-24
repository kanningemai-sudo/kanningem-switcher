// swift-tools-version: 6.0

import PackageDescription

let package = Package(
  name: "KanningemSwitcher",
  platforms: [
    .macOS(.v14)
  ],
  products: [
    .library(name: "SwitcherCore", targets: ["SwitcherCore"]),
    .executable(name: "KanningemSwitcher", targets: ["KanningemSwitcherApp"]),
  ],
  targets: [
    .target(
      name: "SwitcherCore",
      resources: [
        .process("Resources")
      ]
    ),
    .executableTarget(
      name: "KanningemSwitcherApp",
      dependencies: ["SwitcherCore"],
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
  ],
  swiftLanguageModes: [.v5]
)
