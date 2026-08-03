import Foundation

/// Manager for persisting and retrieving SDK data
final class StorageManager {
    static let shared = StorageManager()

    private let userDefaults: UserDefaults
    private let logger = SDKLogger.shared

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    // MARK: - Authentication Storage

    func saveAuthToken(_ token: String) {
        logger.debug("Saving authentication token")
        userDefaults.set(token, forKey: SDKConstants.Storage.authTokenKey)
    }

    func getAuthToken() -> String? {
        return userDefaults.string(forKey: SDKConstants.Storage.authTokenKey)
    }

    func removeAuthToken() {
        logger.debug("Removing authentication token")
        userDefaults.removeObject(forKey: SDKConstants.Storage.authTokenKey)
    }

    // MARK: - User ID Storage

    func saveUserID(_ userID: String) {
        logger.debug("Saving user ID")
        userDefaults.set(userID, forKey: SDKConstants.Storage.userIDKey)
    }

    func getUserID() -> String? {
        return userDefaults.string(forKey: SDKConstants.Storage.userIDKey)
    }

    func removeUserID() {
        logger.debug("Removing user ID")
        userDefaults.removeObject(forKey: SDKConstants.Storage.userIDKey)
    }

    // MARK: - Device List Storage

    func saveDeviceList(_ devices: [Device]) {
        logger.debug("Saving device list with \(devices.count) devices")
        let encoder = JSONEncoder()
        do {
            let data = try encoder.encode(devices)
            userDefaults.set(data, forKey: SDKConstants.Storage.deviceListKey)
        } catch {
            logger.error("Failed to encode device list", error: error)
        }
    }

    func getDeviceList() -> [Device]? {
        guard let data = userDefaults.data(forKey: SDKConstants.Storage.deviceListKey) else {
            return nil
        }

        let decoder = JSONDecoder()
        do {
            return try decoder.decode([Device].self, from: data)
        } catch {
            logger.error("Failed to decode device list", error: error)
            return nil
        }
    }

    func removeDeviceList() {
        logger.debug("Removing device list")
        userDefaults.removeObject(forKey: SDKConstants.Storage.deviceListKey)
    }

    // MARK: - Generic Storage

    func setValue<T: Codable>(_ value: T, forKey key: String) {
        let encoder = JSONEncoder()
        do {
            let data = try encoder.encode(value)
            userDefaults.set(data, forKey: key)
        } catch {
            logger.error("Failed to encode value for key: \(key)", error: error)
        }
    }

    func getValue<T: Codable>(forKey key: String) -> T? {
        guard let data = userDefaults.data(forKey: key) else {
            return nil
        }

        let decoder = JSONDecoder()
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            logger.error("Failed to decode value for key: \(key)", error: error)
            return nil
        }
    }

    func removeValue(forKey key: String) {
        userDefaults.removeObject(forKey: key)
    }

    // MARK: - Clear All

    func clearAll() {
        logger.warning("Clearing all stored data")
        removeAuthToken()
        removeUserID()
        removeDeviceList()
    }
}
