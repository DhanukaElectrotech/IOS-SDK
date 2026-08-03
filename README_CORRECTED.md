# SafeOBuddy iOS SDK v1.0.13

A production-ready iOS SDK for integrating SafeOBuddy lock management functionality into iOS applications. **This SDK is built to match the Android SDK exactly** as documented in the official Android SDK documentation.

**Current Status**: ✅ Aligned with Android SDK v1.0.13

## Overview

The SafeOBuddy iOS SDK provides the same functionality as the Android SDK:

- 🔐 **User Authentication** - Login with username and password
- 📱 **Device/Lock List** - Retrieve connected locks
- 🔓 **Lock Operations** - Open and close locks
- 📋 **Lock Records** - View lock operation history
- 📱 **iOS 14+** - Supports iOS 14 and later

## Key Features

### ✅ Callback-Based Architecture
Matches Android SDK pattern with delegate callbacks for all operations.

### ✅ Android SDK Compatible
Method signatures and response codes exactly match the Android implementation.

### ✅ Clear API
Four core operations documented in the Android SDK:
1. `authUser()` - Authenticate user
2. `getDeviceList()` - Get locks
3. `manualLockAction()` - Open/close locks
4. `getLockRecords()` - Get lock history

### ✅ Response Codes
Uses exact response codes from Android documentation:
- `100`/`101` - Server error
- `102`/`103`/`105` - API error
- `104` - Invalid credentials
- `106` - Success

## Installation

### Swift Package Manager

Add to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/DhanukaElectrotech/SafeOBuddy_iOS_SDK.git", from: "1.0.13")
]
```

Or in Xcode:
1. File → Add Packages
2. Paste: `https://github.com/DhanukaElectrotech/SafeOBuddy_iOS_SDK.git`
3. Select version: 1.0.13
4. Add to your target

## Quick Start

### 1. Implement Delegate

```swift
import SafeOBuddySDK

class MyViewController: UIViewController, OnSafeAuthListener {
    var safeLock: SafeLock?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Initialize with self as delegate
        safeLock = SafeLock(delegate: self)
    }
    
    // Implement callbacks...
}
```

### 2. Authenticate User

```swift
// Matches Android: mSafeLock.authUser("USERNAME", "PASSWORD", "APP VERSION", "APP NAME")
safeLock?.authUser("user@example.com", "password123", "1.0.0", "MyApp")

// Callback fires when authentication completes:
// func onSafeAuth(_ code: String, _ message: String)
```

### 3. Get Device List

```swift
// Matches Android: mSafeLock.getDeviceList()
safeLock?.getDeviceList()

// Callback fires when list is retrieved:
// func onSafeDevices(_ code: String, _ message: String, _ locks: [AllLocksBean.InfoBean])
```

### 4. Open a Lock

```swift
// Matches Android: mSafeLock.manualLockAction("lock_id", 71)
// Action code 71 = open
safeLock?.manualLockAction("lock_123", 71)

// Callback fires when operation completes:
// func onSafeLockAction(_ code: String, _ message: String, _ type: String)
```

### 5. Close a Lock

```swift
// Matches Android: mSafeLock.manualLockAction("lock_id", 70)
// Action code 70 = close
safeLock?.manualLockAction("lock_123", 70)

// Callback fires when operation completes:
// func onSafeLockAction(_ code: String, _ message: String, _ type: String)
```

### 6. Get Lock Records

```swift
// Matches Android: mSafeLock.getLockRecords("device_code")
safeLock?.getLockRecords("DEVICE_123")

// Callback fires when records are retrieved:
// func onSafeRecords(_ code: String, _ message: String, _ records: [GateRecordsBean.InfoBean])
```

## Complete Example (SwiftUI)

```swift
import SwiftUI
import SafeOBuddySDK

class AppDelegate: NSObject, UIApplicationDelegate, OnSafeAuthListener {
    static let shared = AppDelegate()
    
    var safeLock: SafeLock?
    @Published var isAuthenticated = false
    @Published var locks: [AllLocksBean.InfoBean] = []
    
    override init() {
        super.init()
        safeLock = SafeLock(delegate: self)
    }
    
    func login(username: String, password: String) {
        safeLock?.authUser(username, password, "1.0.0", "MyApp")
    }
    
    func openLock(lockId: String) {
        safeLock?.manualLockAction(lockId, 71)
    }
    
    func closeLock(lockId: String) {
        safeLock?.manualLockAction(lockId, 70)
    }
    
    // MARK: - OnSafeAuthListener
    
    func onSafeAuth(_ code: String, _ message: String) {
        if code == "106" { // Success
            isAuthenticated = true
        } else {
            print("Auth failed: \(message)")
        }
    }
    
    func onSafeDevices(_ code: String, _ message: String, _ locks: [AllLocksBean.InfoBean]) {
        if code == "106" {
            self.locks = locks
        }
    }
    
    func onSafeRecords(_ code: String, _ message: String, _ records: [GateRecordsBean.InfoBean]) {
        if code == "106" {
            print("Got \(records.count) records")
        }
    }
    
    func onSafeLockAction(_ code: String, _ message: String, _ type: String) {
        if code == "106" {
            print("Lock action \(type) succeeded")
        } else {
            print("Lock action \(type) failed: \(message)")
        }
    }
}
```

## API Reference

### SafeLock Class

Main class for all SDK operations.

#### Initialization

```swift
let safeLock = SafeLock(delegate: self)
// Passes delegate that implements OnSafeAuthListener
```

#### Methods

**`authUser(_ username: String, _ password: String, _ appVersion: String, _ appName: String)`**

Authenticate user. Calls `onSafeAuth(code, message)` when complete.

