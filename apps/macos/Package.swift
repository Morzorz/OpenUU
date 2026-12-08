// swift-tools-version: 6.0
import Foundation
import PackageDescription

// The static library lives in a different Cargo target directory when building
// for Intel macOS. Override it with OPENUU_CORE_LIB_DIR (relative to this package).
let coreLibSearchPath = ProcessInfo.processInfo.environment["OPENUU_CORE_LIB_DIR"] ?? "../../target/release"

let package = Package(
    name: "OpenUUMacOS",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "OpenUUApp", targets: ["OpenUUApp"])
    ],
    targets: [
        .systemLibrary(
            name: "COpenUUCore",
            path: "Sources/COpenUUCore"
        ),
        .executableTarget(
            name: "OpenUUApp",
            dependencies: ["COpenUUCore"],
            path: "Sources/OpenUUApp",
            linkerSettings: [
                .unsafeFlags(["-L\(coreLibSearchPath)", "-lopenuu_core"]),
                .linkedFramework("ScreenCaptureKit"),
                .linkedFramework("VideoToolbox"),
                .linkedFramework("CoreMedia"),
                .linkedFramework("CoreVideo"),
                .linkedFramework("AVFoundation"),
                .linkedFramework("AudioToolbox"),
                .linkedFramework("CoreAudio"),
                .linkedFramework("AppKit"),
                .linkedFramework("CoreGraphics"),
                .linkedFramework("Security"),
                .linkedFramework("ServiceManagement"),
                .linkedFramework("SystemConfiguration"),
                .linkedFramework("IOKit"),
            ]
        )
    ]
)
