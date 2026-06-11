import XCTest
@testable import Workspace

final class AIServiceTests: XCTestCase {
    func testAIServiceInitialization() {
        let service = AIService.shared
        XCTAssertNotNil(service)
    }
}

final class MarkdownEngineTests: XCTestCase {
    func testMarkdownParsing() {
        let engine = MarkdownEngine()
        let result = engine.parse(markdown: "**Bold**")
        XCTAssertFalse(result.characters.isEmpty)
    }
}
