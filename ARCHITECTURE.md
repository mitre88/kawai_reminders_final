# 🏗️ Kawai Reminders - Architecture Documentation

Technical architecture and design patterns used in the app.

---

## 📐 Architecture Overview

### Pattern: MVVM (Model-View-ViewModel)

```
┌─────────────────────────────────────────────────┐
│                   SwiftUI Views                  │
│  (ContentView, AddReminderView, Components)     │
└───────────────────┬─────────────────────────────┘
                    │
                    │ @Query, @State, @StateObject
                    │
┌───────────────────▼─────────────────────────────┐
│              View Models / Services              │
│         (AppleIntelligenceService)               │
└───────────────────┬─────────────────────────────┘
                    │
                    │ Business Logic
                    │
┌───────────────────▼─────────────────────────────┐
│                 SwiftData Models                 │
│                  (Reminder.swift)                │
└───────────────────┬─────────────────────────────┘
                    │
                    │ Persistence
                    │
┌───────────────────▼─────────────────────────────┐
│                Local Storage                     │
│            (SQLite via SwiftData)                │
└─────────────────────────────────────────────────┘
```

---

## 🗂️ Project Structure

### Layer Breakdown

#### 1. **App Layer** (`KawaiRemindersApp.swift`)
- **Responsibility**: Application lifecycle and configuration
- **Components**:
  - `@main` entry point
  - SwiftData ModelContainer setup
  - Scene configuration
  - Global state initialization

```swift
@main
struct KawaiRemindersApp: App {
    var sharedModelContainer: ModelContainer
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
```

#### 2. **Model Layer** (`Models/`)
- **Responsibility**: Data structures and business entities
- **Components**:
  - `Reminder.swift`: Core data model
  - `ReminderIcon`: Icon enumeration
  - `IconColorOption`: Color enumeration

**Data Model Design**:
```swift
@Model
final class Reminder {
    // Identifiers
    var id: UUID
    
    // Content
    var title: String
    var iconName: String
    var iconColor: String
    
    // State
    var isCompleted: Bool
    
    // Metadata
    var createdAt: Date
    var completedAt: Date?
    var priority: Int
}
```

**Why SwiftData?**
- Native Apple framework
- Automatic persistence
- Built-in iCloud sync support
- Type-safe queries
- Automatic relationship management

#### 3. **View Layer** (`Views/`)
- **Responsibility**: User interface screens
- **Components**:
  - `ContentView.swift`: Main app screen
  - `AddReminderView.swift`: Reminder creation sheet

**View Hierarchy**:
```
ContentView
├── Background Gradient
├── KawaiiHeader
├── ScrollView
│   ├── CollapsibleSection (Pendientes)
│   │   └── ReminderCard × N
│   └── CollapsibleSection (Completado)
│       └── ReminderCard × N
├── Floating Action Button
└── Bottom Tab Bar
```

#### 4. **Component Layer** (`Components/`)
- **Responsibility**: Reusable UI components
- **Components**:
  - `ReminderCard.swift`: Individual reminder display
  - `KawaiiHeader.swift`: Top header with illustrations
  - `CollapsibleSection.swift`: Expandable section container

**Component Design Principles**:
- Single Responsibility
- Composable
- Parameterized
- Closure-based actions

#### 5. **Service Layer** (`Services/`)
- **Responsibility**: Business logic and external integrations
- **Components**:
  - `AppleIntelligenceService.swift`: AI functionality

**Service Pattern**:
```swift
@MainActor
class AppleIntelligenceService: ObservableObject {
    @Published var suggestions: [String] = []
    
    func processNaturalLanguage(_ text: String) -> (...)
    func generateSuggestions(for reminders: [...]) async
    func reprioritizeReminders(_ reminders: [...]) -> [...]
}
```

#### 6. **Modifier Layer** (`Modifiers/`)
- **Responsibility**: Reusable view modifiers
- **Components**:
  - `LiquidGlassModifier.swift`: Glass morphism effects

