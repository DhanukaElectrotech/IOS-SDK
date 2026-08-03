import Foundation

// MARK: - Authentication Request Models

/// Request model for user authentication
public struct AuthenticationRequest: Codable {
    public let username: String
    public let password: String
    public let appVersion: String
    public let appName: String

    /// TODO: Confirm if additional fields are required (device ID, platform, etc.)

    public init(
        username: String,
        password: String,
        appVersion: String,
        appName: String
    ) {
        self.username = username
        self.password = password
        self.appVersion = appVersion
        self.appName = appName
    }

    enum CodingKeys: String, CodingKey {
        case username
        case password
        case appVersion = "app_version"
        case appName = "app_name"
    }
}

// MARK: - Authentication Response Models

/// Response model for authentication
public struct AuthenticationResponse: Codable {
    public let token: String
    public let userID: String
    public let username: String

    /// TODO: Confirm if additional fields are included (expiry, refresh token, etc.)
    public let expiresIn: Int?

    enum CodingKeys: String, CodingKey {
        case token
        case userID = "user_id"
        case username
        case expiresIn = "expires_in"
    }
}

/// API Error Response
public struct ErrorResponse: Codable {
    public let code: Int
    public let message: String
    public let details: String?

    enum CodingKeys: String, CodingKey {
        case code
        case message
        case details
    }
}

/// Generic API Response wrapper
public struct APIResponse<T: Codable>: Codable {
    public let status: String
    public let data: T?
    public let error: ErrorResponse?

    enum CodingKeys: String, CodingKey {
        case status
        case data
        case error
    }
}
