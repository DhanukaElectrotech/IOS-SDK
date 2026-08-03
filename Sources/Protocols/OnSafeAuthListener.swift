import Foundation

/// Listener/Delegate protocol for SafeLock callbacks
/// Matches Android SDK: `OnSafeAuthListener` interface
/// Implement this protocol to receive callbacks from SafeLock operations
public protocol OnSafeAuthListener: AnyObject {
    /// Called when authentication completes
    /// Matches Android: `void onSafeAuth(String code, String message)`
    ///
    /// Response Codes:
    /// - 100/101: Server error
    /// - 102/103/105: Error message from API
    /// - 104: No role define or invalid login credentials
    /// - 106: Success
    ///
    /// - Parameters:
    ///   - code: Response code (String format as per Android SDK)
    ///   - message: Response message
    func onSafeAuth(_ code: String, _ message: String)

    /// Called when device list is retrieved
    /// Matches Android: `void onSafeDevices(String code, String message, ArrayList<AllLocksBean.InfoBean> mListLocks)`
    ///
    /// Response Codes:
    /// - 100: Server error or no records found
    /// - 106: Success
    ///
    /// TODO: AllLocksBean.InfoBean structure not documented
    /// The Android SDK uses ArrayList<AllLocksBean.InfoBean> but the structure is not provided.
    /// Using empty array structure for now - will need to be updated once backend API is documented.
    ///
    /// - Parameters:
    ///   - code: Response code (String format as per Android SDK)
    ///   - message: Response message
    ///   - locks: Array of lock information (structure to be defined once API is documented)
    func onSafeDevices(_ code: String, _ message: String, _ locks: [AllLocksBean.InfoBean])

    /// Called when lock records are retrieved
    /// Matches Android: `void onSafeRecords(String code, String message, ArrayList<GateRecordsBean.InfoBean> mListLocks)`
    ///
    /// Response Codes:
    /// - 100: Server error or no records found
    /// - 106: Success
    ///
    /// TODO: GateRecordsBean.InfoBean structure not documented
    /// The Android SDK uses ArrayList<GateRecordsBean.InfoBean> but the structure is not provided.
    /// Using empty array structure for now - will need to be updated once backend API is documented.
    ///
    /// - Parameters:
    ///   - code: Response code (String format as per Android SDK)
    ///   - message: Response message
    ///   - records: Array of lock record information (structure to be defined once API is documented)
    func onSafeRecords(_ code: String, _ message: String, _ records: [GateRecordsBean.InfoBean])

    /// Called when lock action completes
    /// Matches Android: `void onSafeLockAction(String code, String message, String type)`
    ///
    /// Response Codes for Lock Action:
    /// - 100: Failed to lock the device (for close) / server timeout (for open)
    /// - 101: Server error
    /// - 102: Failed to open the lock (for open action)
    /// - 106: Success
    ///
    /// - Parameters:
    ///   - code: Response code (String format as per Android SDK)
    ///   - message: Response message
    ///   - type: Action type ("open" or "close")
    func onSafeLockAction(_ code: String, _ message: String, _ type: String)
}

// MARK: - Data Models from Android SDK

/// AllLocksBean model - represents device/lock information
/// Matches Android SDK: `AllLocksBean`
///
/// TODO: Structure not documented in Android SDK documentation
/// The Android SDK reference shows ArrayList<AllLocksBean.InfoBean> but does not provide:
/// - Field names
/// - Field types
/// - Optional/required fields
/// - Complete structure
///
/// Currently using empty struct as placeholder.
/// Will need to be updated once backend API response format is documented.
public struct AllLocksBean {
    /// InfoBean - individual lock information
    /// TODO: Structure and fields not documented
    public struct InfoBean: Codable {
        // Placeholder - fields to be added once API is documented
        // Expected fields based on SDK usage:
        // - lockId or deviceId
        // - name
        // - status
        // - type
        // - other device properties
    }

    public let info: [InfoBean]?

    public init(info: [InfoBean]? = nil) {
        self.info = info
    }
}

/// GateRecordsBean model - represents lock records/activity history
/// Matches Android SDK: `GateRecordsBean`
///
/// TODO: Structure not documented in Android SDK documentation
/// The Android SDK reference shows ArrayList<GateRecordsBean.InfoBean> but does not provide:
/// - Field names
/// - Field types
/// - Optional/required fields
/// - Complete structure
/// - Date format (timestamp format)
/// - Action enum values
///
/// Currently using empty struct as placeholder.
/// Will need to be updated once backend API response format is documented.
public struct GateRecordsBean {
    /// InfoBean - individual lock record/event
    /// TODO: Structure and fields not documented
    public struct InfoBean: Codable {
        // Placeholder - fields to be added once API is documented
        // Expected fields based on SDK usage:
        // - recordId or eventId
        // - lockId or deviceId
        // - action (open/close)
        // - timestamp
        // - status
        // - performed_by
        // - other record properties
    }

    public let info: [InfoBean]?

    public init(info: [InfoBean]? = nil) {
        self.info = info
    }
}

// MARK: - Response Codes

/// SafeLock Response Code enumeration
/// Matches Android SDK response codes exactly
public enum SafeLockResponseCode: String {
    // Auth response codes
    case serverError = "100"      // Server error
    case serverError2 = "101"     // Server error (alternative)
    case apiError = "102"         // Error message from API
    case apiError2 = "103"        // Error message from API (alternative)
    case invalidCredentials = "104" // No role define or invalid login credentials
    case apiError3 = "105"        // Error message from API (alternative 2)
    case success = "106"          // Success

    /// Check if response code indicates success
    public var isSuccess: Bool {
        return self == .success
    }

    /// Human-readable description
    public var description: String {
        switch self {
        case .serverError, .serverError2:
            return "Server error"
        case .apiError, .apiError2, .apiError3:
            return "API error"
        case .invalidCredentials:
            return "Invalid credentials"
        case .success:
            return "Success"
        }
    }
}
