// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "AukaiApp",
  platforms: [
    .macOS(.v13),
  ],
  products: [
    .library(
      name: "AukaiCore",
      targets: ["AukaiCore"]
    ),
    .executable(
      name: "AukaiApp",
      targets: ["AukaiApp"]
    ),
  ],
  dependencies: [
    .package(url: "https://github.com/migueldeicaza/SwiftTerm.git", from: "1.2.0"),
  ],
  targets: [
    .target(
      name: "AukaiCore",
      path: "Sources/AukaiCore"
    ),
    .executableTarget(
      name: "AukaiApp",
      dependencies: [
        "AukaiCore",
        .product(name: "SwiftTerm", package: "SwiftTerm"),
      ],
      path: "Sources/AukaiApp"
    ),
    .testTarget(
      name: "AukaiCoreTests",
      dependencies: ["AukaiCore"],
      path: "Tests/AukaiCoreTests"
    ),
  ]
)
