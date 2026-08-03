# SafeOBuddy iOS SDK - Integration Guide

A step-by-step guide for integrating the SafeOBuddy SDK into iOS applications.

## Prerequisites

- Xcode 15.0 or later
- iOS 14.0 or later deployment target
- Swift 5.9 or later
- Git (for SPM)
- SafeOBuddy account credentials

## Installation

### Option 1: Swift Package Manager (Recommended)

#### 1.1 Add Dependency to Package.swift

For a Swift Package project:

```swift
dependencies: [
    .package(url: "https://github.com/safebuddy/ios-sdk.git", from: "1.0.0")
],
targets: [
    .target(
        name: "YourApp",
        dependencies: ["SafeOBuddySDK"]
    )
]
```

#### 1.2 Add Dependency in Xcode

For an Xcode project:

1. File → Add Packages
2. Paste repository URL: `https://github.com/safebuddy/ios-sdk.git`
3. Select "Up to Next Major Version" (1.0.0)
4. Select target: Your App
5. Click "Add Package"

#### 1.3 Verify Installation

```swift
import SafeOBuddySDK

// Build the project
// Command + B in Xcode
```

### Option 2: CocoaPods (Coming Soon)

```bash
# Podfile
pod 'SafeOBuddySDK'

pod install
```

## Basic Setup

### Step 1: Create SDK Instance

```swift
import SafeOBuddySDK
import SwiftUI

@main
struct MyApp: App {
    @State private var sdk: SafeOBuddySDK?
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(sdk)
        }
        .onAppear {
            initializeSDK()
        }
    }
    
    private func initializeSDK() {
        Task {
            do {
                // Create SDK instance with default configuration
                let newSDK = SafeOBuddySDK()
                
                // Initialize the SDK
                try await newSDK.initialize()
                
                // Update state on main thread
                DispatchQueue.main.async {
                    self.sdk = newSDK
                }
            } catch {
                print("Failed to initialize SDK: \(error.localizedDescription)")
            }
        }
    }
}
```

### Step 2: Authenticate User

```swift
import SafeOBuddySDK

struct LoginView: View {
    @EnvironmentObject var sdk: SafeOBuddySDK?
    @State private var username = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        VStack(spacing: 20) {
            TextField("Username", text: $username)
                .textFieldStyle(.roundedBorder)
            
            SecureField("Password", text: $password)
                .textFieldStyle(.roundedBorder)
            
            if let error = errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            Button("Login") {
                handleLogin()
            }
            .disabled(isLoading || username.isEmpty || password.isEmpty)
        }
    }
    
    private func handleLogin() {
        guard let sdk = sdk else { return }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                try await sdk.authUser(
                    username: username,
                    password: password,
                    appVersion: "1.0.0",
                    appName: "MyApp"
                )
                
                // Login successful
                DispatchQueue.main.async {
                    isLoading = false
                    // Navigate to main app
                }
            } catch let error as SDKError {
                DispatchQueue.main.async {
                    errorMessage = error.localizedDescription
                    isLoading = false
                }
            } catch {
                DispatchQueue.main.async {
                    errorMessage = "Unexpected error: \(error.localizedDescription)"
                    isLoading = false
                }
            }
        }
    }
}
```

### Step 3: Fetch and Display Devices