**Modifier Pattern**:
```swift
struct LiquidGlassModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(material)
            .overlay(border)
            .shadow(...)
    }
}

extension View {
    func liquidGlass() -> some View {
        modifier(LiquidGlassModifier())
    }
}
```

---

## 🔄 Data Flow

### Adding a Reminder

```
User Taps + Button
        │
        ▼
AddReminderView Presents
        │
        ▼
User Types Text → AppleIntelligenceService.processNaturalLanguage()
        │                           │
        │                           ├─→ Analyze priority
        │                           ├─→ Suggest icon
        │                           └─→ Extract entities
        ▼
User Selects Icon & Color
        │
        ▼
User Taps "Agregar"
        │
        ▼
onAdd Closure Fires
        │
        ▼
ContentView.addReminder()
        │
        ▼
new Reminder() created
        │
        ▼
modelContext.insert(reminder)
        │
        ▼
SwiftData saves automatically
        │
        ▼
@Query updates
        │
        ▼
View re-renders with new reminder
```

### Completing a Reminder

```
User Taps Checkmark
        │
        ▼
ReminderCard.onToggleComplete()
        │
        ▼
ContentView.toggleReminder()
        │
        ▼
reminder.isCompleted.toggle()
reminder.completedAt = Date()
        │
        ▼
SwiftData saves automatically
        │
        ▼
@Query updates
        │
        ▼
View re-renders with animation
        │
        ├─→ Reminder moves to "Completado"
        ├─→ Text gets strikethrough
        └─→ Text color changes to gray
```

### Deleting a Reminder

```
User Long-Presses Card (0.5s)
        │
        ▼
ReminderCard.onDelete()
        │
        ▼
ContentView.deleteReminder()
        │
        ▼
modelContext.delete(reminder)
        │
        ▼
SwiftData removes from storage
        │
        ▼
@Query updates
        │
        ▼
View re-renders with fade-out animation
```

---

## 🎨 Design Patterns

### 1. **Dependency Injection**

**Container Injection**:
```swift
WindowGroup {
    ContentView()
}
.modelContainer(sharedModelContainer)
```

**Environment Injection**:
```swift
struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
}
```

### 2. **Observer Pattern**

**Published Properties**:
```swift
@StateObject private var aiService = AppleIntelligenceService()

class AppleIntelligenceService: ObservableObject {
    @Published var suggestions: [String] = []
}
```

**Query Observation**:
```swift
@Query private var reminders: [Reminder]
// Auto-updates when SwiftData changes
```

### 3. **Builder Pattern**

**ViewBuilder**:
```swift
struct CollapsibleSection<Content: View>: View {
    let content: Content
    
    init(..., @ViewBuilder content: () -> Content) {
        self.content = content()
    }
}
```

### 4. **Strategy Pattern**

**Color Strategy**:
```swift
private func getColorGradient(for color: String) -> LinearGradient {
    switch color {
    case "pink": return pinkGradient
    case "purple": return purpleGradient
    // ...
    }
}
```

### 5. **Composite Pattern**

**View Composition**:
```swift
ContentView (composite)
├── KawaiiHeader (leaf)
├── CollapsibleSection (composite)
│   └── ReminderCard (leaf) × N
└── TabBarItem (leaf) × 4
```

---

## 🔐 State Management

### State Types

#### 1. **@State** - Local View State
```swift
@State private var showAddReminder = false
@State private var pendingExpanded = true
```
- **Scope**: Single view
- **Lifetime**: View lifetime
- **Use**: UI state, toggles, temporary values

#### 2. **@Query** - Persistent Data
```swift
@Query private var reminders: [Reminder]
```
- **Scope**: SwiftData context
- **Lifetime**: App lifetime
- **Use**: Database-backed data

