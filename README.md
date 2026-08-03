# SafeOBuddy iOS SDK

A production-ready iOS SDK for integrating SafeOBuddy lock management functionality into iOS applications. Built with Swift and optimized for iOS 14+.

## Features

- 🔐 **User Authentication** - Secure login with username and password
- 📱 **Device Management** - Get list of devices and manage device status
- 🔓 **Lock Operations** - Open and close locks
- 📋 **Lock Records** - Retrieve lock operation history and audit logs
- 🔄 **Async/Await Support** - Modern Swift concurrency with async/await
- 📝 **Comprehensive Logging** - Built-in SDK logging for debugging
- 💾 **Local Caching** - Automatic device list caching
- 🛡️ **Error Handling** - Detailed error types and messages
- 📱 **iOS 14+** - Supports iOS 14 and later

## Installation

### Swift Package Manager

Add the following to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/safebuddy/ios-sdk.git", from: "1.0.0")
]
```

Or in Xcode:
1. File → Add Packages
2. Enter: `https://github.com/safebuddy/ios-sdk.git`
3. Select version: 1.0.0 or later
4. Add to project

### CocoaPods (Planned)

```bash
pod 'SafeOBuddySDK'
```

## Quick Start

### 1. Initialize the SDK

```swift
import SafeOBuddySDK

let sdk = SafeOBuddySDK()
try await sdk.initialize()
```

### 2. Authenticate User

```swift
try await sdk.authUser(
    username: "user@example.com",
    password: "password123",
    appVersion: "1.0.0",
    appName: "MyApp"
)
```

### 3. Get Device List

```swift
let devices = try await sdk.getDeviceList()
for device in devices {
    print("Device: \(device.name) - Status: \(device.status)")
}
```

### 4. Open a Lock

```swift
let lockID = devices.first?.id ?? ""
let response = try await sdk.openLock(lockId: lockID)
print("Lock status: \(response.status)")
```

### 5. Get Lock Records

```swift
if let device = devices.first {
    let records = try await sdk.getLockRecords(deviceCode: device.deviceCode)
    for record in records.records {
        print("Action: \(record.action) - Time: \(record.timestamp)")
    }
}
```

### 6. Logout

```swift
sdk.logout()
```

## API Reference

### SafeOBuddySDK (Main Class)

#### Initialization

```swift
// Default initialization
let sdk = SafeOBuddySDK()

// Custom configuration
let sdk = SafeOBuddySDK(
    baseURL: "https://custom-api.com/v1",
    urlSession: URLSession(configuration: .default),
    logLevel: .debug
)
```

#### Authentication

```swift
// Authenticate user
try await sdk.authUser(
    username: String,
    password: String,
    appVersion: String,
    appName: String
)

// Check authentication status
let authenticated = sdk.isAuthenticated()

// Logout
sdk.logout()
```

#### Device Management

```swift
// Get all devices
let devices = try await sdk.getDeviceList()

// Get cached devices (local storage)
let cachedDevices = sdk.getCachedDevices()

// Find device by ID
let device = sdk.getDevice(byID: "device-id")

// Find device by device code
let device = sdk.getDevice(byDeviceCode: "DEVICE-CODE-123")
```

#### Lock Operations

```swift
// Open a lock
let response = try await sdk.openLock(lockId: "lock-id", reason: "Manual override")

// Close a lock
let response = try await sdk.closeLock(lockId: "lock-id", reason: "Scheduled close")

// Get lock records
let records = try await sdk.getLockRecords(
    deviceCode: "device-code",
    limit: 50,
    offset: 0,
    startDate: "2024-01-01T00:00:00Z",
    endDate: "2024-01-31T23:59:59Z"
)
```

#### Configuration

```swift
// Set logging level
sdk.setLogLevel(.debug)

// Enable/disable console logging
sdk.setConsoleLogging(false)

// Get SDK version
let version = SafeOBuddySDK.getSDKVersion()
```

## Data Models

### Device

```swift
public struct Device: Codable, Identifiable {
    public let id: String
    public let deviceCode: String
    public let name: String
    public let status: DeviceStatus
    public let type: String?
    public let location: String?
    public let isActive: Bool
    public let firmwareVersion: String?
    public let batteryLevel: Int?
    public let lastSyncTime: String?
}

public enum DeviceStatus: String, Codable {
    case online
    case offline
    case error
    case unknown
}
```

### LockRecord

```swift
public struct LockRecord: Codable, Identifiable {
    public let id: String
    public let deviceCode: String
    public let action: LockAction
    public let status: LockStatus
    public let timestamp: String
    public let performedBy: String?
    public let duration: Int?
    public let verificationMethod: String?
}

public enum LockAction: String, Codable {
    case open
    case close
    case lock
    case unlock
    case unknown
}

public enum LockStatus: String, Codable {
    case locked
    case unlocked
    case jammed
    case offline
    case unknown
}
```

### LockOperationResponse

```swift
public struct LockOperationResponse: Codable {
    public let success: Bool
    public let lockID: String
    public let status: LockStatus
    public let timestamp: String
    public let message: String?
}
```

## Error Handling

The SDK provides comprehensive error handling through the `SDKError` enum:

```swift
do {
    try await sdk.authUser(
        username: "user",
        password: "pass",
        appVersion: "1.0.0",
        appName: "MyApp"
    )
} catch SDKError.invalidCredentials {
    print("Invalid credentials provided")
} catch SDKError.networkError(let message) {
    print("Network error: \(message)")
} catch SDKError.notAuthenticated {
    print("User not authenticated")
} catch let error as SDKError {
    print("SDK Error: \(error.localizedDescription)")
} catch {
    print("Unexpected error: \(error.localizedDescription)")
}
```

