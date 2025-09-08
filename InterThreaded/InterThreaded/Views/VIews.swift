import SwiftUI

// MARK: - Theme Colors

extension Color {
    static let threadRed = Color(red: 0.8, green: 0.2, blue: 0.3)
    static let darkBackground = Color(red: 0.1, green: 0.1, blue: 0.15)
    static let cardBackground = Color(red: 0.15, green: 0.15, blue: 0.2)
}

// MARK: - Main Content View

struct ContentView: View {
    @StateObject private var viewModel = InterThreadedViewModel()
    
    var body: some View {
        ZStack {
            // Force dark background
            Color.darkBackground
                .ignoresSafeArea()
            
            TabView {
                TodayView()
                    .tabItem {
                        Image(systemName: "sun.max.fill")
                        Text("Today")
                    }
                    .environmentObject(viewModel)
                
                StoryFlowView()
                    .tabItem {
                        Image(systemName: "book.fill")
                        Text("Stories")
                    }
                    .environmentObject(viewModel)
                
                ThreadsView()
                    .tabItem {
                        Image(systemName: "link")
                        Text("Threads")
                    }
                    .environmentObject(viewModel)
                
                ProgressView()
                    .tabItem {
                        Image(systemName: "chart.bar.fill")
                        Text("Progress")
                    }
                    .environmentObject(viewModel)
            }
            .accentColor(.threadRed)
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Today View

struct TodayView: View {
    @EnvironmentObject var viewModel: InterThreadedViewModel
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    Text("Your Story Continues")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.top)
                    
                    ForEach(viewModel.todaysPrompts) { prompt in
                        PromptCard(prompt: prompt)
                            .environmentObject(viewModel)
                    }
                    
                    if !viewModel.storyEntries.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Recent Threads")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.horizontal)
                            
                            ForEach(viewModel.storyEntries.prefix(3), id: \.id) { entry in
                                RecentEntryCard(entry: entry)
                                    .environmentObject(viewModel)
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
            .navigationTitle("InterThreaded")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

// MARK: - Prompt Card

struct PromptCard: View {
    let prompt: StoryPrompt
    @EnvironmentObject var viewModel: InterThreadedViewModel
    @State private var showingCreateView = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: prompt.category.icon)
                    .foregroundColor(prompt.category.color)
                    .font(.title2)
                    .padding(10)
                    .background(Circle().fill(prompt.category.color.opacity(0.2)))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(prompt.category.rawValue)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text(prompt.prompt)
                        .font(.body)
                        .foregroundColor(.gray)
                }
                
                Spacer()
            }
            
            Button("Start This Thread") {
                showingCreateView = true
            }
            .buttonStyle(.borderedProminent)
            .tint(prompt.category.color)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.cardBackground)
        )
        .sheet(isPresented: $showingCreateView) {
            CreateStoryEntryView(prompt: prompt)
                .environmentObject(viewModel)
        }
    }
}

// MARK: - Create Story Entry View

struct CreateStoryEntryView: View {
    let prompt: StoryPrompt
    @EnvironmentObject var viewModel: InterThreadedViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var title = ""
    @State private var content = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    HStack {
                        Image(systemName: prompt.category.icon)
                            .foregroundColor(prompt.category.color)
                        Text(prompt.category.rawValue)
                            .font(.headline)
                            .foregroundColor(prompt.category.color)
                    }
                    Text(prompt.prompt)
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                
                Section("Your Story") {
                    TextField("Chapter title", text: $title)
                    TextField("Tell your story...", text: $content, axis: .vertical)
                        .lineLimit(4...8)
                }
                
                Section("Need inspiration?") {
                    ForEach(prompt.followUps, id: \.self) { followUp in
                        Button(followUp) {
                            if content.isEmpty {
                                content = followUp + " "
                            } else {
                                content += "\n\n" + followUp + " "
                            }
                        }
                        .foregroundColor(.threadRed)
                    }
                }
                