```swift
import SafeOBuddySDK

struct DeviceListView: View {
    @EnvironmentObject var sdk: SafeOBuddySDK?
    @State private var devices: [Device] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationStack {
            VStack {
                if isLoading {
                    ProgressView()
                } else if devices.isEmpty {
                    Text("No devices found")
                        .foregroundColor(.gray)
                } else {
                    List(devices) { device in
                        DeviceRow(device: device)
                    }
                }
                
                if let error = errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .padding()
                }
            }
            .navigationTitle("Devices")
            .toolbar {
                Button(action: loadDevices) {
                    Image(systemName: "arrow.clockwise")
                }
            }
            .onAppear {
                loadDevices()
            }
            .refreshable {
                loadDevices()
            }
        }
    }
    
    private func loadDevices() {
        guard let sdk = sdk else { return }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let fetchedDevices = try await sdk.getDeviceList()
                
                DispatchQueue.main.async {
                    self.devices = fetchedDevices
                    isLoading = false
                }
            } catch {
                DispatchQueue.main.async {
                    errorMessage = "Failed to load devices: \(error.localizedDescription)"
                    isLoading = false
                }
            }
        }
    }
}

struct DeviceRow: View {
    let device: Device
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(device.name)
                .font(.headline)
            
            HStack {
                Text("Status: \(device.status.rawValue)")
                    .foregroundColor(device.status == .online ? .green : .red)
                
                Spacer()
                
                if let battery = device.batteryLevel {
                    Text("Battery: \(battery)%")
                        .font(.caption)
                }
            }
            .font(.caption)
            .foregroundColor(.gray)
        }
    }
}
```

### Step 4: Perform Lock Operations

```swift
import SafeOBuddySDK

struct LockControlView: View {
    @EnvironmentObject var sdk: SafeOBuddySDK?
    let device: Device
    
    @State private var isOperating = false
    @State private var statusMessage: String?
    
    var body: some View {
        VStack(spacing: 20) {
            Text(device.name)
                .font(.headline)
            
            HStack(spacing: 20) {
                Button(action: openLock) {
                    Label("Open", systemImage: "lock.open.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(isOperating)
                
                Button(action: closeLock) {
                    Label("Close", systemImage: "lock.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(isOperating)
            }
            
            if let message = statusMessage {
                Text(message)
                    .font(.caption)
                    .foregroundColor(.green)
            }
            
            Spacer()
        }
        .padding()
    }
    
    private func openLock() {
        performLockOperation(.open) { response in
            statusMessage = "Lock opened successfully"
        }
    }
    
    private func closeLock() {
        performLockOperation(.close) { response in
            statusMessage = "Lock closed successfully"
        }
    }
    
    private func performLockOperation(_ action: LockAction, completion: @escaping (LockOperationResponse) -> Void) {
        guard let sdk = sdk else { return }
        
        isOperating = true
        statusMessage = nil
        
        Task {
            do {
                let response: LockOperationResponse
                
                if action == .open {
                    response = try await sdk.openLock(lockId: device.id)
                } else {
                    response = try await sdk.closeLock(lockId: device.id)
                }
                
                DispatchQueue.main.async {
                    completion(response)
                    isOperating = false
                    
                    // Auto-hide message after 2 seconds
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        statusMessage = nil
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    statusMessage = "Failed: \(error.localizedDescription)"
                    isOperating = false
                }
            }
        }
    }
}
```

### Step 5: View Lock Records

```swift
import SafeOBuddySDK

struct LockRecordsView: View {
    @EnvironmentObject var sdk: SafeOBuddySDK?
    let device: Device
    
    @State private var records: [LockRecord] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationStack {
            VStack {
                if isLoading {
                    ProgressView()
                } else if records.isEmpty {
                    Text("No lock records")
                        .foregroundColor(.gray)
                } else {
                    List(records) { record in
                        LockRecordRow(record: record)
                    }
                }
                
                if let error = errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .padding()
                }
            }
            .navigationTitle("Lock Records")
            .onAppear {
                loadRecords()
            }
            .refreshable {
                loadRecords()
            }
        }
    }
    
    private func loadRecords() {
        guard let sdk = sdk else { return }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let response = try await sdk.getLockRecords(
                    deviceCode: device.deviceCode,
                    limit: 50,
                    offset: 0
                )
                
                DispatchQueue.main.async {
                    self.records = response.records
                    isLoading = false
                }
            } catch {
                DispatchQueue.main.async {
                    errorMessage = "Failed to load records: \(error.localizedDescription)"
                    isLoading = false
                }
            }
        }
    }
}

struct LockRecordRow: View {
    let record: LockRecord
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(record.action.rawValue.uppercased())
                    .font(.caption)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(record.action == .open ? Color.green : Color.red)
                    .foregroundColor(.white)
                    .cornerRadius(4)
                
                Spacer()
                
                Text(record.timestamp)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            if let performedBy = record.performedBy {
                Text("By: \(performedBy)")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
    }
}
```

