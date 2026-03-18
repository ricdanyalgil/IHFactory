// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "IHFactory",
    platforms: [
        .iOS(.v17)
    ],
    dependencies: [
        // Firebase iOS SDK — add via Xcode: File > Add Package Dependencies
        // URL: https://github.com/firebase/firebase-ios-sdk
        // Version: 10.x.x (Up to Next Major)
        .package(
            url: "https://github.com/firebase/firebase-ios-sdk.git",
            from: "10.29.0"
        ),
    ],
    targets: [
        .target(
            name: "IHFactory",
            dependencies: [
                .product(name: "FirebaseAuth",      package: "firebase-ios-sdk"),
                .product(name: "FirebaseFirestore", package: "firebase-ios-sdk"),
                .product(name: "FirebaseStorage",   package: "firebase-ios-sdk"),
                .product(name: "FirebaseFunctions", package: "firebase-ios-sdk"),
            ],
            path: "IHFactory"
        ),
    ]
)
