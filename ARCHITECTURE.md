# SafeOBuddy iOS SDK - Architecture Documentation

## Overview

The SafeOBuddy iOS SDK is built using a clean, layered architecture that follows SOLID principles and iOS best practices. The SDK is designed to be:

- **Modular**: Each component has a single responsibility
- **Testable**: Dependencies are injected for easy unit testing
- **Maintainable**: Clear separation of concerns
- **Scalable**: Easy to extend with new features
- **Type-Safe**: Full Swift type system utilization

## Architecture Layers

```
┌─────────────────────────────────────────────┐
│         Public API (SafeOBuddySDK)          │
│         - User-facing methods               │
│         - Initialization                    │
│         - Authentication                    │
│         - Device & Lock Management          │
└──────────────────┬──────────────────────────┘
                   │
┌──────────────────▼──────────────────────────┐
│    Managers (Business Logic Layer)          │
│ ┌──────────────┐ ┌──────────────────────┐  │
│ │ Auth Manager │ │ Device Manager       │  │
│ └──────────────┘ │ Lock Manager         │  │
│                  └──────────────────────┘  │
└──────────────────┬──────────────────────────┘
                   │
┌──────────────────▼──────────────────────────┐
│    Network Layer (HTTP Communication)       │
│ - NetworkClient                             │
│ - Request/Response handling                 │
│ - Error mapping                             │
└──────────────────┬──────────────────────────┘
                   │
┌──────────────────▼──────────────────────────┐
│    Data Models (Codable)                    │
│ - Request Models                            │
│ - Response Models                           │
│ - Domain Objects                            │
└──────────────────┬──────────────────────────┘
                   │
┌──────────────────▼──────────────────────────┐
│    Utilities & Support                      │
│ - Storage Manager (UserDefaults)            │
│ - Logger (os.log + Console)                 │
│ - Error Handling                            │
│ - Constants & Configuration                 │
└─────────────────────────────────────────────┘
```

## Component Details

### 1. Public API Layer (SafeOBuddySDK.swift)

**Responsibility**: Expose the SDK's public interface to client applications

**Key Methods**:
- `initialize()` - Initialize the SDK
- `authUser()` - Authenticate user
- `logout()` - Logout user
- `getDeviceList()` - Fetch devices
- `openLock()` - Open a lock
- `closeLock()` - Close a lock
- `getLockRecords()` - Fetch lock history

**Key Features**:
- Single entry point for all SDK functionality
- Delegates to manager classes for actual implementation
- Provides user-friendly async/await API
- Configuration methods for logging and settings

**Design Pattern**: Facade Pattern
- Simplifies complex subsystems
- Provides unified interface
- Hides internal complexity

### 2. Manager Classes (Business Logic Layer)

#### AuthenticationManager

**Responsibility**: Handle user authentication and token management

**Key Responsibilities**:
- Authenticate users with credentials
- Manage auth token lifecycle
- Check authentication state
- Persist auth data
- Handle logout

**Dependencies**:
- NetworkClient (for API calls)
- StorageManager (for token persistence)
- SDKLogger (for logging)

**State Management**:
```swift
- isAuthenticated: Bool
- currentToken: String?
- currentUserID: String?
```

**TODO Items**:
- Implement token refresh endpoint once backend confirms it

#### DeviceManager

**Responsibility**: Manage device list and device operations

**Key Responsibilities**:
- Fetch device list from backend
- Cache devices locally
- Filter devices (by status, location, active state)
- Search devices (by ID, device code)
- Sync device updates

**Dependencies**:
- NetworkClient
- AuthenticationManager (for auth validation)
- StorageManager (for caching)
- SDKLogger

**Caching Strategy**:
- Devices cached in UserDefaults after fetch
- Cache automatically loaded on manager init
- Cache cleared on logout

#### LockManager

**Responsibility**: Handle lock operations and lock records

**Key Responsibilities**:
- Open locks
- Close locks
- Fetch lock records/history
- Validate lock operations
- Handle operation responses

