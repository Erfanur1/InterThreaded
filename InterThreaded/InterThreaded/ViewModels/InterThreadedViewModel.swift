import Foundation
import SwiftUI

class InterThreadedViewModel: ObservableObject {
    @Published var storyEntries: [StoryEntry] = []
    @Published var storyThreads: [StoryThread] = []
    @Published var searchText: String = ""
    @Published var selectedCategory: StoryCategory? = nil
    
    // Daily prompt system
    @Published var todaysPrompts: [StoryPrompt] = []
    @Published var availablePrompts: [StoryPrompt] = StoryPrompt.allPrompts
    
    init() {
        loadData()
        generateDailyPrompts()
    }
    
    // MARK: - Daily Prompt System
    
    func generateDailyPrompts() {
        // Get 2-3 prompts based on user's current story threads
        let activeCategories = getActiveStoryCategories()
        
        if activeCategories.isEmpty {
            // New user - give diverse starter prompts
            todaysPrompts = Array(StoryPrompt.allPrompts.shuffled().prefix(3))
        } else {
            // Existing user - prompt for connected categories and new exploration
            var prompts: [StoryPrompt] = []
            
            // Add one prompt from active categories
            if let activePrompt = StoryPrompt.allPrompts.filter({ activeCategories.contains($0.category) }).randomElement() {
                prompts.append(activePrompt)
            }
            
            // Add one prompt that connects to existing stories
            let connectablePrompts = StoryPrompt.allPrompts.filter { prompt in
                prompt.connectsTo.contains { activeCategories.contains($0) }
            }
            if let connectablePrompt = connectablePrompts.randomElement() {
                prompts.append(connectablePrompt)
            }
            
            // Add one completely new category for exploration
            let unexploredCategories = StoryCategory.allCases.filter { !activeCategories.contains($0) }
            if let newCategory = unexploredCategories.randomElement(),
               let newPrompt = StoryPrompt.allPrompts.first(where: { $0.category == newCategory }) {
                prompts.append(newPrompt)
            }
            
            todaysPrompts = Array(Set(prompts)) // Remove duplicates
        }
    }
    
    private func getActiveStoryCategories() -> [StoryCategory] {
        let recentEntries = storyEntries.filter {
            Calendar.current.isDate($0.createdDate, equalTo: Date(), toGranularity: .weekOfYear)
        }
        return Array(Set(recentEntries.map { $0.storyPrompt.category }))
    }
    
    // MARK: - Story Entry Management
    
    @Published var newConnectionMessage: String? = nil
    @Published var showingConnectionAlert = false
    
    func createStoryEntry(title: String, content: String, from prompt: StoryPrompt) {
        let entry = StoryEntry(title: title, content: content, storyPrompt: prompt)
        let oldThreadCount = storyThreads.count
        let oldConnections = getAllConnections()
        
        storyEntries.append(entry)
        
        // Automatically find connections
        findStoryConnections()
        
        // Check for new connections
        checkForNewConnections(oldThreadCount: oldThreadCount, oldConnections: oldConnections, newEntry: entry)
        
        saveData()
        generateDailyPrompts()
    }
    
    private func getAllConnections() -> Set<String> {
        var connections = Set<String>()
        for entry in storyEntries {
            for connectionId in entry.connections {
                if let connectedEntry = storyEntries.first(where: { $0.id == connectionId }) {
                    connections.insert("\(entry.storyPrompt.category.rawValue)-\(connectedEntry.storyPrompt.category.rawValue)")
                }
            }
        }
        return connections
    }
    
    private func checkForNewConnections(oldThreadCount: Int, oldConnections: Set<String>, newEntry: StoryEntry) {
        let newConnections = getAllConnections()
        let addedConnections = newConnections.subtracting(oldConnections)
        
        if !addedConnections.isEmpty {
            // Find specific thread connections
            var connectionMessages: [String] = []
            
            for entry in storyEntries {
                if entry.id == newEntry.id { continue }
                if newEntry.connections.contains(entry.id) {
                    let connection = "\(newEntry.storyPrompt.category.rawValue) ↔ \(entry.storyPrompt.category.rawValue)"
                    if !connectionMessages.contains(connection) {
                        connectionMessages.append(connection)
                    }
                }
            }
            
            if !connectionMessages.isEmpty {
                newConnectionMessage = "🧵 New Story Threads Connected:\n" + connectionMessages.joined(separator: "\n")
                showingConnectionAlert = true
            }
        } else if storyThreads.count > oldThreadCount {
            newConnectionMessage = "🌟 New Story Thread Created: \(newEntry.storyPrompt.category.rawValue)!"
            showingConnectionAlert = true
        }
    }
    
