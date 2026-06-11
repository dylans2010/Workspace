import Foundation
import SwiftUI

@Observable
final class AIWritingViewModel {
    var isLoading = false
    var lastError: String?

    func generateEssay(topic: String, model: String) -> AsyncThrowingStream<String, Error> {
        let prompt = "Generate a structured essay about: \(topic). Include an introduction, body sections, and a conclusion. Use Markdown formatting."
        let messages = [
            AIMessage(role: .system, content: "You are a professional essay writer."),
            AIMessage(role: .user, content: prompt)
        ]
        return AIService.shared.streamResponse(messages: messages, model: model)
    }

    func generateEmail(recipient: String, context: String, tone: String, model: String) -> AsyncThrowingStream<String, Error> {
        let prompt = "Write an email to \(recipient) about \(context) with a \(tone) tone."
        let messages = [
            AIMessage(role: .system, content: "You are a professional email assistant."),
            AIMessage(role: .user, content: prompt)
        ]
        return AIService.shared.streamResponse(messages: messages, model: model)
    }

    func rewrite(text: String, goal: String, model: String) -> AsyncThrowingStream<String, Error> {
        let prompt = "Rewrite the following text to achieve this goal: \(goal)\n\nText:\n\(text)"
        let messages = [
            AIMessage(role: .system, content: "You are a writing expert."),
            AIMessage(role: .user, content: prompt)
        ]
        return AIService.shared.streamResponse(messages: messages, model: model)
    }

    func summarize(text: String, model: String) -> AsyncThrowingStream<String, Error> {
        let prompt = "Summarize the following text concisely:\n\n\(text)"
        let messages = [
            AIMessage(role: .system, content: "You are a summarization expert."),
            AIMessage(role: .user, content: prompt)
        ]
        return AIService.shared.streamResponse(messages: messages, model: model)
    }

    func checkGrammar(text: String, model: String) -> AsyncThrowingStream<String, Error> {
        let prompt = "Correct any grammar and spelling errors in the following text. Provide the corrected version and a brief explanation of changes if significant:\n\n\(text)"
        let messages = [
            AIMessage(role: .system, content: "You are an expert editor."),
            AIMessage(role: .user, content: prompt)
        ]
        return AIService.shared.streamResponse(messages: messages, model: model)
    }
}