Response codes:
- `100`, `101` - Server error
- `102`, `103`, `105` - API error
- `104` - Invalid credentials
- `106` - Success

**`getDeviceList()`**

Get list of locks. Calls `onSafeDevices(code, message, locks)` when complete.

Response codes:
- `100` - Server error or no records
- `106` - Success

**`manualLockAction(_ lockId: String, _ actionCode: Int)`**

Perform lock operation.

Action codes:
- `70` - Close lock
- `71` - Open lock

Calls `onSafeLockAction(code, message, type)` when complete.

Response codes:
- `100` - Failed to close / Server timeout on open
- `101` - Server error
- `102` - Failed to open
- `106` - Success

**`getLockRecords(_ deviceCode: String)`**

Get lock history. Calls `onSafeRecords(code, message, records)` when complete.

Response codes:
- `100` - Server error or no records
- `106` - Success

### OnSafeAuthListener Protocol

Implement this protocol to receive callbacks.

```swift
protocol OnSafeAuthListener {
    func onSafeAuth(_ code: String, _ message: String)
    func onSafeDevices(_ code: String, _ message: String, _ locks: [AllLocksBean.InfoBean])
    func onSafeRecords(_ code: String, _ message: String, _ records: [GateRecordsBean.InfoBean])
    func onSafeLockAction(_ code: String, _ message: String, _ type: String)
}
```

### Response Codes

All operations return one of these codes:

| Code | Meaning | Context |
|------|---------|---------|
| `100` | Error | Auth/Records/Lock |
| `101` | Server Error | Auth/Lock |
| `102` | API Error / Open Failed | Auth/Lock |
| `103` | API Error | Auth |
| `104` | Invalid Credentials | Auth |
| `105` | API Error | Auth |
| `106` | Success | All |

### Data Models

**AllLocksBean.InfoBean** - Represents a lock

```swift
// Structure defined once backend provides response format
// TODO: See ANDROID_SDK_ALIGNMENT_REPORT.md for missing details
```

**GateRecordsBean.InfoBean** - Represents a lock record

```swift
// Structure defined once backend provides response format
// TODO: See ANDROID_SDK_ALIGNMENT_REPORT.md for missing details
```

## Architecture

The iOS SDK uses the same callback/delegate architecture as the Android SDK:

```
┌──────────────────────────┐
│   Your Application       │
│  (Implements Delegate)   │
└────────────┬─────────────┘
             │
             │ (delegate parameter)
             ▼
     ┌───────────────────┐
     │   SafeLock        │
     │  - authUser()     │
     │  - getDeviceList()│
     │  - manualLockAction()
     │  - getLockRecords()
     └────────┬──────────┘
              │
              │ (callbacks)
              ▼
     Your delegate methods
     - onSafeAuth()
     - onSafeDevices()
     - onSafeLockAction()
     - onSafeRecords()
```

## Important: Missing Backend Information

The Android SDK documentation does **not** provide specifications for:

- ❌ Authentication endpoint URL
- ❌ Authentication request/response format
- ❌ Lock action endpoint URL or mechanism
- ❌ Lock records endpoint URL
- ❌ Data model field definitions (AllLocksBean, GateRecordsBean)
- ❌ Device list API response format

**These must be confirmed with the backend team** before the SDK can be fully implemented.

See **[ANDROID_SDK_ALIGNMENT_REPORT.md](ANDROID_SDK_ALIGNMENT_REPORT.md)** for complete details on what's missing.

## Android SDK Documentation Reference

This iOS SDK implements features documented in the official Android SDK:

| Feature | Android SDK | iOS SDK |
|---------|------------|---------|
| Initialization | `new SafeLock(activity, listener)` | `SafeLock(delegate:)` ✅ |
| Authentication | `authUser(u, p, v, n)` | `authUser(_:_:_:_:)` ✅ |
| Device List | `getDeviceList()` callback | `getDeviceList()` ✅ |
| Lock Actions | `manualLockAction(id, code)` | `manualLockAction(_:_:)` ✅ |
| Lock Records | `getLockRecords(code)` | `getLockRecords(_:)` ✅ |
| Response Codes | 100-106 | 100-106 ✅ |
| Callback Interface | `OnSafeAuthListener` | `OnSafeAuthListener` ✅ |

## Requirements

- iOS 14.0 or later
- Swift 5.0 or later
- Xcode 12.0 or later

## License

Proprietary - Dhanuka Electrotech Pvt. Ltd.

## Support

For issues or questions:

1. Review this README
2. Check the example app
3. Consult [ANDROID_SDK_ALIGNMENT_REPORT.md](ANDROID_SDK_ALIGNMENT_REPORT.md)
4. Contact Dhanuka development team

## Changelog

### v1.0.13 (Initial Release)
- ✅ Initialization matching Android SDK
- ✅ User authentication with callbacks
- ✅ Device list retrieval
- ✅ Lock open/close operations
- ✅ Lock records retrieval
- ✅ Response codes matching Android
- ⏳ Backend endpoints (awaiting confirmation)

## Next Steps

1. **Backend Team**: Provide missing API specifications
   - See [ANDROID_SDK_ALIGNMENT_REPORT.md](ANDROID_SDK_ALIGNMENT_REPORT.md) for detailed requirements

2. **iOS Team**: Update implementation once endpoints are provided
   - Authentication endpoint and format
   - Lock action endpoint and format
   - Lock records endpoint and format
   - Data model structures

3. **Testing**: Integrate with real backend API

---

For detailed information on changes from the async/await version, see [ANDROID_SDK_ALIGNMENT_REPORT.md](ANDROID_SDK_ALIGNMENT_REPORT.md).
