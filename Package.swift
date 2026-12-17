// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "MossKit",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "MossKit",
            targets: ["MossKit"]
        ),
        .library(
            name: "MossKitExtension",
            targets: ["MossKitExtension"]
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/Tencent/MMKV.git",
            from: "2.4.0"
        )
    ],
    targets: [
        .target(
            name: "MossKitObjC",
            dependencies: [
                .product(name: "MMKV", package: "MMKV")
            ],
            path: "iOSMossKit/Classes",
            sources: [
                "Foundation/Category/OC/NSObject+Additions.m",
                "KeyValueCache/MSKeyValueCache.m",
                "UIKit/Category/OC/UIView+Additions.m",
                "UIKit/Category/OC/MSKeyboardAvoidance.m"
            ],
            publicHeadersPath: ".",
            cSettings: [
                .headerSearchPath("Foundation/Category/OC"),
                .headerSearchPath("KeyValueCache"),
                .headerSearchPath("UIKit/Category/OC")
            ]
        ),
        .target(
            name: "MossKitExtension",
            path: "iOSMossKit/Classes",
            exclude: [
                ".gitkeep",
                "Exports.swift",
                "Foundation/Category/OC",
                "KeyValueCache",
                "UIKit/Category/OC",
                "UIKit/Category/UIApplication+Additions.swift",
                "UIKit/Category/UIWindow+Additions.swift",
                "UIKit/Category/UIView+HitTestEdgeInsets.swift",
                "UIKit/Responder.swift",
                "UIKit/UIKitTool.swift"
            ],
            sources: [
                "Foundation",
                "Security",
                "ServiceCenter",
                "UIKit"
            ]
        ),
        .target(
            name: "MossKit",
            dependencies: [
                "MossKitExtension",
                "MossKitObjC"
            ],
            path: "iOSMossKit/Classes",
            sources: [
                "Exports.swift",
                "UIKit/Category/UIApplication+Additions.swift",
                "UIKit/Category/UIWindow+Additions.swift",
                "UIKit/Category/UIView+HitTestEdgeInsets.swift",
                "UIKit/Responder.swift",
                "UIKit/UIKitTool.swift"
            ]
        ),
        .testTarget(
            name: "MossKitTests",
            dependencies: ["MossKit"],
            path: "Tests/MossKitTests"
        ),
        .testTarget(
            name: "MossKitExtensionTests",
            dependencies: ["MossKitExtension"],
            path: "Tests/MossKitExtensionTests"
        ),
        .testTarget(
            name: "MossKitExtensionSecurityTests",
            dependencies: ["MossKitExtension"],
            path: "Tests/MossKitExtensionSecurityTests"
        )
    ]
)