### Common Error Cases

- `.invalidCredentials` - Authentication failed due to invalid credentials
- `.notAuthenticated` - Operation attempted without user being authenticated
- `.tokenExpired` - Authentication token has expired
- `.networkError(String)` - Network communication failed
- `.deviceNotFound` - Requested device does not exist
- `.lockOperationFailed(String)` - Lock operation failed with specific reason
- `.notInitialized` - SDK has not been initialized

## Logging

The SDK includes comprehensive logging for debugging:

```swift
// Set log level
sdk.setLogLevel(.debug)  // Options: .debug, .info, .warning, .error

// Enable/disable console logging
sdk.setConsoleLogging(true)

// Access logger directly
SDKLogger.shared.debug("Custom message")
SDKLogger.shared.info("Info message")
SDKLogger.shared.warning("Warning message")
SDKLogger.shared.error("Error message", error: someError)
```

Logs are also captured by the system's `os.log` framework for instrument debugging.

## Caching

The SDK automatically caches device lists and authentication tokens:

```swift
// Get cached devices without network call
let devices = sdk.getCachedDevices()

// Clear cache when needed
deviceManager.clearDeviceCache()
```

## Example Usage

### Complete Example

```swift
import SwiftUI
import SafeOBuddySDK

@main
struct MyApp: App {
    @State private var sdk: SafeOBuddySDK?
    @State private var error: String?
    
    var body: some Scene {
        WindowGroup {
            VStack {
                if sdk?.isAuthenticated() == true {
                    DeviceListView(sdk: sdk!)
                } else {
                    LoginView { username, password in
                        Task {
                            do {
                                let newSDK = SafeOBuddySDK()
                                try await newSDK.initialize()
                                try await newSDK.authUser(
                                    username: username,
                                    password: password,
                                    appVersion: "1.0.0",
                                    appName: "MyApp"
                                )
                                self.sdk = newSDK
                            } catch {
                                self.error = error.localizedDescription
                            }
                        }
                    }
                }
            }
            .onAppear {
                Task {
                    do {
                        let newSDK = SafeOBuddySDK()
                        try await newSDK.initialize()
                        self.sdk = newSDK
                    } catch {
                        self.error = "Failed to initialize SDK"
                    }
                }
            }
        }
    }
}

struct DeviceListView: View {
    let sdk: SafeOBuddySDK
    @State private var devices: [Device] = []
    
    var body: some View {
        List(devices) { device in
            VStack(alignment: .leading) {
                Text(device.name).font(.headline)
                Text("Status: \(device.status.rawValue)")
                    .font(.caption)
                    .foregroundColor(device.status == .online ? .green : .red)
            }
        }
        .onAppear {
            Task {
                do {
                    self.devices = try await sdk.getDeviceList()
                } catch {
                    print("Failed to get devices: \(error.localizedDescription)")
                }
            }
        }
    }
}
```

## Testing

Run the test suite:

```bash
swift test
```

Or in Xcode:
```bash
Cmd + U
```

## Requirements

- iOS 14.0 or later
- Swift 5.9 or later
- Xcode 15.0 or later

## Architecture

The SDK follows clean architecture principles:

```
SafeOBuddySDK/
├── Sources/
│   ├── SafeOBuddySDK.swift         # Main public API
│   ├── Managers/                    # Business logic
│   │   ├── AuthenticationManager.swift
│   │   ├── DeviceManager.swift
│   │   └── LockManager.swift
│   ├── Network/                     # Network layer
│   │   └── NetworkClient.swift
│   ├── Models/                      # Data models
│   │   ├── AuthModels.swift
│   │   ├── DeviceModels.swift
│   │   └── LockModels.swift
│   ├── Error/                       # Error handling
│   │   └── SDKError.swift
│   ├── Constants/                   # Configuration
│   │   └── SDKConstants.swift
│   └── Utilities/                   # Helper classes
│       ├── SDKLogger.swift
│       └── StorageManager.swift
└── Tests/                           # Unit tests
```

## SOLID Principles

- **S**ingle Responsibility - Each class has one reason to change
- **O**pen/Closed - Open for extension, closed for modification
- **L**iskov Substitution - SDK contracts are consistent
- **I**nterface Segregation - Focused public APIs
- **D**ependency Inversion - Dependencies injected through constructors

## Contributing

Contributions are welcome! Please ensure:

1. Code follows Swift style guidelines
2. All tests pass
3. New features include tests
4. Documentation is updated

## License

MIT License - See LICENSE file for details

## Support

For issues, questions, or feature requests:

1. Check the [Issues](https://github.com/safebuddy/ios-sdk/issues) page
2. Create a new issue with detailed information
3. Contact the SafeOBuddy team

## Roadmap

- [ ] Confirm all backend API endpoints
- [ ] Add token refresh mechanism
- [ ] Implement biometric authentication
- [ ] Add WebSocket support for real-time updates
- [ ] CocoaPods distribution
- [ ] SPM binary target
- [ ] Enhanced offline mode
- [ ] Local encryption for sensitive data
- [ ] Push notifications integration
- [ ] Analytics integration

## Backend API Requirements

Before using the SDK in production, confirm the following with the backend team:

- [ ] API endpoint URLs and paths
- [ ] Request/response JSON structure
- [ ] Authentication token format and expiry
- [ ] Error response format
- [ ] Pagination implementation
- [ ] Rate limiting policies
- [ ] Supported query parameters
- [ ] TLS/SSL requirements

See `BackendAPICheckList.md` for complete requirements.