                Section {
                    Button("Add to Story") {
                        viewModel.createStoryEntry(title: title, content: content, from: prompt)
                        dismiss()
                    }
                    .disabled(title.isEmpty || content.isEmpty)
                    .frame(maxWidth: .infinity)
                    .buttonStyle(.borderedProminent)
                    .tint(.threadRed)
                }
            }
            .navigationTitle("New Chapter")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .alert("Threads Connected!", isPresented: $viewModel.showingConnectionAlert) {
                Button("Great!") {
                    viewModel.newConnectionMessage = nil
                }
            } message: {
                if let message = viewModel.newConnectionMessage {
                    Text(message)
                }
            }
        }
    }
}

// MARK: - Story Flow View

struct StoryFlowView: View {
    @EnvironmentObject var viewModel: InterThreadedViewModel
    
    var body: some View {
        NavigationView {
            VStack {
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    TextField("Search your story...", text: $viewModel.searchText)
                        .foregroundColor(.white)
                }
                .padding()
                .background(Color.cardBackground)
                .cornerRadius(10)
                .padding(.horizontal)
                
                // Category filters
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        FilterButton(title: "All", isSelected: viewModel.selectedCategory == nil) {
                            viewModel.selectedCategory = nil
                        }
                        ForEach(StoryCategory.allCases, id: \.self) { category in
                            FilterButton(title: category.rawValue, isSelected: viewModel.selectedCategory == category) {
                                viewModel.selectedCategory = category
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                
                // Story entries
                List {
                    ForEach(viewModel.filteredEntries) { entry in
                        StoryEntryRow(entry: entry)
                            .environmentObject(viewModel)
                            .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Chronicle")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

// MARK: - Story Entry Row

struct StoryEntryRow: View {
    @ObservedObject var entry: StoryEntry
    @EnvironmentObject var viewModel: InterThreadedViewModel
    @State private var showingConnections = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: entry.storyPrompt.category.icon)
                    .foregroundColor(entry.storyPrompt.category.color)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.title)
                        .font(.headline)
                        .foregroundColor(.white)
                        .strikethrough(entry.isCompleted)
                    
                    Text(entry.content)
                        .font(.body)
                        .foregroundColor(.gray)
                        .lineLimit(2)
                }
                
                Spacer()
                
                VStack {
                    Button(action: {
                        viewModel.completeStoryEntry(entry)
                    }) {
                        Image(systemName: entry.isCompleted ? "heart.fill" : "heart")
                            .foregroundColor(entry.isCompleted ? .threadRed : .gray)
                    }
                    
                    if !entry.connections.isEmpty {
                        Button("\(entry.connections.count) threads") {
                            showingConnections.toggle()
                        }
                        .font(.caption)
                        .foregroundColor(.threadRed)
                    }
                }
            }
            
            // Category badge
            Text(entry.storyPrompt.category.rawValue)
                .font(.caption)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(entry.storyPrompt.category.color.opacity(0.3))
                .foregroundColor(.white)
                .cornerRadius(8)
            
            // Connected entries
            if showingConnections {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Connected threads:")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    ForEach(viewModel.getConnectedEntries(for: entry.id).prefix(3), id: \.id) { connected in
                        HStack {
                            Image(systemName: connected.storyPrompt.category.icon)
                                .foregroundColor(connected.storyPrompt.category.color)
                            Text(connected.title)
                                .font(.caption)
                                .foregroundColor(.white)
                            Spacer()
                        }
                    }
                }
                .padding(.top, 4)
                .padding(.horizontal, 8)
                .background(Color.threadRed.opacity(0.1))
                .cornerRadius(8)
            }
        }
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(12)
        .swipeActions {
            Button("Delete", role: .destructive) {
                viewModel.deleteStoryEntry(entry)
            }
        }
    }
}

// MARK: - Recent Entry Card

struct RecentEntryCard: View {
    @ObservedObject var entry: StoryEntry
    @EnvironmentObject var viewModel: InterThreadedViewModel
    