**Dependencies**:
- NetworkClient
- AuthenticationManager (for auth validation)
- SDKLogger

**Constraints**:
- Requires authentication before operations
- Validates lock ID and device code
- Handles operation-specific errors

### 3. Network Layer (NetworkClient.swift)

**Responsibility**: Handle all HTTP communication with backend

**Key Features**:
- Generic request/response handling with Codable
- URLSession-based HTTP client
- Automatic header management
- Request signing with auth token
- Response validation and error mapping
- Timeout handling
- Logging of all requests/responses

**Generic Methods**:
```swift
func request<T: Codable>(endpoint:method:body:headers:authToken:)
func get<T: Codable>(endpoint:headers:authToken:)
func post<T: Codable>(endpoint:body:headers:authToken:)
func put<T: Codable>(endpoint:body:headers:authToken:)
func delete<T: Codable>(endpoint:headers:authToken:)
```

**Error Handling**:
- Maps HTTP status codes to SDKError
- Decodes API error responses
- Provides detailed error messages

**Design Pattern**: Repository Pattern
- Abstracts HTTP details from business logic
- Enables easy testing with mock NetworkClient
- Single source of truth for API communication

### 4. Data Models (Models/)

#### AuthModels
- `AuthenticationRequest` - Login request
- `AuthenticationResponse` - Login response with token
- `ErrorResponse` - Standard error response format
- `APIResponse<T>` - Generic API response wrapper

#### DeviceModels
- `Device` - Individual device/lock
- `DeviceStatus` - Device status enum
- `GetDeviceListRequest` - Request model
- `DeviceListResponse` - Response model

#### LockModels
- `OpenLockRequest` / `CloseLockRequest` - Operation requests
- `LockOperationResponse` - Operation response
- `GetLockRecordsRequest` - Request model
- `LockRecordsResponse` - Response model
- `LockRecord` - Individual record/event
- `LockAction` - Action type enum
- `LockStatus` - Status enum

**Design Pattern**: Value Objects
- Immutable data structures
- Codable for JSON serialization
- Type-safe representations of backend data

### 5. Error Handling (Error/SDKError.swift)

**Hierarchy**:
```
SDKError (enum, LocalizedError)
├── Authentication Errors
│   ├── invalidCredentials
│   ├── authenticationFailed
│   ├── tokenExpired
│   └── notAuthenticated
├── Network Errors
│   ├── networkError
│   ├── requestFailed
│   ├── invalidResponse
│   ├── noInternetConnection
│   ├── timeoutError
│   └── invalidURL
├── Device/Lock Errors
│   ├── deviceNotFound
│   ├── lockNotFound
│   ├── lockOperationFailed
│   └── invalidDeviceState
├── Validation Errors
│   ├── invalidInput
│   ├── missingParameter
│   └── validationError
├── SDK Errors
│   ├── notInitialized
│   ├── initializationFailed
│   └── sdkConfigurationError
├── Encoding/Decoding Errors
│   ├── decodingError
│   └── encodingError
└── unknown

ResponseCode (enum)
├── 200 - success
├── 201 - created
├── 400 - badRequest
├── 401 - unauthorized
├── 404 - notFound
└── 500+ - serverError
```

**Design Pattern**: Enum-based Errors
- Type-safe error handling
- Localizable error descriptions
- Failure reasons for debugging

### 6. Utilities

#### StorageManager

**Responsibility**: Persist SDK data locally

**Key Features**:
- Token storage/retrieval
- User ID storage/retrieval
- Device list caching
- Generic Codable storage
- Clear all function

**Implementation**: UserDefaults
- Synchronous API (no blocking in async context)
- Per-app sandbox
- Survives app restart

#### SDKLogger

**Responsibility**: Comprehensive logging for debugging

**Features**:
- Multiple log levels: debug, info, warning, error
- Console output
- os.log framework integration
- File/function/line information
- Timestamp formatting

**Usage**:
```swift
SDKLogger.shared.debug("Debug message")
SDKLogger.shared.info("Info message")
SDKLogger.shared.warning("Warning message")
SDKLogger.shared.error("Error", error: someError)
```

