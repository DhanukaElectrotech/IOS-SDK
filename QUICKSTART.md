# SafeOBuddy iOS SDK - Quick Start Guide

Get up and running with the SafeOBuddy SDK in 5 minutes.

## 1. Add SDK to Your Project (2 min)

### Xcode
1. File → Add Packages
2. Paste: `https://github.com/safebuddy/ios-sdk.git`
3. Select version: 1.0.0+
4. Choose your target
5. Click "Add Package"

### Swift Package
Add to `Package.swift`:
```swift
.package(url: "https://github.com/safebuddy/ios-sdk.git", from: "1.0.0")
```

## 2. Import and Initialize (1 min)

```swift
import SafeOBuddySDK

// In your app startup
let sdk = SafeOBuddySDK()
try await sdk.initialize()
```

## 3. Authenticate User (1 min)

```swift
try await sdk.authUser(
    username: "user@example.com",
    password: "password",
    appVersion: "1.0.0",
    appName: "MyApp"
)
```

## 4. Get Devices and Control Locks (1 min)

```swift
// Get all devices
let devices = try await sdk.getDeviceList()

// Open a lock
let device = devices.first!
let response = try await sdk.openLock(lockId: device.id)
print("Lock status: \(response.status)")

// Close a lock
let closeResponse = try await sdk.closeLock(lockId: device.id)

// Get lock history
let records = try await sdk.getLockRecords(deviceCode: device.deviceCode)
```

## 5. Handle Errors (1 min)

```swift
do {
    try await sdk.authUser(...)
} catch SDKError.invalidCredentials {
    print("Wrong username or password")
} catch SDKError.networkError(let msg) {
    print("Network error: \(msg)")
} catch let error as SDKError {
    print("SDK Error: \(error.localizedDescription)")
} catch {
    print("Unexpected error: \(error)")
}
```

## Common Tasks

### Check if User is Logged In
```swift
if sdk.isAuthenticated() {
    // User is logged in
}
```

### Get Cached Devices (Fast)
```swift
let devices = sdk.getCachedDevices()
```

### Find Device by Code
```swift
let device = sdk.getDevice(byDeviceCode: "DEVICE-123")
```

### Logout
```swift
sdk.logout()
```

### Configure Logging
```swift
sdk.setLogLevel(.debug)  // For debugging
sdk.setConsoleLogging(false)  // Disable in production
```

## Full Example in SwiftUI

```swift
import SwiftUI
import SafeOBuddySDK

@main
struct MyApp: App {
    @State private var sdk: SafeOBuddySDK?
    @State private var devices: [Device] = []
    
    var body: some Scene {
        WindowGroup {
            if sdk?.isAuthenticated() == true {
                // Show devices
                List(devices) { device in
                    Text(device.name)
                }
                .onAppear {
                    Task {
                        devices = try await sdk!.getDeviceList()
                    }
                }
            } else {
                // Show login
                VStack {
                    Button("Login") {
                        loginUser()
                    }
                }
            }
        }
        .onAppear {
            initializeSDK()
        }
    }
    
    private func initializeSDK() {
        Task {
            let newSDK = SafeOBuddySDK()
            try await newSDK.initialize()
            DispatchQueue.main.async {
                self.sdk = newSDK
            }
        }
    }
    
    private func loginUser() {
        Task {
            try await sdk?.authUser(
                username: "test@example.com",
                password: "password",
                appVersion: "1.0.0",
                appName: "MyApp"
            )
        }
    }
}
```

## Next Steps

- 📖 **Read** [README.md](README.md) for detailed API reference
- 🏗️ **Study** [ARCHITECTURE.md](ARCHITECTURE.md) for design patterns
- 📝 **Follow** [INTEGRATION_GUIDE.md](INTEGRATION_GUIDE.md) for complete integration
- 💻 **Run** [Example App](Example/SafeOBuddyExampleApp.swift) for real example
- ✅ **Complete** [BackendAPICheckList.md](BackendAPICheckList.md) with backend team

## Troubleshooting

| Problem | Solution |
|---------|----------|
| "SDK not initialized" | Call `try await sdk.initialize()` first |
| "Not authenticated" | Call `try await sdk.authUser(...)` before operations |
| No devices found | Call `try await sdk.getDeviceList()` to fetch |
| Lock operations fail | Check device is online and you have permission |
| Network timeouts | Check internet connection and API base URL |

## Key Classes

| Class | Purpose |
|-------|---------|
| `SafeOBuddySDK` | Main entry point - use this! |
| `Device` | Represents a lock device |
| `LockRecord` | Lock operation history |
| `SDKError` | All SDK errors |
| `SDKLogger` | For debugging |

## Need Help?

1. Check README.md for API reference
2. See Example app for usage patterns
3. Read INTEGRATION_GUIDE.md for detailed setup
4. Review error handling section below

## Error Handling Reference

```swift
SDKError.invalidCredentials      // Wrong password
SDKError.notAuthenticated        // Not logged in
SDKError.tokenExpired            // Need to login again
SDKError.networkError(String)    // No internet
SDKError.requestFailed(Int, String)  // Server error
SDKError.deviceNotFound          // Device doesn't exist
SDKError.lockOperationFailed(String) // Lock failed
SDKError.notInitialized          // SDK not initialized
```

---

**That's it!** You now have everything needed to build with SafeOBuddy SDK.

For more details, see the full documentation in this project.