## Advanced Configuration

### Custom Network Configuration

```swift
// Use custom base URL
let sdk = SafeOBuddySDK(
    baseURL: "https://custom-api.safebuddy.com/v2",
    logLevel: .debug
)

try await sdk.initialize()
```

### Custom URLSession

```swift
// Create custom URLSession with specific configuration
let config = URLSessionConfiguration.default
config.waitsForConnectivity = true
config.timeoutIntervalForRequest = 60
config.timeoutIntervalForResource = 300

let session = URLSession(configuration: config)

let sdk = SafeOBuddySDK(urlSession: session)
try await sdk.initialize()
```

### Logging Configuration

```swift
// Set logging level
sdk.setLogLevel(.debug)

// Disable console logging (useful for production)
sdk.setConsoleLogging(false)

// Access logger directly
SDKLogger.shared.info("Custom log message")
```

## Error Handling Best Practices

### Comprehensive Error Handling

```swift
func performOperation() async {
    do {
        let devices = try await sdk.getDeviceList()
        // Handle success
    } catch SDKError.notAuthenticated {
        // User needs to login
        navigateToLogin()
    } catch SDKError.networkError(let message) {
        // Network connectivity issue
        showNetworkError(message)
    } catch SDKError.requestFailed(let code, let message) {
        // Server returned an error
        showServerError(code: code, message: message)
    } catch SDKError.tokenExpired {
        // Token expired, need to refresh
        try await refreshToken()
    } catch let error as SDKError {
        // Other SDK errors
        showErrorAlert(error.localizedDescription)
    } catch {
        // Unexpected errors
        showErrorAlert("An unexpected error occurred")
    }
}
```

### User-Friendly Error Messages

```swift
func mapErrorToUserMessage(_ error: Error) -> String {
    if let sdkError = error as? SDKError {
        switch sdkError {
        case .invalidCredentials:
            return "Please check your username and password"
        case .networkError:
            return "Network connection failed. Please check your internet."
        case .deviceNotFound:
            return "Device not found. It may have been removed."
        case .lockOperationFailed(let reason):
            return "Lock operation failed: \(reason)"
        default:
            return sdkError.localizedDescription
        }
    }
    return "An unexpected error occurred"
}
```

## State Management

### Using EnvironmentObject

```swift
@main
struct MyApp: App {
    @StateObject private var viewModel = AppViewModel()
    
    var body: some Scene {
        WindowGroup {
            if viewModel.isAuthenticated {
                MainView()
            } else {
                LoginView()
            }
        }
        .environmentObject(viewModel)
    }
}

class AppViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var sdk: SafeOBuddySDK?
    @Published var errorMessage: String?
    
    func initialize() {
        Task {
            do {
                let newSDK = SafeOBuddySDK()
                try await newSDK.initialize()
                DispatchQueue.main.async {
                    self.sdk = newSDK
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
}
```

### Using Combine (Optional)

```swift
import Combine

class AppViewModel: ObservableObject {
    @Published var devices: [Device] = []
    @Published var isLoading = false
    
    private var cancellables = Set<AnyCancellable>()
    
    func loadDevices() {
        isLoading = true
        
        Task {
            do {
                let devices = try await sdk.getDeviceList()
                DispatchQueue.main.async {
                    self.devices = devices
                    self.isLoading = false
                }
            } catch {
                DispatchQueue.main.async {
                    self.isLoading = false
                }
            }
        }
    }
}
```

## Caching Strategy

### Device List Caching

