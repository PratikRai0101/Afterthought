import Foundation

public struct SearchResultChunk: Codable, Sendable {
    public let content: String
    public let position: Int?
    public let isRelevant: Bool?
    public let score: Double?

    public init(content: String, position: Int? = nil, isRelevant: Bool? = nil, score: Double? = nil) {
        self.content = content
        self.position = position
        self.isRelevant = isRelevant
        self.score = score
    }
}

public struct SearchResult: Codable, Sendable {
    public let id: String?
    public let documentId: String?
    public let content: String?
    public let memory: String?
    public let chunks: [SearchResultChunk]?
    public let score: Double?
    public let metadata: [String: String]?

    public var effectiveId: String {
        id ?? documentId ?? ""
    }

    public var effectiveContent: String {
        content ?? memory ?? chunks?.first?.content ?? ""
    }

    public init(id: String, content: String?, memory: String?, score: Double?, metadata: [String: String]?) {
        self.id = id
        self.documentId = nil
        self.content = content
        self.memory = memory
        self.chunks = nil
        self.score = score
        self.metadata = metadata
    }
}

public struct AddDocumentResponse: Codable, Sendable {
    public let id: String
    public let status: String

    public init(id: String, status: String) {
        self.id = id
        self.status = status
    }
}

public struct SearchResponse: Codable, Sendable {
    public let results: [SearchResult]

    public init(results: [SearchResult]) {
        self.results = results
    }
}

public typealias HTTPHandler = @Sendable (URLRequest) async throws -> (Data, HTTPURLResponse)

public final class SupermemoryClient: @unchecked Sendable {
    public var baseURL: String
    public let apiKey: String
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder
    public var httpHandler: HTTPHandler?

    public init(
        baseURL: String = "http://localhost:6767",
        apiKey: String = "",
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.apiKey = apiKey
        self.session = session
        self.decoder = JSONDecoder()
        self.encoder = JSONEncoder()
        self.httpHandler = nil
    }

    private func perform(request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        if let handler = httpHandler {
            return try await handler(request)
        }
        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw SupermemoryError.requestFailed
        }
        return (data, httpResponse)
    }

    private func makeRequest(path: String, method: String = "GET", body: Data? = nil) -> URLRequest {
        let url = URL(string: "\(baseURL)\(path)")!
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if !apiKey.isEmpty {
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        }
        request.httpBody = body
        request.timeoutInterval = 10
        return request
    }

    public func checkHealth() async throws -> Bool {
        let request = makeRequest(path: "/v3/health")
        let (_, response) = try await perform(request: request)
        return response.statusCode == 200
    }

    public func addDocument(
        content: String,
        containerTag: String? = nil,
        customId: String? = nil,
        metadata: [String: String]? = nil
    ) async throws -> AddDocumentResponse {
        var body: [String: Any] = ["content": content]
        if let containerTag { body["containerTag"] = containerTag }
        if let customId { body["customId"] = customId }
        if let metadata { body["metadata"] = metadata }

        let data = try JSONSerialization.data(withJSONObject: body)
        let request = makeRequest(path: "/v3/documents", method: "POST", body: data)
        let (responseData, httpResponse) = try await perform(request: request)

        guard httpResponse.statusCode == 200 else {
            throw SupermemoryError.requestFailed
        }

        return try decoder.decode(AddDocumentResponse.self, from: responseData)
    }

    public func search(
        query: String,
        containerTag: String? = nil,
        limit: Int = 20
    ) async throws -> SearchResponse {
        var body: [String: Any] = ["q": query, "limit": limit]
        if let containerTag { body["containerTags"] = [containerTag] }

        let data = try JSONSerialization.data(withJSONObject: body)
        let request = makeRequest(path: "/v3/search", method: "POST", body: data)
        let (responseData, httpResponse) = try await perform(request: request)

        guard httpResponse.statusCode == 200 else {
            throw SupermemoryError.requestFailed
        }

        return try decoder.decode(SearchResponse.self, from: responseData)
    }

    public func deleteDocument(id: String) async throws -> Bool {
        let request = makeRequest(path: "/v3/documents/\(id)", method: "DELETE")
        let (_, response) = try await perform(request: request)
        return response.statusCode == 200
    }
}

public enum SupermemoryError: Error, Sendable {
    case requestFailed
    case notConnected
    case invalidURL
}
