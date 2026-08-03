import Foundation

/// SDK Constants - Configuration and endpoints
/// Based on Android SDK documentation
public struct SDKConstants {
    // MARK: - API Configuration

    public struct API {
        /// Device list API endpoint - documented in Android SDK
        /// Format: https://vehicletrack.membocool.com/ConService.aspx?method=vehdatawithlock&uid="USERNAME"&pwd="PASSWORD"&vno=
        ///
        /// This is the ONLY endpoint explicitly documented in the Android SDK.
        /// All other endpoint details are not provided in the documentation.
        public static let deviceListEndpoint = "https://vehicletrack.membocool.com/ConService.aspx"
        public static let deviceListMethod = "vehdatawithlock"

        /// TODO: Authentication endpoint not documented
        /// Android SDK documentation does not specify:
        /// - Authentication API endpoint path
        /// - Request format
        /// - Response format
        /// - Token mechanism
        /// These must be provided by backend team
        public static let authEndpoint = "TODO: Not documented in Android SDK"

        /// TODO: Lock action endpoint not documented
        /// Android SDK documentation does not specify:
        /// - Lock action API endpoint path
        /// - Request format
        /// - Response format
        /// Whether this is REST API or direct BT communication is unknown
        public static let lockActionEndpoint = "TODO: Not documented in Android SDK"

        /// TODO: Lock records endpoint not documented
        /// Android SDK documentation does not specify:
        /// - Lock records API endpoint path
        /// - Request format
        /// - Response format
        public static let lockRecordsEndpoint = "TODO: Not documented in Android SDK"
    }

    // MARK: - HTTP Configuration

    public struct HTTP {
        public static let defaultTimeout: TimeInterval = 30.0
        public static let defaultHeaders = [
            "Content-Type": "application/json",
            "Accept": "application/json"
        ]
    }

    // MARK: - SDK Version

    /// SDK Version - matches Android version
    public static let sdkVersion = "1.0.13"
    public static let sdkName = "SafeOBuddySDK"

    // MARK: - Response Codes (from Android SDK)

    /// Android SDK Response Codes
    /// From Android SDK documentation section 7:
    public struct ResponseCodes {
        // Authentication response codes
        public static let authServerError = "100"  // or "101"
        public static let authServerError2 = "101"
        public static let authApiError = "102"     // or "103" or "105"
        public static let authApiError2 = "103"
        public static let authApiError3 = "105"
        public static let authInvalidCredentials = "104"
        public static let authSuccess = "106"

        // Device records response codes
        public static let recordsError = "100"     // Server error or no records found
        public static let recordsSuccess = "106"

        // Lock action response codes
        public static let lockActionError = "100"  // Failed to lock/close OR server timeout
        public static let lockActionServerError = "101"
        public static let lockActionOpenFailed = "102"
        public static let lockActionSuccess = "106"

        /// Lock action codes (method parameters)
        public static let lockActionClose = 70
        public static let lockActionOpen = 71
    }

    // MARK: - Storage Keys

    public struct Storage {
        public static let authTokenKey = "com.safebuddy.authToken"
        public static let userIDKey = "com.safebuddy.userID"
        public static let usernameKey = "com.safebuddy.username"
    }
}

// MARK: - Response Code Helpers

extension String {
    /// Check if this response code indicates success
    public var isSafeLockSuccess: Bool {
        return self == SDKConstants.ResponseCodes.authSuccess ||
               self == SDKConstants.ResponseCodes.recordsSuccess ||
               self == SDKConstants.ResponseCodes.lockActionSuccess
    }

    /// Get human-readable description for SafeLock response code
    public var safeLockDescription: String {
        switch self {
        case SDKConstants.ResponseCodes.authServerError,
             SDKConstants.ResponseCodes.authServerError2:
            return "Server error"
        case SDKConstants.ResponseCodes.authApiError,
             SDKConstants.ResponseCodes.authApiError2,
             SDKConstants.ResponseCodes.authApiError3:
            return "API error"
        case SDKConstants.ResponseCodes.authInvalidCredentials:
            return "Invalid credentials or no role defined"
        case SDKConstants.ResponseCodes.recordsError:
            return "Server error or no records found"
        case SDKConstants.ResponseCodes.lockActionError:
            return "Failed to perform lock action"
        case SDKConstants.ResponseCodes.lockActionServerError:
            return "Server error during lock action"
        case SDKConstants.ResponseCodes.lockActionOpenFailed:
            return "Failed to open lock"
        case SDKConstants.ResponseCodes.authSuccess,
             SDKConstants.ResponseCodes.recordsSuccess,
             SDKConstants.ResponseCodes.lockActionSuccess:
            return "Success"
        default:
            return "Unknown response code: \(self)"
        }
    }
}