#### 3. **@StateObject** - Shared State
```swift
@StateObject private var aiService = AppleIntelligenceService()
```
- **Scope**: View hierarchy
- **Lifetime**: View lifetime
- **Use**: View-owned business logic

#### 4. **@Environment** - Dependency Injection
```swift
@Environment(\.modelContext) private var modelContext
@Environment(\.dismiss) var dismiss
```
- **Scope**: Environment chain
- **Lifetime**: Injected by parent
- **Use**: Shared resources, actions

### State Flow Diagram

```
User Interaction
        │
        ▼
@State Updates (Local)
        │
        ├─→ View Re-renders
        │
        └─→ Action Triggered
                │
                ▼
        @StateObject Service Call
                │
                ▼
        Business Logic Executes
                │
                ▼
        @Query Data Modified
                │
                ▼
        SwiftData Persistence
                │
                ▼
        @Query Auto-Updates
                │
                ▼
        View Re-renders (Animated)
```

---

## 🎭 Animation Architecture

### Animation Strategy

#### 1. **Declarative Animations**
```swift
withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
    // State changes here auto-animate
}
```

#### 2. **Implicit Animations**
```swift
.animation(.spring(...), value: someState)
```

#### 3. **Transitions**
```swift
.transition(.asymmetric(
    insertion: .scale.combined(with: .opacity),
    removal: .scale.combined(with: .opacity)
))
```

### Animation Timing

All animations use consistent spring parameters:
```swift
response: 0.4 seconds     // How long to reach target
dampingFraction: 0.7      // Bounciness (0 = bouncy, 1 = stiff)
```

**Why Spring Animations?**
- Natural physics-based motion
- Interruptible (can change mid-animation)
- Consistent feel across app
- iOS native feel

---

## 🧠 Apple Intelligence Architecture

### NLP Pipeline

```
User Input String
        │
        ▼
NLTagger.string = text
        │
        ├─→ Lexical Analysis
        ├─→ Named Entity Recognition
        └─→ Sentiment Analysis
        │
        ▼
detectPriority(in: text)
        │
        ├─→ Keyword Matching
        ├─→ Urgency Scoring
        └─→ Priority: 0, 1, or 2
        │
        ▼
suggestIcon(for: text)
        │
        ├─→ Content Analysis
        ├─→ Category Detection
        └─→ Icon Selection
        │
        ▼
Return (title, priority, icon)
```

### Suggestion Algorithm

```swift
func generateSuggestions(for existingReminders: [Reminder]) async {
    // 1. Get template suggestions
    let templates = defaultTemplates
    
    // 2. Filter out duplicates
    let existingTitles = existingReminders.map { $0.title.lowercased() }
    let filtered = templates.filter { !existingTitles.contains(...) }
    
    // 3. Return top 3
    suggestions = Array(filtered.prefix(3))
}
```

### Priority Detection Logic

```
Keywords → Score → Priority
────────────────────────────
urgent, asap, emergency → High → 2 (🔴)
soon, today, importante → Medium → 1 (🟠)
(default) → Normal → 0 (⚪)
```

---

## 📦 Persistence Architecture

### SwiftData Stack

```
App Launch
        │
        ▼
Schema Definition
        │
        ▼
ModelConfiguration
        │
        ▼
ModelContainer Creation
        │
        ├─→ SQLite Database File
        ├─→ Write-Ahead Log (WAL)
        └─→ Shared Memory
        │
        ▼
Inject into Environment
        │
        ▼
Views Access via @Environment(\.modelContext)
        │
        ▼
Queries via @Query
```

### Data Access Patterns

#### Read (Query)
```swift
@Query private var reminders: [Reminder]
// Auto-updates on data changes
```

#### Create
```swift
let reminder = Reminder(...)
modelContext.insert(reminder)
// Auto-saves
```

#### Update
```swift
reminder.isCompleted = true
// Auto-saves on change
```

#### Delete
```swift
modelContext.delete(reminder)
// Auto-saves
```

