import Foundation

enum AIRole: String, Codable {
    case system
    case user
    case assistant
}

struct AIMessage: Codable {
    let role: AIRole
    let content: String
}

struct AIRequest: Codable {
    let model: String
    let messages: [AIMessage]
    let stream: Bool
}

struct AIResponseChoice: Codable {
    let message: AIMessage?
    let delta: AIMessage?
    let finish_reason: String?
}

struct AIResponse: Codable {
    let choices: [AIResponseChoice]
}

struct AIModelConfig: Identifiable {
    let id: String
    let name: String
}

extension AIModelConfig {
    static let gpt4o = AIModelConfig(id: "openai/gpt-4o", name: "GPT-4o")
    static let claude35Sonnet = AIModelConfig(id: "anthropic/claude-3.5-sonnet", name: "Claude 3.5 Sonnet")
    static let defaultModels = [gpt4o, claude35Sonnet]
}
