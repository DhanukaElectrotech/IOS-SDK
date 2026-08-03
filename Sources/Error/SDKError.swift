import Foundation

/// Represents all possible errors that can occur within the SafeOBuddy SDK
public enum SDKError: LocalizedError, Equatable {
    // MARK: - Authentication Errors
    case invalidCredentials
    case authenticationFailed(String)
    case tokenExpired
    case tokenRefreshFailed
    case notAuthenticated

    // MARK: - Network Errors
    case networkError(String)
    case requestFailed(Int, String)
    case invalidResponse
    case noInternetConnection
    case timeoutError
    case invalidURL

    // MARK: - Device/Lock Errors
    case deviceNotFound
    case lockNotFound
    case lockOperationFailed(String)
    case invalidDeviceState

    // MARK: - Validation Errors
    case invalidInput(String)
    case missingParameter(String)
    case validationError(String)

    // MARK: - SDK Errors
    case notInitialized
    case initializationFailed(String)
    case sdkConfigurationError(String)

    // MARK: - Decoding Errors
    case decodingError(String)
    case encodingError(String)

    // MARK: - Unknown Error
    case unknown(String?)

    // MARK: - LocalizedError Conformance
    public var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Invalid credentials provided"
        case .authenticationFailed(let message):
            return "Authentication failed: \(message)"
        case .tokenExpired:
            return "Authentication token has expired"
        case .tokenRefreshFailed:
            return "Failed to refresh authentication token"
        case .notAuthenticated:
            return "User is not authenticated"

        case .networkError(let message):
            return "Network error: \(message)"
        case .requestFailed(let code, let message):
            return "Request failed with status code \(code): \(message)"
        case .invalidResponse:
            return "Invalid response received from server"
        case .noInternetConnection:
            return "No internet connection available"
        case .timeoutError:
            return "Request timed out"
        case .invalidURL:
            return "Invalid URL"

        case .deviceNotFound:
            return "Device not found"
        case .lockNotFound:
            return "Lock not found"
        case .lockOperationFailed(let message):
            return "Lock operation failed: \(message)"
        case .invalidDeviceState:
            return "Invalid device state"

        case .invalidInput(let message):
            return "Invalid input: \(message)"
        case .missingParameter(let name):
            return "Missing required parameter: \(name)"
        case .validationError(let message):
            return "Validation error: \(message)"

        case .notInitialized:
            return "SDK has not been initialized"
        case .initializationFailed(let message):
            return "SDK initialization failed: \(message)"
        case .sdkConfigurationError(let message):
            return "SDK configuration error: \(message)"

        case .decodingError(let message):
            return "Failed to decode response: \(message)"
        case .encodingError(let message):
            return "Failed to encode request: \(message)"

        case .unknown(let message):
            return "An unknown error occurred: \(message ?? "Unknown")"
        }
    }

    public var failureReason: String? {
        switch self {
        case .networkError(let message), .requestFailed(_, let message):
            return message
        case .authenticationFailed(let message), .lockOperationFailed(let message):
            return message
        default:
            return errorDescription
        }
    }
}

/// Response code from backend API
public enum ResponseCode: Int {
    case success = 200
    case created = 201
    case accepted = 202
    case noContent = 204
    case badRequest = 400
    case unauthorized = 401
    case forbidden = 403
    case notFound = 404
    case conflict = 409
    case serverError = 500
    case serviceUnavailable = 503

    public var description: String {
        switch self {
        case .success: return "Success"
        case .created: return "Created"
        case .accepted: return "Accepted"
        case .noContent: return "No Content"
        case .badRequest: return "Bad Request"
        case .unauthorized: return "Unauthorized"
        case .forbidden: return "Forbidden"
        case .notFound: return "Not Found"
        case .conflict: return "Conflict"
        case .serverError: return "Server Error"
        case .serviceUnavailable: return "Service Unavailable"
        }
    }

    public var isSuccess: Bool {
        return self == .success || self == .created || self == .accepted
    }
}
