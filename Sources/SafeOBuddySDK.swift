import Foundation

/// Main SDK class for SafeOBuddy
///
/// This is the primary entry point for integrating SafeOBuddy functionality into iOS applications.
///
/// Example usage:
/// ```swift
/// let sdk = SafeOBuddySDK()
/// try await sdk.initialize()
/// try await sdk.authUser(username: "user", password: "pass", appVersion: "1.0.0", appName: "MyApp")
/// let devices = try await sdk.getDeviceList()
/// try await sdk.openLock(lockId: "lock123")
/// ```
public final class SafeOBuddySDK {
    private let networkClient: NetworkClient
    private let authenticationManager: AuthenticationManager
    private let deviceManager: DeviceManager
    private let lockManager: LockManager
    private let logger: SDKLogger

    private(set) var isInitialized: Bool = false

    /// Initialize the SDK with default configuration
    public init() {
        self.logger = SDKLogger.shared
        self.networkClient = NetworkClient(logger: logger)
        self.authenticationManager = AuthenticationManager(networkClient: networkClient, logger: logger)
        self.deviceManager = DeviceManager(networkClient: networkClient, authenticationManager: authenticationManager, logger: logger)
        self.lockManager = LockManager(networkClient: networkClient, authenticationManager: authenticationManager, logger: logger)
    }

    /// Initialize the SDK with custom configuration
    /// - Parameters:
    ///   - baseURL: Custom API base URL (optional)
    ///   - urlSession: Custom URLSession (optional)
    ///   - logLevel: SDK logging level (default: .info)
    public init(baseURL: String? = nil, urlSession: URLSession? = nil, logLevel: SDKLogger.LogLevel = .info) {
        self.logger = SDKLogger.shared
        self.logger.logLevel = logLevel

        let networkClient = NetworkClient(
            urlSession: urlSession ?? .shared,
            baseURL: baseURL ?? SDKConstants.API.baseURL,
            logger: logger
        )
        self.networkClient = networkClient
        self.authenticationManager = AuthenticationManager(networkClient: networkClient, logger: logger)
        self.deviceManager = DeviceManager(networkClient: networkClient, authenticationManager: authenticationManager, logger: logger)
        self.lockManager = LockManager(networkClient: networkClient, authenticationManager: authenticationManager, logger: logger)
    }

    // MARK: - Initialization

    /// Initialize the SDK
    /// This should be called once at app startup
    /// - Throws: SDKError if initialization fails
    public func initialize() async throws {
        logger.info("Initializing SafeOBuddySDK v\(SDKConstants.sdkVersion)")

        isInitialized = true
        logger.info("SafeOBuddySDK initialized successfully")
    }

    /// Check if SDK is initialized
    /// - Returns: true if SDK is initialized, false otherwise
    public func isSDKInitialized() -> Bool {
        return isInitialized
    }

    // MARK: - Authentication

    /// Authenticate user with credentials
    /// - Parameters:
    ///   - username: User's username
    ///   - password: User's password
    ///   - appVersion: Application version (e.g., "1.0.0")
    ///   - appName: Application name (e.g., "MyApp")
    /// - Throws: SDKError if authentication fails
    public func authUser(
        username: String,
        password: String,
        appVersion: String,
        appName: String
    ) async throws {
        logger.info("Authenticating user: \(username)")

        guard isInitialized else {
            logger.error("SDK not initialized")
            throw SDKError.notInitialized
        }

        try await authenticationManager.authenticate(
            username: username,
            password: password,
            appVersion: appVersion,
            appName: appName
        )

        logger.info("User authenticated successfully")
    }

    /// Logout current user
    public func logout() {
        logger.info("Logging out user")
        authenticationManager.logout()
        deviceManager.clearDeviceCache()
    }

    /// Check if user is authenticated
    /// - Returns: true if user is authenticated, false otherwise
    public func isAuthenticated() -> Bool {
        return authenticationManager.isUserAuthenticated()
    }

