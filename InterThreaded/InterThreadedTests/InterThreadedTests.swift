import XCTest
@testable import InterThreaded

final class InterThreadedTests: XCTestCase {
    var viewModel: InterThreadedViewModel!
    
    override func setUp() {
        viewModel = InterThreadedViewModel()
    }
    
    func testStoryEntryCreation() {
        let prompt = StoryPrompt.allPrompts.first!
        viewModel.createStoryEntry(title: "Test", content: "Test content", from: prompt)
        XCTAssertEqual(viewModel.storyEntries.count, 1)
    }
    
    func testThreadingConnection() {
        // Test that entries with same category connect
        let prompt = StoryPrompt.allPrompts.first!
        viewModel.createStoryEntry(title: "Test1", content: "Test content", from: prompt)
        viewModel.createStoryEntry(title: "Test2", content: "Test content", from: prompt)
        XCTAssertEqual(viewModel.storyThreads.count, 1)
    }
}
