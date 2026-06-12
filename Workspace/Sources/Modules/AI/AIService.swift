import Foundation

final class AIService: NSObject, ObservableObject {
    static let shared = AIService()

    private let session = URLSession.shared
    private let openRouterURL = URL(string: "https://openrouter.ai/api/v1/chat/completions")!

    // Simple concurrency tracking
    @MainActor private var activeRequests = 0
    private let maxConcurrentRequests = 3

    private override init() {
        super.init()
    }

    private var apiKey: String {
        KeychainService.shared.get(for: "OpenRouterAPIKey") ?? ""
    }

    func generateResponse(messages: [AIMessage], model: String = AIModelConfig.gpt4o.id, retryCount: Int = 3) async throws -> String {
        // Simple non-blocking wait
        while await getActiveRequests() >= maxConcurrentRequests {
            try? await Task.sleep(nanoseconds: 100_000_000) // 0.1s
        }

        await incrementActiveRequests()
        defer { Task { await decrementActiveRequests() } }

        var lastError: Error?

        for attempt in 0..<retryCount {
            do {
                let requestBody = AIRequest(model: model, messages: messages, stream: false)
                let jsonData = try JSONEncoder().encode(requestBody)

                var request = URLRequest(url: openRouterURL)
                request.httpMethod = "POST"
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
                request.setValue("WorkspaceApp/1.0", forHTTPHeaderField: "HTTP-Referer")
                request.httpBody = jsonData

                let (data, response) = try await session.data(for: request)

                guard let httpResponse = response as? HTTPURLResponse else {
                    throw NSError(domain: "AIService", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid response"])
                }

                if httpResponse.statusCode == 429 {
                    let waitTime = pow(2.0, Double(attempt))
                    try await Task.sleep(nanoseconds: UInt64(waitTime * 1_000_000_000))
                    continue
                }

                guard (200...299).contains(httpResponse.statusCode) else {
                    throw NSError(domain: "AIService", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: "OpenRouter API Error: \(httpResponse.statusCode)"])
                }

                let decodedResponse = try JSONDecoder().decode(AIResponse.self, from: data)
                return decodedResponse.choices.first?.message?.content ?? ""
            } catch {
                lastError = error
                let waitTime = pow(2.0, Double(attempt))
                try? await Task.sleep(nanoseconds: UInt64(waitTime * 1_000_000_000))
            }
        }

        throw lastError ?? NSError(domain: "AIService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Unknown error after retries"])
    }

    func streamResponse(messages: [AIMessage], model: String = AIModelConfig.gpt4o.id) -> AsyncThrowingStream<String, Error> {
        return AsyncThrowingStream { continuation in
            Task {
                while await getActiveRequests() >= maxConcurrentRequests {
                    try? await Task.sleep(nanoseconds: 100_000_000)
                }

                await incrementActiveRequests()
                defer { Task { await decrementActiveRequests() } }

                let requestBody = AIRequest(model: model, messages: messages, stream: true)
                let jsonData = try JSONEncoder().encode(requestBody)

                var request = URLRequest(url: openRouterURL)
                request.httpMethod = "POST"
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
                request.setValue("WorkspaceApp/1.0", forHTTPHeaderField: "HTTP-Referer")
                request.httpBody = jsonData

                do {
                    let (bytes, response) = try await session.bytes(for: request)

                    guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                        continuation.finish(throwing: NSError(domain: "AIService", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid response from OpenRouter"]))
                        return
                    }

                    for try await line in bytes.lines {
                        if line.hasPrefix("data: ") {
                            let jsonString = String(line.dropFirst(6))
                            if jsonString == "[DONE]" {
                                continuation.finish()
                                return
                            }

                            if let data = jsonString.data(using: .utf8),
                               let decoded = try? JSONDecoder().decode(AIResponse.self, from: data),
                               let content = decoded.choices.first?.delta?.content {
                                continuation.yield(content)
                            }
                        }
                    }
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }

    @MainActor private func getActiveRequests() -> Int { activeRequests }
    @MainActor private func incrementActiveRequests() { activeRequests += 1 }
    @MainActor private func decrementActiveRequests() { activeRequests -= 1 }
}
