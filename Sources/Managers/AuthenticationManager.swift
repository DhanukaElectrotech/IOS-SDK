import Foundation

/// Manages user authentication and token lifecycle
final class AuthenticationManager {
    private let networkClient: NetworkClient
    private let storageManager: StorageManager
    private let logger: SDKLogger

    private(set) var isAuthenticated: Bool = false
    private(set) var currentUserID: String?
    private(set) var currentToken: String?

    init(
        networkClient: NetworkClient,
        storageManager: StorageManager = .shared,
        logger: SDKLogger = .shared
    ) {
        self.networkClient = networkClient
        self.storageManager = storageManager
        self.logger = logger

        restoreAuthenticationState()
    }

    // MARK: - Authentication

    /// Authenticate user with credentials
    /// - Parameters:
    ///   - username: User's username
    ///   - password: User's password
    ///   - appVersion: Application version
    ///   - appName: Application name
    /// - Throws: SDKError if authentication fails
    func authenticate(
        username: String,
        password: String,
        appVersion: String,
        appName: String
    ) async throws {
        logger.info("Attempting to authenticate user: \(username)")

        guard !username.isEmpty, !password.isEmpty else {
            logger.error("Invalid credentials provided")
            throw SDKError.invalidCredentials
        }

        let request = AuthenticationRequest(
            username: username,
            password: password,
            appVersion: appVersion,
            appName: appName
        )

        let endpoint = SDKConstants.API.endpoints.authenticate
        let response: AuthenticationResponse = try await networkClient.post(
            endpoint: endpoint,
            body: request
        )

        logger.info("Authentication successful for user: \(username)")

        currentToken = response.token
        currentUserID = response.userID
        isAuthenticated = true

        storageManager.saveAuthToken(response.token)
        storageManager.saveUserID(response.userID)
    }

    /// Logout user and clear authentication state
    func logout() {
        logger.info("Logging out user")

        currentToken = nil
        currentUserID = nil
        isAuthenticated = false

        storageManager.removeAuthToken()
        storageManager.removeUserID()
        storageManager.removeDeviceList()
    }

    /// Refresh authentication token if needed
    /// TODO: Implement token refresh endpoint once backend confirms the endpoint
    func refreshToken() async throws {
        logger.warning("Token refresh not yet implemented - awaiting backend endpoint specification")
        throw SDKError.tokenRefreshFailed
    }

    // MARK: - State Management

    /// Check if user is authenticated
    func isUserAuthenticated() -> Bool {
        return isAuthenticated && currentToken != nil
    }

    /// Get current authentication token
    func getAuthToken() -> String? {
        return currentToken
    }

    /// Get current user ID
    func getUserID() -> String? {
        return currentUserID
    }

    // MARK: - Private Methods

    private func restoreAuthenticationState() {
        if let token = storageManager.getAuthToken(),
           let userID = storageManager.getUserID() {
            logger.debug("Restoring authentication state from storage")
            currentToken = token
            currentUserID = userID
            isAuthenticated = true
        }
    }
}
