import Foundation

/// Network client for making HTTP requests
final class NetworkClient {
    private let urlSession: URLSession
    private let baseURL: String
    private let logger: SDKLogger

    init(urlSession: URLSession = .shared, baseURL: String = SDKConstants.API.baseURL, logger: SDKLogger = SDKLogger.shared) {
        self.urlSession = urlSession
        self.baseURL = baseURL
        self.logger = logger
    }

    // MARK: - Generic Request Method

    /// Performs a generic HTTP request and decodes response
    func request<T: Codable>(
        endpoint: String,
        method: HTTPMethod,
        body: Encodable? = nil,
        headers: [String: String]? = nil,
        authToken: String? = nil
    ) async throws -> T {
        let url = try buildURL(endpoint: endpoint)
        var request = URLRequest(url: url)

        request.httpMethod = method.rawValue
        request.timeoutInterval = SDKConstants.HTTP.defaultTimeout

        var allHeaders = SDKConstants.HTTP.defaultHeaders
        if let customHeaders = headers {
            allHeaders.merge(customHeaders) { _, new in new }
        }

        if let token = authToken {
            allHeaders["Authorization"] = "Bearer \(token)"
        }

        allHeaders["User-Agent"] = "\(SDKConstants.sdkName)/\(SDKConstants.sdkVersion)"

        for (key, value) in allHeaders {
            request.setValue(value, forHTTPHeaderField: key)
        }

        if let body = body {
            request.httpBody = try JSONEncoder().encode(body)
        }

        logger.debug("Making request to: \(url.absoluteString) with method: \(method.rawValue)")

        let (data, response) = try await urlSession.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            logger.error("Invalid response type received")
            throw SDKError.invalidResponse
        }

        logger.debug("Response status code: \(httpResponse.statusCode)")

        try validateResponse(statusCode: httpResponse.statusCode, data: data)

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        do {
            let decodedResponse = try decoder.decode(T.self, from: data)
            return decodedResponse
        } catch {
            logger.error("Decoding failed: \(error.localizedDescription)")
            throw SDKError.decodingError(error.localizedDescription)
        }
    }

    // MARK: - Convenience Methods

    /// GET request
    func get<T: Codable>(
        endpoint: String,
        headers: [String: String]? = nil,
        authToken: String? = nil
    ) async throws -> T {
        return try await request(
            endpoint: endpoint,
            method: .get,
            headers: headers,
            authToken: authToken
        )
    }

    /// POST request
    func post<T: Codable>(
        endpoint: String,
        body: Encodable? = nil,
        headers: [String: String]? = nil,
        authToken: String? = nil
    ) async throws -> T {
        return try await request(
            endpoint: endpoint,
            method: .post,
            body: body,
            headers: headers,
            authToken: authToken
        )
    }

    /// PUT request
    func put<T: Codable>(
        endpoint: String,
        body: Encodable? = nil,
        headers: [String: String]? = nil,
        authToken: String? = nil
    ) async throws -> T {
        return try await request(
            endpoint: endpoint,
            method: .put,
            body: body,
            headers: headers,
            authToken: authToken
        )
    }

    /// DELETE request
    func delete<T: Codable>(
        endpoint: String,
        headers: [String: String]? = nil,
        authToken: String? = nil
    ) async throws -> T {
        return try await request(
            endpoint: endpoint,
            method: .delete,
            headers: headers,
            authToken: authToken
        )
    }

    // MARK: - Private Methods

    private func buildURL(endpoint: String) throws -> URL {
        let urlString = baseURL + endpoint
        guard let url = URL(string: urlString) else {
            logger.error("Invalid URL: \(urlString)")
            throw SDKError.invalidURL
        }
        return url
    }

    private func validateResponse(statusCode: Int, data: Data) throws {
        guard (200..<300).contains(statusCode) else {
            logger.error("Response validation failed with status: \(statusCode)")

            if let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
                throw SDKError.requestFailed(statusCode, errorResponse.message)
            }

            if let errorMessage = String(data: data, encoding: .utf8) {
                throw SDKError.requestFailed(statusCode, errorMessage)
            }

            throw SDKError.requestFailed(statusCode, "Unknown error")
        }
    }
}

// MARK: - HTTP Method Enum

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
    case patch = "PATCH"
}