    // MARK: - Device Management

    /// Get list of devices for the authenticated user
    /// - Throws: SDKError if operation fails
    /// - Returns: Array of Device objects
    public func getDeviceList() async throws -> [Device] {
        logger.info("Getting device list")

        guard isInitialized else {
            logger.error("SDK not initialized")
            throw SDKError.notInitialized
        }

        return try await deviceManager.getDeviceList()
    }

    /// Get cached devices (from local storage)
    /// - Returns: Array of cached Device objects
    public func getCachedDevices() -> [Device] {
        return deviceManager.getCachedDevices()
    }

    /// Get a device by its ID
    /// - Parameter id: The device ID
    /// - Returns: Device object if found, nil otherwise
    public func getDevice(byID id: String) -> Device? {
        return deviceManager.getDevice(byID: id)
    }

    /// Get a device by its device code
    /// - Parameter deviceCode: The device code
    /// - Returns: Device object if found, nil otherwise
    public func getDevice(byDeviceCode deviceCode: String) -> Device? {
        return deviceManager.getDevice(byDeviceCode: deviceCode)
    }

    // MARK: - Lock Operations

    /// Open a lock
    /// - Parameters:
    ///   - lockId: The ID of the lock to open
    ///   - reason: Optional reason for opening the lock
    /// - Throws: SDKError if operation fails
    /// - Returns: LockOperationResponse containing operation status
    public func openLock(lockId: String, reason: String? = nil) async throws -> LockOperationResponse {
        logger.info("Opening lock: \(lockId)")

        guard isInitialized else {
            logger.error("SDK not initialized")
            throw SDKError.notInitialized
        }

        return try await lockManager.openLock(lockID: lockId, reason: reason)
    }

    /// Close a lock
    /// - Parameters:
    ///   - lockId: The ID of the lock to close
    ///   - reason: Optional reason for closing the lock
    /// - Throws: SDKError if operation fails
    /// - Returns: LockOperationResponse containing operation status
    public func closeLock(lockId: String, reason: String? = nil) async throws -> LockOperationResponse {
        logger.info("Closing lock: \(lockId)")

        guard isInitialized else {
            logger.error("SDK not initialized")
            throw SDKError.notInitialized
        }

        return try await lockManager.closeLock(lockID: lockId, reason: reason)
    }

    /// Get lock records for a device
    /// - Parameters:
    ///   - deviceCode: The device code for which to fetch records
    ///   - limit: Maximum number of records to fetch (default: 50)
    ///   - offset: Offset for pagination (default: 0)
    ///   - startDate: Optional start date filter (ISO 8601 format)
    ///   - endDate: Optional end date filter (ISO 8601 format)
    /// - Throws: SDKError if operation fails
    /// - Returns: LockRecordsResponse containing lock records
    public func getLockRecords(
        deviceCode: String,
        limit: Int = 50,
        offset: Int = 0,
        startDate: String? = nil,
        endDate: String? = nil
    ) async throws -> LockRecordsResponse {
        logger.info("Getting lock records for device: \(deviceCode)")

        guard isInitialized else {
            logger.error("SDK not initialized")
            throw SDKError.notInitialized
        }

        return try await lockManager.getLockRecords(
            deviceCode: deviceCode,
            limit: limit,
            offset: offset,
            startDate: startDate,
            endDate: endDate
        )
    }

    // MARK: - SDK Configuration

    /// Set SDK logging level
    /// - Parameter level: The desired logging level
    public func setLogLevel(_ level: SDKLogger.LogLevel) {
        logger.logLevel = level
    }

    /// Enable or disable console logging
    /// - Parameter enabled: true to enable console logging, false to disable
    public func setConsoleLogging(_ enabled: Bool) {
        logger.enableConsoleLogging = enabled
    }

    /// Get current SDK version
    /// - Returns: SDK version string
    public static func getSDKVersion() -> String {
        return SDKConstants.sdkVersion
    }
}
