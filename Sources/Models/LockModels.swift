import Foundation

// MARK: - Lock Operation Models

/// Request model for opening a lock
public struct OpenLockRequest: Codable {
    public let lockID: String
    public let userID: String

    /// TODO: Confirm if additional parameters are required (e.g., verification code, timestamp)
    public let reason: String?

    public init(lockID: String, userID: String, reason: String? = nil) {
        self.lockID = lockID
        self.userID = userID
        self.reason = reason
    }

    enum CodingKeys: String, CodingKey {
        case lockID = "lock_id"
        case userID = "user_id"
        case reason
    }
}

/// Request model for closing a lock
public struct CloseLockRequest: Codable {
    public let lockID: String
    public let userID: String

    /// TODO: Confirm if additional parameters are required
    public let reason: String?

    public init(lockID: String, userID: String, reason: String? = nil) {
        self.lockID = lockID
        self.userID = userID
        self.reason = reason
    }

    enum CodingKeys: String, CodingKey {
        case lockID = "lock_id"
        case userID = "user_id"
        case reason
    }
}

/// Response model for lock operations
public struct LockOperationResponse: Codable {
    public let success: Bool
    public let lockID: String
    public let status: LockStatus
    public let timestamp: String
    public let message: String?

    enum CodingKeys: String, CodingKey {
        case success
        case lockID = "lock_id"
        case status
        case timestamp
        case message
    }
}

/// Lock status enumeration
public enum LockStatus: String, Codable {
    case locked = "locked"
    case unlocked = "unlocked"
    case jammed = "jammed"
    case offline = "offline"
    case unknown = "unknown"
}

// MARK: - Lock Records Models

/// Request model for getting lock records
public struct GetLockRecordsRequest: Codable {
    public let deviceCode: String
    public let userID: String

    /// TODO: Confirm pagination fields from backend
    public let limit: Int?
    public let offset: Int?
    public let startDate: String?
    public let endDate: String?

    public init(
        deviceCode: String,
        userID: String,
        limit: Int? = 50,
        offset: Int? = 0,
        startDate: String? = nil,
        endDate: String? = nil
    ) {
        self.deviceCode = deviceCode
        self.userID = userID
        self.limit = limit
        self.offset = offset
        self.startDate = startDate
        self.endDate = endDate
    }

    enum CodingKeys: String, CodingKey {
        case deviceCode = "device_code"
        case userID = "user_id"
        case limit
        case offset
        case startDate = "start_date"
        case endDate = "end_date"
    }
}

/// Represents a single lock record/event
public struct LockRecord: Codable, Identifiable {
    public let id: String
    public let deviceCode: String
    public let action: LockAction
    public let status: LockStatus
    public let timestamp: String
    public let performedBy: String?

    /// TODO: Confirm additional fields from backend
    public let duration: Int?
    public let verificationMethod: String?

    public init(
        id: String,
        deviceCode: String,
        action: LockAction,
        status: LockStatus,
        timestamp: String,
        performedBy: String? = nil,
        duration: Int? = nil,
        verificationMethod: String? = nil
    ) {
        self.id = id
        self.deviceCode = deviceCode
        self.action = action
        self.status = status
        self.timestamp = timestamp
        self.performedBy = performedBy
        self.duration = duration
        self.verificationMethod = verificationMethod
    }

    enum CodingKeys: String, CodingKey {
        case id
        case deviceCode = "device_code"
        case action
        case status
        case timestamp
        case performedBy = "performed_by"
        case duration
        case verificationMethod = "verification_method"
    }
}

/// Lock action enumeration
public enum LockAction: String, Codable {
    case open = "open"
    case close = "close"
    case lock = "lock"
    case unlock = "unlock"
    case unknown = "unknown"
}

/// Response model for lock records
public struct LockRecordsResponse: Codable {
    public let records: [LockRecord]
    public let count: Int
    public let totalCount: Int?

    /// TODO: Confirm pagination fields from backend
    public let page: Int?
    public let pageSize: Int?

    enum CodingKeys: String, CodingKey {
        case records
        case count
        case totalCount = "total_count"
        case page
        case pageSize = "page_size"
    }
}