    func completeStoryEntry(_ entry: StoryEntry) {
        entry.isCompleted.toggle()
        saveData()
    }
    
    func deleteStoryEntry(_ entry: StoryEntry) {
        storyEntries.removeAll { $0.id == entry.id }
        findStoryConnections()
        saveData()
    }
    
    // MARK: - Smart Story Threading
    
    private func findStoryConnections() {
        var threads: [StoryThread] = []
        
        // Group entries by category
        let categorizedEntries = Dictionary(grouping: storyEntries) { $0.storyPrompt.category }
        
        for (category, entries) in categorizedEntries {
            if entries.count >= 2 {
                let thread = StoryThread(category: category, entryIds: entries.map { $0.id })
                threads.append(thread)
                
                // Update connections within this thread
                let entryIds = entries.map { $0.id }
                for entry in entries {
                    entry.connections = entryIds.filter { $0 != entry.id }
                }
            }
        }
        
        // Find cross-category connections based on prompt relationships
        for thread in threads {
            let category = thread.category
            let connectableCategories = StoryPrompt.allPrompts
                .first { $0.category == category }?.connectsTo ?? []
            
            for connectableCategory in connectableCategories {
                if let connectableThread = threads.first(where: { $0.category == connectableCategory }) {
                    // Create cross-connections
                    let categoryEntries = storyEntries.filter { thread.entryIds.contains($0.id) }
                    let connectableEntries = storyEntries.filter { connectableThread.entryIds.contains($0.id) }
                    
                    for entry in categoryEntries {
                        let crossConnections = connectableEntries.map { $0.id }
                        entry.connections.append(contentsOf: crossConnections)
                        entry.connections = Array(Set(entry.connections)) // Remove duplicates
                    }
                }
            }
        }
        
        storyThreads = threads
    }
    
    // MARK: - Data Access
    
    var filteredEntries: [StoryEntry] {
        var entries = storyEntries
        
        if let category = selectedCategory {
            entries = entries.filter { $0.storyPrompt.category == category }
        }
        
        if !searchText.isEmpty {
            entries = entries.filter { entry in
                entry.title.localizedCaseInsensitiveContains(searchText) ||
                entry.content.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return entries.sorted { $0.createdDate > $1.createdDate }
    }
    
    func getConnectedEntries(for entryId: UUID) -> [StoryEntry] {
        guard let entry = storyEntries.first(where: { $0.id == entryId }) else { return [] }
        return storyEntries.filter { entry.connections.contains($0.id) }
    }
    
    func getFollowUpPrompts(for entry: StoryEntry) -> [String] {
        return entry.storyPrompt.followUps
    }
    
    // MARK: - Statistics
    
    var totalEntries: Int { storyEntries.count }
    var completedEntries: Int { storyEntries.filter { $0.isCompleted }.count }
    var activeThreads: Int { storyThreads.count }
    var storyProgress: Double {
        totalEntries > 0 ? Double(completedEntries) / Double(totalEntries) : 0
    }
    
    func getCategoryProgress() -> [(category: StoryCategory, count: Int)] {
        let categoryCounts = Dictionary(grouping: storyEntries) { $0.storyPrompt.category }
            .mapValues { $0.count }
        
        return StoryCategory.allCases.map { category in
            (category: category, count: categoryCounts[category] ?? 0)
        }.sorted { $0.count > $1.count }
    }
    
    // MARK: - Data Persistence
    
    private func saveData() {
        if let entriesData = try? JSONEncoder().encode(storyEntries) {
            UserDefaults.standard.set(entriesData, forKey: "InterThreaded_StoryEntries")
        }
    }
    
    private func loadData() {
        if let entriesData = UserDefaults.standard.data(forKey: "InterThreaded_StoryEntries"),
           let loadedEntries = try? JSONDecoder().decode([StoryEntry].self, from: entriesData) {
            storyEntries = loadedEntries
            findStoryConnections()
        }
    }
}
