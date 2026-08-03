import Foundation

/// Manages device list and device operations
final class DeviceManager {
    private let networkClient: NetworkClient
    private let authenticationManager: AuthenticationManager
    private let storageManager: StorageManager
    private let logger: SDKLogger

    private(set) var devices: [Device] = []

    init(
        networkClient: NetworkClient,
        authenticationManager: AuthenticationManager,
        storageManager: StorageManager = .shared,
        logger: SDKLogger = .shared
    ) {
        self.networkClient = networkClient
        self.authenticationManager = authenticationManager
        self.storageManager = storageManager
        self.logger = logger

        loadCachedDevices()
    }

    // MARK: - Device List Operations

    /// Fetch devices for the current user
    /// - Throws: SDKError if fetch fails
    /// - Returns: Array of Device objects
    func getDeviceList() async throws -> [Device] {
        logger.info("Fetching device list")

        guard let userID = authenticationManager.getUserID() else {
            logger.error("User not authenticated")
            throw SDKError.notAuthenticated
        }

        guard let token = authenticationManager.getAuthToken() else {
            logger.error("Authentication token not available")
            throw SDKError.tokenExpired
        }

        let request = GetDeviceListRequest(userID: userID)
        let endpoint = SDKConstants.API.endpoints.getDevices

        do {
            let response: DeviceListResponse = try await networkClient.post(
                endpoint: endpoint,
                body: request,
                authToken: token
            )

            self.devices = response.devices
            storageManager.saveDeviceList(response.devices)

            logger.info("Successfully fetched \(response.devices.count) devices")
            return response.devices
        } catch {
            logger.error("Failed to fetch device list", error: error)
            throw error
        }
    }

    /// Get cached devices (from storage)
    /// - Returns: Array of cached Device objects, or empty array if none cached
    func getCachedDevices() -> [Device] {
        return devices
    }

    /// Find a device by ID
    /// - Parameter id: The device ID to search for
    /// - Returns: Device if found, nil otherwise
    func getDevice(byID id: String) -> Device? {
        logger.debug("Searching for device with ID: \(id)")
        return devices.first { $0.id == id }
    }

    /// Find a device by device code
    /// - Parameter deviceCode: The device code to search for
    /// - Returns: Device if found, nil otherwise
    func getDevice(byDeviceCode deviceCode: String) -> Device? {
        logger.debug("Searching for device with code: \(deviceCode)")
        return devices.first { $0.deviceCode == deviceCode }
    }

    /// Get online devices
    /// - Returns: Array of online Device objects
    func getOnlineDevices() -> [Device] {
        return devices.filter { $0.status == .online }
    }

    /// Get offline devices
    /// - Returns: Array of offline Device objects
    func getOfflineDevices() -> [Device] {
        return devices.filter { $0.status == .offline }
    }

    /// Get active devices
    /// - Returns: Array of active Device objects
    func getActiveDevices() -> [Device] {
        return devices.filter { $0.isActive }
    }

    /// Get devices by location
    /// - Parameter location: The location to filter by
    /// - Returns: Array of Device objects matching the location
    func getDevices(byLocation location: String) -> [Device] {
        return devices.filter { $0.location == location }
    }

    // MARK: - Device Operations

    /// Refresh device list and update cache
    /// - Throws: SDKError if refresh fails
    func refreshDeviceList() async throws {
        _ = try await getDeviceList()
    }

    /// Clear cached devices
    func clearDeviceCache() {
        logger.debug("Clearing device cache")
        devices = []
        storageManager.removeDeviceList()
    }

    // MARK: - Private Methods

    private func loadCachedDevices() {
        if let cachedDevices = storageManager.getDeviceList() {
            logger.debug("Loading \(cachedDevices.count) devices from cache")
            self.devices = cachedDevices
        }
    }
}