**Configuration**:
```swift
sdk.setLogLevel(.debug)
sdk.setConsoleLogging(false)
```

### 7. Constants & Configuration

**SDKConstants** provides:
- API base URL and endpoints
- HTTP defaults (timeout, headers)
- SDK version and name
- Storage keys
- All configuration in one place

**Advantages**:
- Single source of truth for configuration
- Easy to update for different environments
- Clear placeholder TODOs for backend team

## Data Flow

### Authentication Flow

```
┌─────────────────────────────────────────┐
│  User calls sdk.authUser(...)           │
└────────────────┬────────────────────────┘
                 │
┌────────────────▼────────────────────────┐
│  SafeOBuddySDK delegates to             │
│  AuthenticationManager.authenticate()   │
└────────────────┬────────────────────────┘
                 │
┌────────────────▼────────────────────────┐
│  AuthenticationManager validates input   │
│  Creates AuthenticationRequest           │
└────────────────┬────────────────────────┘
                 │
┌────────────────▼────────────────────────┐
│  NetworkClient.post(endpoint:body:...)  │
│  - Builds URL                            │
│  - Adds headers                          │
│  - Encodes request body (JSON)           │
└────────────────┬────────────────────────┘
                 │
┌────────────────▼────────────────────────┐
│  URLSession makes HTTP POST request     │
│  Backend /auth/login endpoint           │
└────────────────┬────────────────────────┘
                 │
┌────────────────▼────────────────────────┐
│  Receive response, validate status      │
│  Decode JSON to AuthenticationResponse  │
└────────────────┬────────────────────────┘
                 │
┌────────────────▼────────────────────────┐
│  AuthenticationManager updates state:   │
│  - currentToken = response.token        │
│  - currentUserID = response.userID      │
│  - isAuthenticated = true               │
└────────────────┬────────────────────────┘
                 │
┌────────────────▼────────────────────────┐
│  StorageManager persists:               │
│  - Token to UserDefaults                │
│  - User ID to UserDefaults              │
└────────────────┬────────────────────────┘
                 │
┌────────────────▼────────────────────────┐
│  Return to user (no exception thrown)   │
└─────────────────────────────────────────┘
```

### Device Fetch Flow

```
User calls sdk.getDeviceList()
    ↓
DeviceManager.getDeviceList()
    ↓
Validates authentication (checks token)
    ↓
Creates GetDeviceListRequest
    ↓
NetworkClient.post() with auth token
    ↓
Backend /devices/list endpoint
    ↓
Receive DeviceListResponse
    ↓
Update manager.devices
    ↓
StorageManager caches devices
    ↓
Return [Device]
```

### Lock Operation Flow

```
User calls sdk.openLock(lockId:reason:)
    ↓
LockManager.openLock()
    ↓
Validates: authentication, lockID not empty
    ↓
Creates OpenLockRequest
    ↓
NetworkClient.post() with auth token
    ↓
Backend /lock/open endpoint
    ↓
Receive LockOperationResponse
    ↓
Return response
```

## Concurrency Model

### Async/Await (Swift 5.9+)

All network operations use `async/await` for modern concurrency:

```swift
// Caller
async {
    try await sdk.authUser(...)
}

// SDK Implementation
func authUser(...) async throws {
    let response = try await networkClient.post(...)
    // Awaits URLSession data(for:) completion
}
```

**Benefits**:
- No callback hell
- Easier error handling with try/catch
- Thread-safe with actor models
- Automatic cancellation support

## Dependency Injection

The SDK uses constructor injection for dependencies:

```swift
// SafeOBuddySDK creates and owns managers
let sdk = SafeOBuddySDK(baseURL: custom, urlSession: custom)

// AuthenticationManager receives dependencies
let authManager = AuthenticationManager(
    networkClient: networkClient,
    storageManager: storageManager,
    logger: logger
)
```

**Advantages**:
- Easy to test with mock objects
- Loose coupling between components
- Clear dependency graph
- Flexible configuration

