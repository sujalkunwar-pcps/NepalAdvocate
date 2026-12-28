# NepalAdvocate iOS (SwiftUI)

Native SwiftUI iOS client for **NepalAdvocate** — Nepal's AI-powered legal assistant, advocate directory, consultation booking, and document vault.

## Requirements

- Xcode 15+ (macOS)
- iOS 16.0+ deployment target
- Swift 5.9+

## Opening in Xcode

1. Open `ios-swift/NepalAdvocate/Package.swift` directly in Xcode (`File -> Open...`), **or** create an iOS App target in Xcode and add the `Sources/` folder to the target.
2. Select an iOS 16+ Simulator (e.g., iPhone 15 Pro) and press `Cmd + R` to build and run.

## Backend API Configuration

`APIService` (`Sources/Services/APIService.swift`) connects to the production Render backend by default:

- **Production:** `https://nepal-advocate.onrender.com/api`
- **Local Simulator:** `http://localhost:3000/api`

To switch to the local Node.js backend during Simulator testing, call:

```swift
APIService.shared.useLocalSimulator()
```

or set a custom URL via `APIService.shared.setBaseURL("http://localhost:3000/api")`.

> Note: If using `http://localhost:3000/api` in an Xcode `.xcodeproj` build, enable `Allow Arbitrary Loads in Local Networking` (`NSAllowsLocalNetworking = YES`) in `Info.plist`.

## Architecture

- `Sources/NepalAdvocateApp.swift` — App entry point injecting `AuthManager` and `ThemeManager`
- `Sources/Theme/AppTheme.swift` — Dribbble-inspired Light/Dark color tokens, typography, and spacing
- `Sources/Models/Models.swift` — `Codable` DTOs aligned with the Express/TypeScript backend
- `Sources/Services/APIService.swift` — `URLSession` `async/await` REST client with JWT Bearer authentication
- `Sources/Services/AuthManager.swift` — `@MainActor ObservableObject` managing auth state, OTP flows, profile updates, and `UserDefaults` persistence
- `Sources/Views/*` — SwiftUI screens and navigation
