import Testing
import Foundation
@testable import AfterthoughtCore

struct SupermemoryClientTests {
    let apiKey = "sm_test_key"

    func makeClient(handler: @escaping HTTPHandler) -> SupermemoryClient {
        let client = SupermemoryClient(baseURL: "http://localhost:6767", apiKey: apiKey)
        client.httpHandler = handler
        return client
    }

    @Test func checkHealthReturnsTrueOn200() async throws {
        let client = makeClient { request in
            let url = request.url ?? URL(string: "http://localhost")!
            let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (Data(), response)
        }
        let result = try await client.checkHealth()
        #expect(result == true)
    }

    @Test func checkHealthReturnsFalseOnNon200() async throws {
        let client = makeClient { request in
            let url = request.url ?? URL(string: "http://localhost")!
            let response = HTTPURLResponse(url: url, statusCode: 500, httpVersion: nil, headerFields: nil)!
            return (Data(), response)
        }
        let result = try await client.checkHealth()
        #expect(result == false)
    }

    @Test func addDocumentSendsCorrectRequest() async throws {
        let client = makeClient { request in
            #expect(request.httpMethod == "POST")
            #expect(request.url?.path == "/v3/documents")
            #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer sm_test_key")

            let bodyData = request.httpBody ?? Data()
            let body = try JSONSerialization.jsonObject(with: bodyData) as? [String: Any]
            #expect(body?["content"] as? String == "test content")
            #expect(body?["containerTag"] as? String == "test:tag")

            let data = try JSONSerialization.data(withJSONObject: ["id": "doc_123", "status": "queued"])
            let url = request.url ?? URL(string: "http://localhost")!
            let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (data, response)
        }

        let result = try await client.addDocument(content: "test content", containerTag: "test:tag")
        #expect(result.id == "doc_123")
        #expect(result.status == "queued")
    }

    @Test func searchSendsCorrectRequest() async throws {
        let client = makeClient { request in
            #expect(request.httpMethod == "POST")
            #expect(request.url?.path == "/v3/search")

            let bodyData = request.httpBody ?? Data()
            let body = try JSONSerialization.jsonObject(with: bodyData) as? [String: Any]
            #expect(body?["q"] as? String == "search query")
            #expect(body?["containerTags"] as? [String] == ["user:local"])

            let responsePayload: [String: Any] = [
                "results": [
                    [
                        "documentId": "mem_1",
                        "chunks": [["content": "result 1", "position": 0, "isRelevant": true, "score": 0.85]],
                        "score": 0.85,
                        "metadata": ["kind": "idea_fragment"],
                    ],
                    [
                        "documentId": "mem_2",
                        "chunks": [["content": "result 2", "position": 0, "isRelevant": true, "score": 0.45]],
                        "score": 0.45,
                        "metadata": ["kind": "session_memory"],
                    ],
                ]
            ]
            let data = try JSONSerialization.data(withJSONObject: responsePayload)
            let url = request.url ?? URL(string: "http://localhost")!
            let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (data, response)
        }

        let result = try await client.search(query: "search query", containerTag: "user:local")
        #expect(result.results.count == 2)
        #expect(result.results[0].effectiveId == "mem_1")
        #expect(result.results[0].score == 0.85)
        #expect(result.results[1].effectiveId == "mem_2")
        #expect(result.results[1].score == 0.45)
    }

    @Test func deleteDocumentSendsCorrectRequest() async throws {
        let client = makeClient { request in
            #expect(request.httpMethod == "DELETE")
            #expect(request.url?.path == "/v3/documents/doc_123")

            let url = request.url ?? URL(string: "http://localhost")!
            let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (Data(), response)
        }

        let result = try await client.deleteDocument(id: "doc_123")
        #expect(result == true)
    }

    @Test func searchThrowsOnNon200() async {
        let client = makeClient { request in
            let url = request.url ?? URL(string: "http://localhost")!
            let response = HTTPURLResponse(url: url, statusCode: 401, httpVersion: nil, headerFields: nil)!
            return (Data(), response)
        }

        do {
            _ = try await client.search(query: "test")
            Issue.record("Expected error")
        } catch SupermemoryError.requestFailed {
            // Expected
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test func addDocumentSendsCustomIdAndMetadata() async throws {
        let client = makeClient { request in
            let bodyData = request.httpBody ?? Data()
            let body = try JSONSerialization.jsonObject(with: bodyData) as? [String: Any]
            #expect(body?["customId"] as? String == "custom_123")
            if let metadata = body?["metadata"] as? [String: String] {
                #expect(metadata["key1"] == "value1")
            }

            let data = try JSONSerialization.data(withJSONObject: ["id": "doc_456", "status": "queued"])
            let url = request.url ?? URL(string: "http://localhost")!
            let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (data, response)
        }

        let result = try await client.addDocument(
            content: "test",
            customId: "custom_123",
            metadata: ["key1": "value1"]
        )
        #expect(result.id == "doc_456")
    }
}