    var body: some View {
        HStack {
            Image(systemName: entry.storyPrompt.category.icon)
                .foregroundColor(entry.storyPrompt.category.color)
                .font(.title3)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                
                Text(entry.storyPrompt.category.rawValue)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Button(action: {
                viewModel.completeStoryEntry(entry)
            }) {
                Image(systemName: entry.isCompleted ? "heart.fill" : "heart")
                    .foregroundColor(entry.isCompleted ? .threadRed : .gray)
            }
        }
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(8)
    }
}

// MARK: - Threads View

struct ThreadsView: View {
    @EnvironmentObject var viewModel: InterThreadedViewModel
    
    var body: some View {
        NavigationView {
            if viewModel.storyThreads.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "link")
                        .font(.system(size: 60))
                        .foregroundColor(.threadRed.opacity(0.6))
                    
                    Text("No Threads Yet")
                        .font(.title2)
                        .foregroundColor(.white)
                    
                    Text("Create story entries to see connections!")
                        .multilineTextAlignment(.center)
                        .foregroundColor(.gray)
                }
                .padding()
            } else {
                List {
                    ForEach(viewModel.storyThreads) { thread in
                        HStack {
                            Image(systemName: thread.category.icon)
                                .foregroundColor(thread.category.color)
                                .font(.title2)
                            
                            VStack(alignment: .leading) {
                                Text(thread.title)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                Text("\(thread.entryIds.count) connected chapters")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }
                            
                            Spacer()
                            
                            Text(String(format: "%.0f%%", thread.strength * 100))
                                .font(.headline)
                                .foregroundColor(thread.category.color)
                        }
                        .padding(.vertical, 4)
                        .listRowBackground(Color.clear)
                    }
                    
                    if viewModel.storyThreads.count > 1 {
                        Section("Cross-Thread Connections") {
                            ForEach(getCrossConnections(), id: \.self) { connection in
                                Text(connection)
                                    .foregroundColor(.threadRed)
                                    .listRowBackground(Color.clear)
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle("Threads")
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
    
    private func getCrossConnections() -> [String] {
        var connections = Set<String>()
        
        for entry in viewModel.storyEntries {
            for connectionId in entry.connections {
                if let connectedEntry = viewModel.storyEntries.first(where: { $0.id == connectionId }) {
                    if entry.storyPrompt.category != connectedEntry.storyPrompt.category {
                        let connection = "\(entry.storyPrompt.category.rawValue) ↔ \(connectedEntry.storyPrompt.category.rawValue)"
                        connections.insert(connection)
                    }
                }
            }
        }
        
        return Array(connections).sorted()
    }
}

// MARK: - Progress View

struct ProgressView: View {
    @EnvironmentObject var viewModel: InterThreadedViewModel
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        StatCard(title: "Story Chapters", value: "\(viewModel.totalEntries)", color: .threadRed)
                        StatCard(title: "Completed", value: "\(viewModel.completedEntries)", color: .green)
                        StatCard(title: "Active Threads", value: "\(viewModel.activeThreads)", color: .blue)
                        StatCard(title: "Progress", value: String(format: "%.0f%%", viewModel.storyProgress * 100), color: .purple)
                    }
                    .padding()
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Story Categories")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                        ForEach(viewModel.getCategoryProgress(), id: \.category) { item in
                            HStack {
                                Image(systemName: item.category.icon)
                                    .foregroundColor(item.category.color)
                                Text(item.category.rawValue)
                                    .foregroundColor(.white)
                                Spacer()
                                Text("\(item.count)")
                                    .fontWeight(.bold)
                                    .foregroundColor(item.category.color)
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .navigationTitle("Progress")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

// MARK: - Supporting Views

struct FilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.threadRed : Color.cardBackground)
                .foregroundColor(.white)
                .cornerRadius(16)
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
            
            Text(value)
                .font(.title2)
                .bold()
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.cardBackground)
                .shadow(color: Color.black.opacity(0.2), radius: 3, x: 0, y: 1)
        )
    }
}

