// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "NEAdaptiveUIKit",
  platforms: [.iOS(.v15), .macOS(.v12)],
  products: [.library(name: "NEAdaptiveUIKit", targets: ["NEAdaptiveUIKit"])],
  targets: [
    .target(name: "NEAdaptiveUIKit", path: "NEAdaptiveUIKit/Classes"),
    .testTarget(name: "NEAdaptiveUIKitTests", dependencies: ["NEAdaptiveUIKit"]),
    .testTarget(name: "NEAdaptiveUIKitCustomerTests", dependencies: ["NEAdaptiveUIKit"]),
  ]
)
