// swift-tools-version: 6.0
import PackageDescription

// アーキテクチャは limit7412/github_notifications_slack の構成を Swift に写像したもの（issue #1 方針コメント参照）。
// ResizerCore（＋CStb）は Lambda 非依存のライブラリターゲットとし、
// Lambda Runtime API への依存は実行ターゲット Bootstrap に閉じ込める。
let package = Package(
    name: "VRCDiscordImageResizer",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        // Lambda の zip 同梱物はこの単一バイナリ（receiver / processor を _HANDLER でディスパッチ）
        .executable(name: "bootstrap", targets: ["Bootstrap"]),
        .library(name: "ResizerCore", targets: ["ResizerCore"]),
    ],
    targets: [
        .executableTarget(
            name: "Bootstrap",
            dependencies: ["ResizerCore"]
        ),
        .target(
            name: "ResizerCore",
            dependencies: ["CStb"]
        ),
        .target(
            name: "CStb"
        ),
        .testTarget(
            name: "ResizerCoreTests",
            dependencies: ["ResizerCore", "CStb"]
        ),
    ]
)
