import Foundation

// MARK: - Device Models

/// Represents a lock device
public struct Device: Codable, Identifiable {
    public let id: String
    public let deviceCode: String
    public let name: String
    public let status: DeviceStatus
    public let type: String?
    public let location: String?
    public let isActive: Bool

    /// TODO: Confirm additional device fields from backend
    public let firmwareVersion: String?
    public let batteryLevel: Int?
    public let lastSyncTime: String?

    public init(
        id: String,
        deviceCode: String,
        name: String,
        status: DeviceStatus,
        type: String? = nil,
        location: String? = nil,
        isActive: Bool = true,
        firmwareVersion: String? = nil,
        batteryLevel: Int? = nil,
        lastSyncTime: String? = nil
    ) {
        self.id = id
        self.deviceCode = deviceCode
        self.name = name
        self.status = status
        self.type = type
        self.location = location
        self.isActive = isActive
        self.firmwareVersion = firmwareVersion
        self.batteryLevel = batteryLevel
        self.lastSyncTime = lastSyncTime
    }

    enum CodingKeys: String, CodingKey {
        case id
        case deviceCode = "device_code"
        case name
        case status
        case type
        case location
        case isActive = "is_active"
        case firmwareVersion = "firmware_version"
        case batteryLevel = "battery_level"
        case lastSyncTime = "last_sync_time"
    }
}

/// Device status enumeration
public enum DeviceStatus: String, Codable {
    case online = "online"
    case offline = "offline"
    case error = "error"
    case unknown = "unknown"
}

// MARK: - Device List Models

/// Request model for getting device list
public struct GetDeviceListRequest: Codable {
    public let userID: String

    /// TODO: Add filter options if supported by backend
    public let filter: String?

    public init(userID: String, filter: String? = nil) {
        self.userID = userID
        self.filter = filter
    }

    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case filter
    }
}

/// Response model for device list
public struct DeviceListResponse: Codable {
    public let devices: [Device]
    public let count: Int
    public let totalCount: Int?

    /// TODO: Confirm pagination fields from backend
    public let page: Int?
    public let pageSize: Int?

    enum CodingKeys: String, CodingKey {
        case devices
        case count
        case totalCount = "total_count"
        case page
        case pageSize = "page_size"
    }
}
