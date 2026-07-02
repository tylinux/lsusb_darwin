// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "lsusb",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .executable(
            name: "lsusb",
            targets: ["lsusb"]
        )
    ],
    targets: [
        .executableTarget(
            name: "lsusb",
            linkerSettings: [
                .linkedFramework("IOKit")
            ]
        )
    ]
)