```swift
struct DeviceListView: View {
    @EnvironmentObject var sdk: SafeOBuddySDK?
    
    var body: some View {
        VStack {
            // Show cached devices while loading
            List(sdk?.getCachedDevices() ?? []) { device in
                Text(device.name)
            }
        }
        .onAppear {
            // Refresh in background
            Task {
                do {
                    try await sdk?.getDeviceList()
                } catch {
                    // Use cached data if refresh fails
                }
            }
        }
    }
}
```

## Testing Integration

### Unit Testing with Mock SDK

```swift
import XCTest
@testable import SafeOBuddySDK

class MockNetworkClient: NetworkClient {
    var mockDevices: [Device]?
    var shouldThrowError = false
    
    override func post<T>(...) async throws -> T {
        if shouldThrowError {
            throw SDKError.networkError("Mock error")
        }
        if let devices = mockDevices {
            return devices as! T
        }
        throw SDKError.invalidResponse
    }
}

class DeviceListViewModelTests: XCTestCase {
    func testLoadDevices() async throws {
        let viewModel = DeviceListViewModel()
        
        // Mock network response
        let mockDevices = [
            Device(id: "1", deviceCode: "DEV001", name: "Lock 1", status: .online, isActive: true),
            Device(id: "2", deviceCode: "DEV002", name: "Lock 2", status: .offline, isActive: true)
        ]
        
        // Simulate loading
        await viewModel.loadDevices()
        
        // Verify results
        XCTAssertEqual(viewModel.devices.count, 2)
        XCTAssertEqual(viewModel.devices[0].name, "Lock 1")
    }
}
```

### Manual Testing Checklist

- [ ] Test login with valid credentials
- [ ] Test login with invalid credentials
- [ ] Test device list loading
- [ ] Test device filtering
- [ ] Test open lock operation
- [ ] Test close lock operation
- [ ] Test lock records fetching
- [ ] Test network error handling
- [ ] Test authentication expiry
- [ ] Test logout functionality
- [ ] Test offline caching
- [ ] Test app backgrounding/resuming

## Deployment Checklist

### Before Release

- [ ] Update API base URL to production
- [ ] Disable debug logging in production builds
- [ ] Remove test credentials
- [ ] Update app version number
- [ ] Test with real backend
- [ ] Add crash reporting (Sentry, etc.)
- [ ] Configure analytics
- [ ] Perform security audit
- [ ] Test on multiple iOS versions
- [ ] Test on various devices
- [ ] Verify all error messages are user-friendly

### Release Build Configuration

```swift
#if DEBUG
let logLevel = SDKLogger.LogLevel.debug
let isConsoleLoggingEnabled = true
#else
let logLevel = SDKLogger.LogLevel.warning
let isConsoleLoggingEnabled = false
#endif

let sdk = SafeOBuddySDK(logLevel: logLevel)
sdk.setConsoleLogging(isConsoleLoggingEnabled)
```

## Troubleshooting

### Common Integration Issues

**Issue**: "SDK not initialized" error
```swift
// Solution: Always initialize before use
try await sdk.initialize()
```

**Issue**: "Not authenticated" error  
```swift
// Solution: Authenticate user first
try await sdk.authUser(username: "...", password: "...", ...)
```

**Issue**: Devices list is empty
```swift
// Solution: Verify you have devices in backend
// Try clearing cache and refreshing
sdk.getCachedDevices()  // Returns empty
let devices = try await sdk.getDeviceList()  // Fetch fresh
```

**Issue**: Network timeouts
```swift
// Solution: Create custom URLSession with longer timeout
let config = URLSessionConfiguration.default
config.timeoutIntervalForRequest = 60  // 60 seconds
let session = URLSession(configuration: config)
let sdk = SafeOBuddySDK(urlSession: session)
```

## Support & Resources

- **Documentation**: See README.md and ARCHITECTURE.md
- **Example App**: Check Example/ directory
- **Issues**: Report at GitHub issues
- **API Status**: Check backend API checklist (BackendAPICheckList.md)

---

**Last Updated**: 2024
**SDK Version**: 1.0.0
**iOS Minimum**: 14.0