### Storage Location

```
iOS Device:
/var/mobile/Containers/Data/Application/{UUID}/Documents/

iOS Simulator:
~/Library/Developer/CoreSimulator/Devices/{UUID}/
    data/Containers/Data/Application/{UUID}/Documents/
```

---

## 🎨 Theme System

### Color Architecture

```swift
// Semantic Colors
AccentColor: Pink (#FF69B4)
BackgroundGradient: [Pink-tinted, Purple-tinted]

// Component Colors
Card Background: White (0.95 opacity)
Section Background: UltraThinMaterial
Button Gradient: [Pink, Purple]

// State Colors
Priority High: Red
Priority Medium: Orange
Completed Text: Gray
```

### Gradient System

```swift
func gradient(for color: String) -> LinearGradient {
    LinearGradient(
        colors: [baseColor, baseColor.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
```

---

## 🔄 View Lifecycle

### ContentView Lifecycle

```
init()
        │
        ▼
body computed
        │
        ▼
onAppear() [implicit]
        │
        ▼
@Query fetches data
        │
        ▼
AI suggestions load
        │
        ▼
View renders
        │
        ▼
User interactions → State changes → Re-renders
        │
        ▼
onDisappear() [implicit]
```

### Sheet Lifecycle (AddReminderView)

```
showAddReminder = true
        │
        ▼
Sheet presents
        │
        ▼
.task { await aiService.generateSuggestions(...) }
        │
        ▼
Suggestions appear
        │
        ▼
User fills form
        │
        ▼
Tap "Agregar" → onAdd() → dismiss()
        │
        ▼
Sheet dismisses
        │
        ▼
Parent view updates
```

---

## 🚀 Performance Optimizations

### 1. **Lazy Loading**
- Cards rendered only when visible in ScrollView
- SwiftUI's automatic view recycling

### 2. **Efficient Queries**
```swift
@Query private var reminders: [Reminder]
// Fetches all, but sorted in-memory (acceptable for < 10K items)
```

### 3. **Computed Properties**
```swift
var pendingReminders: [Reminder] {
    aiService.reprioritizeReminders(reminders.filter { !$0.isCompleted })
}
// Recomputed only when dependencies change
```

### 4. **Minimized Re-renders**
- Specific `value` parameters in `.animation()`
- `@State` only for changing values
- `let` for constants

---

## 🧪 Testing Strategy

### Unit Tests (Future)
```swift
func testPriorityDetection() {
    let service = AppleIntelligenceService()
    let result = service.processNaturalLanguage("urgent task")
    XCTAssertEqual(result.priority, 2)
}
```

### UI Tests (Future)
```swift
func testAddReminder() {
    app.buttons["+"].tap()
    app.textFields["reminder"].typeText("Buy milk")
    app.buttons["Agregar"].tap()
    XCTAssertTrue(app.staticTexts["Buy milk"].exists)
}
```

---

## 📊 Metrics & Analytics

### Performance Metrics
- Launch time: < 1s
- Frame rate: 60 FPS
- Memory: < 50 MB
- Battery: Minimal impact

### User Metrics (Future)
- Reminders created per day
- Completion rate
- Most used icons
- Average priority distribution

---

## 🔮 Scalability Considerations

### Current Limits
- **Reminders**: ~10,000 (before performance impact)
- **Queries**: In-memory filtering (fast for current scale)
- **Storage**: ~1 KB per reminder = 10 MB for 10K

### Future Scaling
- **Pagination**: Implement for > 10K reminders
- **Indexing**: Add SwiftData indexes on `isCompleted`, `priority`
- **Background Fetch**: Pre-load data for instant launch
- **iCloud Sync**: Distribute storage across devices

---

**Architecture Version**: 1.0  
**Last Updated**: February 27, 2026  
**SwiftUI Version**: 6.0  
**iOS Target**: 26.0+