## SOLID Principles Applied

### Single Responsibility
- Each class has one reason to change
- SafeOBuddySDK: Public API
- AuthenticationManager: Auth logic
- NetworkClient: HTTP communication
- StorageManager: Local persistence

### Open/Closed
- NetworkClient is open for extension (new HTTP methods)
- Managers are closed for modification
- Error handling is extensible

### Liskov Substitution
- URLSession can be replaced with mock in tests
- StorageManager can be replaced with custom implementation
- All error types conform to LocalizedError

### Interface Segregation
- Managers expose only needed methods
- No fat interfaces forcing unused methods
- Clear public API boundaries

### Dependency Inversion
- Depends on abstractions (protocols for testing)
- High-level modules (SDK) don't depend on low-level (Network)
- Managers injected as dependencies

## Testing Strategy

### Unit Testing

```swift
// Mock NetworkClient for testing
class MockNetworkClient: NetworkClient {
    var mockResponse: AuthenticationResponse?
    var mockError: SDKError?
    
    override func post<T>(...) async throws -> T {
        if let error = mockError {
            throw error
        }
        return mockResponse as! T
    }
}

// Test AuthenticationManager
func testAuthentication() async throws {
    let mockClient = MockNetworkClient()
    let manager = AuthenticationManager(networkClient: mockClient)
    
    mockClient.mockResponse = AuthenticationResponse(
        token: "test-token",
        userID: "user-123",
        username: "test"
    )
    
    try await manager.authenticate(username: "test", password: "pass", ...)
    
    XCTAssertTrue(manager.isAuthenticated)
}
```

### Integration Testing

- Use URLSession with test URLs
- Mock backend with test server
- Test full flows end-to-end

### Manual Testing

- Use Example app for manual verification
- Test with real backend (once available)
- Verify logging output

## Security Considerations

### Token Management
- Tokens stored in UserDefaults (encrypted by OS)
- Token included in Authorization header
- Token cleared on logout

### Request Validation
- Input validation before API calls
- Response validation (status codes)
- Error details for debugging (safe)

### Network Security
- TLS/SSL required (URL validation)
- Certificate pinning supported (future enhancement)
- Timeout configured (30 seconds)

### Data Protection
- Sensitive data not logged (passwords)
- HTTP-only Codable models
- Clear error messages (no data leakage)

## Performance Considerations

### Caching
- Device list cached in UserDefaults
- Loaded automatically on SDK init
- Manual refresh when needed

### Network
- 30-second timeout per request
- Automatic retry not implemented (future)
- Request batching supported (future)

### Memory
- Managers properly deallocated
- No retain cycles
- Efficient data structures

## Future Enhancements

### Planned Features
1. Token refresh mechanism
2. WebSocket support for real-time updates
3. Biometric authentication
4. Offline mode with local sync
5. Request batching
6. Automatic retry with exponential backoff

### Potential Optimizations
1. Response caching with expiry
2. Request deduplication
3. Image loading for devices
4. Background fetch for device updates

## Configuration Checklist

Before production deployment:

- [ ] Backend API base URL configured
- [ ] All endpoint paths confirmed
- [ ] Request/response formats verified
- [ ] Authentication mechanism tested
- [ ] Error handling covers all cases
- [ ] Logging configuration appropriate
- [ ] Performance tested with real data
- [ ] Security review completed
- [ ] Crash logging integrated
- [ ] Analytics configured

## Troubleshooting

### Common Issues

**SDK not initialized error**
- Call `try await sdk.initialize()` first

**Not authenticated error**
- Call `try await sdk.authUser(...)` before other operations

**Device list is empty**
- Call `sdk.getDeviceList()` to fetch fresh data
- Check `getCachedDevices()` for cached data

**Lock operation failed**
- Verify lock is online (device status)
- Check user has permission
- Review lock records for state

**Network timeout**
- Check internet connection
- Verify backend is reachable
- Check firewall/proxy settings

---

**Last Updated**: 2024
**SDK Version**: 1.0.0
**Compatible iOS**: 14.0+
