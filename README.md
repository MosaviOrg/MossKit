# MossKit

MossKit provides reusable Foundation, UIKit, security, caching, and service
registration utilities for applications on Apple platforms.

Foundation helpers include asynchronous operations, minimum-duration tasks, and
text template interpolation with UTF-16 action ranges, calendar month-end
calculation through `Date.endOfMonth`, and `RelativeTimeFormatter` with a
caller-configurable locale.

UIKit image helpers include `UIImage.resizedForTargetImageSize(_:)`, which
downscales images to fit a target pixel size without upscaling. Nil or
nonpositive target dimensions leave the image unchanged.

The installation examples below use the `2.0.2` tag. Public API compatibility
follows semantic versioning.

## Products

| Product | Description |
|---|---|
| `MossKit` | Complete app-facing library, including MMKV-backed caching and APIs that require the main application environment |
| `MossKitExtension` | App-extension-safe utilities without MMKV or APIs that depend on `UIApplication.shared` |

`MossKit` re-exports `MossKitExtension`, so main application targets only need
to import `MossKit`. App extensions should depend on and import
`MossKitExtension` directly.

## Requirements

- iOS 15 or later
- Xcode 15 or later
- Swift 5.9 or later
- CocoaPods 1.15 or later (CocoaPods integration only)

## Installation

### Swift Package Manager

In Xcode, select **File > Add Package Dependencies** and enter:

```text
https://github.com/MosaviOrg/MossKit.git
```

For a package manifest, add:

```swift
.package(
    url: "https://github.com/MosaviOrg/MossKit.git",
    from: "2.0.0"
)
```

Then add the product required by each target:

```swift
// Main application target
.product(name: "MossKit", package: "MossKit")

// App extension target
.product(name: "MossKitExtension", package: "MossKit")
```

### CocoaPods

For a main application target:

```ruby
pod 'MossKit',
    :git => 'https://github.com/MosaviOrg/MossKit.git',
    :tag => '2.0.2'
```

For an app extension target:

```ruby
pod 'MossKitExtension',
    :git => 'https://github.com/MosaviOrg/MossKit.git',
    :tag => '2.0.2'
```

Use an immutable semantic version tag for release builds.

## Security

`MSKeyValueCache` is intended for non-sensitive values. Store secrets in an
appropriate Keychain-backed solution and prefer authenticated encryption for
new protocols.

Report vulnerabilities according to the [Security Policy](SECURITY.md).

## Development

See [CONTRIBUTING.md](CONTRIBUTING.md) for the contribution workflow and
required validation.

To run the example application:

```bash
cd Example
pod install
open iOSMossKit.xcworkspace
```

## License

Copyright (C) 2026 Mosavi

MossKit is licensed under the GNU Affero General Public License v3.0. See
[LICENSE](LICENSE).

Third-party or derived material remains subject to its applicable upstream
terms. See [Third-Party Notices](THIRD_PARTY_NOTICES.md).

## Code of Conduct and Trademarks

Everyone taking part in this project is expected to follow the
[Code of Conduct](CODE_OF_CONDUCT.md). "Mosavi", the Mosavi logo, and the
Mosavi app icons are trademarks and are not licensed under the AGPL; see
[TRADEMARKS.md](TRADEMARKS.md) before publishing a fork.
