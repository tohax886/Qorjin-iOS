// swift-tools-version:5.9
// 键位映射与词语补全，不依赖 UIKit：可在 macOS / Linux / Windows 上用 `swift test` 测试
import PackageDescription

let package = Package(
    name: "QorjinCore",
    platforms: [.iOS(.v15), .macOS(.v12)],
    products: [
        .library(name: "QorjinCore", targets: ["QorjinCore"]),
    ],
    targets: [
        .target(name: "QorjinCore"),
        .testTarget(name: "QorjinCoreTests", dependencies: ["QorjinCore"]),
    ]
)
