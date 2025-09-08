import Foundation
import SwiftUI

// MARK: - Protocol-Oriented Design
// This protocol ensures consistent behavior across different content types
protocol StoryContent: ObservableObject, Identifiable, Codable {
    var id: UUID { get }
    var title: String { get set }
    var content: String { get set }
    var storyPrompt: StoryPrompt { get }
    var createdDate: Date { get }
    var isCompleted: Bool { get set }
    var connections: [UUID] { get set }
}

// MARK: - Story Prompts System

struct StoryPrompt: Codable, Identifiable, Hashable {
    let id = UUID()
    let category: StoryCategory
    let prompt: String
    let followUps: [String]
    let connectsTo: [StoryCategory]
    
    static let allPrompts: [StoryPrompt] = [
        // Career/Growth Story
        StoryPrompt(
            category: .career,
            prompt: "You're working towards a professional goal that matters to you...",
            followUps: ["What skill are you developing?", "Who is mentoring you?", "What obstacle did you overcome today?"],
            connectsTo: [.relationships, .personal]
        ),
        
        // Relationship Story
        StoryPrompt(
            category: .relationships,
            prompt: "Someone important in your life needs your attention...",
            followUps: ["How did you show you care?", "What did you learn about them?", "How did this change your relationship?"],
            connectsTo: [.personal, .adventure]
        ),
        
        // Personal Growth Story
        StoryPrompt(
            category: .personal,
            prompt: "You're becoming the person you want to be...",
            followUps: ["What habit are you building?", "What fear are you facing?", "How did you surprise yourself?"],
            connectsTo: [.career, .adventure]
        ),
        
        // Adventure/Experience Story
        StoryPrompt(
            category: .adventure,
            prompt: "You're stepping outside your comfort zone...",
            followUps: ["What new place did you explore?", "What unexpected thing happened?", "Who did you meet?"],
            connectsTo: [.relationships, .personal]
        ),
        
        // Daily Magic Story
        StoryPrompt(
            category: .dailyMagic,
            prompt: "You found something beautiful in an ordinary moment...",
            followUps: ["What small thing brought you joy?", "How did you make someone smile?", "What are you grateful for?"],
            connectsTo: [.relationships, .personal]
        )
    ]
}

enum StoryCategory: String, CaseIterable, Codable {
    case career = "Career Chapter"
    case relationships = "Heart Connections"
    case personal = "Inner Journey"
    case adventure = "New Horizons"
    case dailyMagic = "Everyday Magic"
    
    var color: Color {
        switch self {
        case .career: return .blue
        case .relationships: return .pink
        case .personal: return .purple
        case .adventure: return .orange
        case .dailyMagic: return .green
        }
    }
    
    var icon: String {
        switch self {
        case .career: return "briefcase.fill"
        case .relationships: return "heart.fill"
        case .personal: return "person.fill"
        case .adventure: return "location.fill"
        case .dailyMagic: return "sparkles"
        }
    }
}

// MARK: - Story Entry Model

class StoryEntry: StoryContent {
    let id = UUID()
    @Published var title: String
    @Published var content: String
    @Published var isCompleted: Bool = false
    @Published var connections: [UUID] = []
    let storyPrompt: StoryPrompt
    let createdDate = Date()
    
    init(title: String, content: String, storyPrompt: StoryPrompt) {
        self.title = title
        self.content = content
        self.storyPrompt = storyPrompt
    }
    
    // MARK: - Codable Implementation
    enum CodingKeys: String, CodingKey {
        case id, title, content, isCompleted, connections, storyPrompt, createdDate
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        title = try container.decode(String.self, forKey: .title)
        content = try container.decode(String.self, forKey: .content)
        isCompleted = try container.decode(Bool.self, forKey: .isCompleted)
        connections = try container.decode([UUID].self, forKey: .connections)
        storyPrompt = try container.decode(StoryPrompt.self, forKey: .storyPrompt)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(content, forKey: .content)
        try container.encode(isCompleted, forKey: .isCompleted)
        try container.encode(connections, forKey: .connections)
        try container.encode(storyPrompt, forKey: .storyPrompt)
        try container.encode(createdDate, forKey: .createdDate)
    }
}

// MARK: - Story Thread Model

struct StoryThread: Identifiable, Codable {
    let id = UUID()
    var title: String
    var category: StoryCategory
    var entryIds: [UUID]
    var strength: Double
    let createdDate = Date()
    
    init(category: StoryCategory, entryIds: [UUID]) {
        self.category = category
        self.title = "\(category.rawValue) Thread"
        self.entryIds = entryIds
        self.strength = Double(entryIds.count) / 10.0 // Simple strength calculation
    }
}
