import Foundation

/// Manages lock operations and lock records
final class LockManager {
    private let networkClient: NetworkClient
    private let authenticationManager: AuthenticationManager
    private let logger: SDKLogger

    init(
        networkClient: NetworkClient,
        authenticationManager: AuthenticationManager,
        logger: SDKLogger = .shared
    ) {
        self.networkClient = networkClient
        self.authenticationManager = authenticationManager
        self.logger = logger
    }

    // MARK: - Lock Operations

    /// Open a lock
    /// - Parameters:
    ///   - lockID: The ID of the lock to open
    ///   - reason: Optional reason for opening the lock
    /// - Throws: SDKError if operation fails
    /// - Returns: LockOperationResponse containing operation status
    func openLock(lockID: String, reason: String? = nil) async throws -> LockOperationResponse {
        logger.info("Attempting to open lock: \(lockID)")

        guard let userID = authenticationManager.getUserID() else {
            logger.error("User not authenticated")
            throw SDKError.notAuthenticated
        }

        guard let token = authenticationManager.getAuthToken() else {
            logger.error("Authentication token not available")
            throw SDKError.tokenExpired
        }

        guard !lockID.isEmpty else {
            logger.error("Invalid lock ID provided")
            throw SDKError.invalidInput("Lock ID cannot be empty")
        }

        let request = OpenLockRequest(lockID: lockID, userID: userID, reason: reason)
        let endpoint = SDKConstants.API.endpoints.openLock

        do {
            let response: LockOperationResponse = try await networkClient.post(
                endpoint: endpoint,
                body: request,
                authToken: token
            )

            logger.info("Lock opened successfully: \(lockID)")
            return response
        } catch {
            logger.error("Failed to open lock", error: error)
            throw SDKError.lockOperationFailed(error.localizedDescription)
        }
    }

    /// Close a lock
    /// - Parameters:
    ///   - lockID: The ID of the lock to close
    ///   - reason: Optional reason for closing the lock
    /// - Throws: SDKError if operation fails
    /// - Returns: LockOperationResponse containing operation status
    func closeLock(lockID: String, reason: String? = nil) async throws -> LockOperationResponse {
        logger.info("Attempting to close lock: \(lockID)")

        guard let userID = authenticationManager.getUserID() else {
            logger.error("User not authenticated")
            throw SDKError.notAuthenticated
        }

        guard let token = authenticationManager.getAuthToken() else {
            logger.error("Authentication token not available")
            throw SDKError.tokenExpired
        }

        guard !lockID.isEmpty else {
            logger.error("Invalid lock ID provided")
            throw SDKError.invalidInput("Lock ID cannot be empty")
        }

        let request = CloseLockRequest(lockID: lockID, userID: userID, reason: reason)
        let endpoint = SDKConstants.API.endpoints.closeLock

        do {
            let response: LockOperationResponse = try await networkClient.put(
                endpoint: endpoint,
                body: request,
                authToken: token
            )

            logger.info("Lock closed successfully: \(lockID)")
            return response
        } catch {
            logger.error("Failed to close lock", error: error)
            throw SDKError.lockOperationFailed(error.localizedDescription)
        }
    }

    // MARK: - Lock Records

    /// Fetch lock records for a device
    /// - Parameters:
    ///   - deviceCode: The device code for which to fetch records
    ///   - limit: Maximum number of records to fetch (default: 50)
    ///   - offset: Offset for pagination (default: 0)
    ///   - startDate: Optional start date filter (ISO 8601 format)
    ///   - endDate: Optional end date filter (ISO 8601 format)
    /// - Throws: SDKError if fetch fails
    /// - Returns: LockRecordsResponse containing lock records
    func getLockRecords(
        deviceCode: String,
        limit: Int = 50,
        offset: Int = 0,
        startDate: String? = nil,
        endDate: String? = nil
    ) async throws -> LockRecordsResponse {
        logger.info("Fetching lock records for device: \(deviceCode)")

        guard let userID = authenticationManager.getUserID() else {
            logger.error("User not authenticated")
            throw SDKError.notAuthenticated
        }

        guard let token = authenticationManager.getAuthToken() else {
            logger.error("Authentication token not available")
            throw SDKError.tokenExpired
        }

        guard !deviceCode.isEmpty else {
            logger.error("Invalid device code provided")
            throw SDKError.invalidInput("Device code cannot be empty")
        }

        let request = GetLockRecordsRequest(
            deviceCode: deviceCode,
            userID: userID,
            limit: limit,
            offset: offset,
            startDate: startDate,
            endDate: endDate
        )

        let endpoint = SDKConstants.API.endpoints.getLockRecords

        do {
            let response: LockRecordsResponse = try await networkClient.post(
                endpoint: endpoint,
                body: request,
                authToken: token
            )

            logger.info("Successfully fetched \(response.count) lock records")
            return response
        } catch {
            logger.error("Failed to fetch lock records", error: error)
            throw error
        }
    }
}
