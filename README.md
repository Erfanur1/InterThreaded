# InterThreaded - Story Threading App

## Overview
InterThreaded transforms mundane daily tasks into narrative threads, automatically connecting related life experiences through guided story prompts.

## Architecture
- **MVVM Pattern**: Clear separation between Views, ViewModel, and Models
- **Protocol-Oriented Design**: StoryContent protocol ensures consistent behavior
- **Object-Oriented Concepts**: Inheritance and encapsulation in story models

- ### First Run
1. Open the app and navigate to the "Today" tab
2. Choose from 2-3 daily story prompts
3. Write your story using the provided inspiration
4. Watch as your entries automatically connect over time
5. Explore the "Threads" tab to see your story web growing

### Day 1: First Story Entry
User chooses "New Horizons" prompt and creates:
- **"Tried the new coffee shop downtown"** - "Finally worked up the courage to visit that café I walk past daily. The barista recommended their lavender latte. Ended up chatting with a regular customer about local hiking trails."

### Day 3: Threading Begins  
App offers "Heart Connections" prompt (connected to New Horizons). User creates:
- **"Called mom about hiking"** - "Remembered those hiking trails the customer mentioned at the coffee shop. Called mom to plan a weekend hike together - something we haven't done since I was a kid."
- App automatically connects the coffee shop story with the mom story, creating the first cross-category thread.

### Day 7: Rich Story Web
User now has multiple connected entries:
- Coffee shop visit → Led to hiking discovery → Reconnected with mom → Regular family activities
- **Result:** Instead of scattered entries, the user has built a coherent narrative where one small act of courage (trying a new café) led to strengthening family relationships.

## Key Features
- Guided story prompts prevent scattered content
- Automatic threading based on story categories
- Cross-category connection detection
- Dark theme UI with clean card-based design

## Technical Implementation
- SwiftUI for modern UI development
- Combine framework for reactive programming
- UserDefaults for data persistence
- Protocol-oriented architecture for extensibility

## Installation
1. Clone the repository
2. Open InterThreaded.xcodeproj in Xcode
3. Build and run on iOS 16.0+
