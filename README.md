# 🎀 Kawai Reminders

A delightful iOS 26 reminder app with a kawaii pastel aesthetic, featuring Liquid Glass effects and Apple Intelligence integration.

![iOS](https://img.shields.io/badge/iOS-26.0%2B-blue)
![Swift](https://img.shields.io/badge/Swift-5.10-orange)
![SwiftUI](https://img.shields.io/badge/SwiftUI-6.0-green)

## ✨ Features

### 🎨 Kawaii Design
- **Pastel Pink & Purple Gradient** background that matches the reference design
- **Playful Kawaii Illustrations** - Birthday party characters with balloons, cake, and party poppers
- **Soft Rounded Corners** on all UI elements for that cute aesthetic
- **Colorful Circular Icons** for each reminder (gift, cake, balloon, party popper, heart, star, etc.)
- **Smooth Animations** with spring physics for delightful interactions

### 🔮 Liquid Glass Aesthetic (iOS 26)
- **Glass Morphism Effects** on cards and UI elements
- **Ultra Thin Material** backgrounds with beautiful blur
- **Gradient Borders** that shimmer with white opacity
- **Shadow Effects** for depth and dimension
- **Modern iOS 26 Visual Language** throughout the app

### 🤖 Apple Intelligence Integration
- **Smart Suggestions** - AI-powered reminder recommendations
- **Natural Language Processing** - Just type naturally, the app understands context
- **Context-Aware Prioritization** - Automatically sorts reminders by importance
- **Intelligent Icon Suggestions** - AI picks the perfect icon based on your reminder text
- **Priority Detection** - Understands urgency from keywords like "urgent", "importante", "ASAP"

### 📱 Core Functionality
- ✅ **Add Reminders** via beautiful floating action button
- ✅ **Mark Complete** by tapping the pink checkmark button
- ✅ **Collapsible Sections** - "Pendientes" (Pending) and "Completado" (Completed)
- ✅ **Long-Press to Delete** completed reminders
- ✅ **Icon & Color Picker** - Choose from 10 kawaii icons and 6 pastel colors
- ✅ **Persistent Storage** using SwiftData
- ✅ **Priority Indicators** - Visual dots for high and medium priority items
- ✅ **Spanish Language Support** - Perfect for Spanish speakers

### 🎭 UI Components
- **Kawaii Header** with hamburger menu and options button
- **Reminder Cards** with liquid glass effect
- **Bottom Tab Bar** with kawaii icons
- **Floating Action Button** with gradient and shadow
- **Smooth Transitions** between all states

## 🚀 Getting Started

### Prerequisites
- **Xcode 16.0+** (for iOS 26 SDK)
- **macOS Sequoia or later**
- **iOS 26.0+ Device or Simulator**
- **Apple Developer Account** (for Apple Intelligence features)

### Installation

1. **Clone or Download** this project to your Mac:
   ```bash
   cd ~/Desktop/kawai\ reminders/
   ```

2. **Open in Xcode**:
   ```bash
   open KawaiReminders.xcodeproj
   ```
   
   Or simply double-click `KawaiReminders.xcodeproj` in Finder.

3. **Configure Signing**:
   - Select the project in Xcode's navigator
   - Go to "Signing & Capabilities" tab
   - Select your Team
   - Xcode will automatically create a bundle identifier

4. **Build and Run**:
   - Select your target device (iOS 26 Simulator or physical device)
   - Press `⌘ + R` or click the Play button
   - The app will build and launch automatically

## App Review Prep

### Settings Navigation Fix
- `Notifications`, `Apple Intelligence`, and `Theme` now open through `NavigationStack` path-based navigation instead of multiple modal sheets attached to the root tab container.
- The app no longer asks for notification permission automatically on launch, which keeps first-run review flows deterministic.

### Deterministic Demo Launch
The app supports launch arguments for review and screenshots:

```bash
UITestMode
UITestSeedDemo
UITestSkipLaunchScreen
UITestTab settings
UITestSettingsDestination theme
```

You can also deep link directly to settings destinations:

```bash
kawaireminders://tab/settings/notifications
kawaireminders://tab/settings/apple-intelligence
kawaireminders://tab/settings/theme
```

### Screenshot Generation
Use the helper below to rebuild the project, seed demo data, and capture App Store screenshots for the `6.5-inch` iPhone and `13-inch` iPad slots:

```bash
./scripts/generate_store_screenshots.sh
```

If the simulators were just created, open Simulator once and let each device finish its first boot before running the script.

Generated files are written to:

```bash
screenshots/generated
```

## 📁 Project Structure

```
KawaiReminders/
├── KawaiRemindersApp.swift          # Main app entry point with SwiftData setup
├── Models/
│   └── Reminder.swift                # SwiftData model for reminders
├── Views/
│   ├── ContentView.swift             # Main view with gradient background
│   └── AddReminderView.swift         # Add reminder sheet with AI suggestions
├── Components/
│   ├── ReminderCard.swift            # Individual reminder card with liquid glass
│   ├── KawaiiHeader.swift            # Top header with illustrations
│   └── CollapsibleSection.swift      # Expandable sections for pending/completed
├── Services/
│   └── AppleIntelligenceService.swift # AI integration for smart features
├── Modifiers/
│   └── LiquidGlassModifier.swift     # Custom view modifiers for glass effects
└── Assets.xcassets/                  # App icons and color assets
    ├── AppIcon.appiconset/
    ├── AccentColor.colorset/
    └── LaunchColor.colorset/
```

## 🎨 Design Details

### Color Palette
- **Primary Pink**: `rgb(255, 105, 180)` - #FF69B4
- **Secondary Purple**: `rgb(230, 180, 255)` - #E6B4FF
- **Background Gradient**: Pink (#FFCCE5) → Purple (#E6B4FF)
- **Icon Colors**: Pink, Purple, Blue, Mint, Yellow, Orange

### Icons Available
- 🎁 Gift (`gift.fill`)
- 🎂 Birthday Cake (`birthday.cake.fill`)
- 🎈 Balloon (`balloon.fill`)
- 🎉 Party Popper (`party.popper.fill`)
- ❤️ Heart (`heart.fill`)
- ⭐ Star (`star.fill`)
- ✨ Sparkles (`sparkles`)
- 🌙 Moon & Stars (`moon.stars.fill`)
- ☁️ Cloud (`cloud.fill`)
- ☀️ Sun (`sun.max.fill`)

### Typography
- **Font Family**: SF Rounded (system design: `.rounded`)
- **Title**: 36pt, Bold
- **Section Headers**: 18pt, Bold
- **Body Text**: 16pt, Medium
- **Captions**: 14pt, Semibold

## 🤖 Apple Intelligence Features

### Natural Language Processing
The app uses `NLTagger` from Natural Language framework to:
- Extract semantic meaning from reminder text
- Detect priority based on keywords
- Suggest appropriate icons based on content
- Support multiple languages (English and Spanish)

### Smart Suggestions
The AI service generates contextual reminder suggestions:
- "Comprar flores para mamá 💐"
- "Preparar pastel de cumpleaños 🎂"
- "Envolver regalos 🎁"
- "Decorar la casa 🎈"

### Priority Detection
Automatically detects urgency:
- **High Priority** 🔴: "urgent", "asap", "urgente", "emergency"
- **Medium Priority** 🟠: "soon", "pronto", "today", "hoy"
- **Normal Priority**: Everything else

### Context-Aware Sorting
Reminders are intelligently sorted by:
1. Priority (High → Medium → Normal)
2. Creation date (Newest → Oldest)

## 🔧 Technical Implementation

### SwiftData Persistence
```swift
@Model
final class Reminder {
    var id: UUID
    var title: String
    var isCompleted: Bool
    var iconName: String
    var iconColor: String
    var createdAt: Date
    var completedAt: Date?
    var priority: Int
}
```

### Liquid Glass Effect
```swift
.background(
    RoundedRectangle(cornerRadius: 20)
        .fill(.ultraThinMaterial)
        .opacity(0.8)
)
.overlay(
    RoundedRectangle(cornerRadius: 20)
        .stroke(
            LinearGradient(
                colors: [.white.opacity(0.5), .white.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            lineWidth: 1
        )
)
```

### Animations
All state changes use spring animations:
```swift
.animation(.spring(response: 0.4, dampingFraction: 0.7), value: state)
```

## 🎯 Usage

### Adding a Reminder
1. Tap the **pink + button** in the bottom-right corner
2. Choose an **icon** and **color** from the picker
3. Type your reminder (AI will analyze it)
4. Review **AI suggestions** if you need inspiration
5. Tap "**Agregar Recordatorio**"

### Completing a Reminder
1. Tap the **pink checkmark button** on any reminder
2. Watch the smooth animation as it moves to "Completado"

### Deleting a Reminder
1. **Long-press** any reminder card
2. Confirm deletion (completed reminders only)

### Collapsing Sections
1. Tap the **section header** ("Pendientes" or "Completado")
2. The section will smoothly collapse/expand

## 🐛 Troubleshooting

### App Won't Build
- Ensure you're using **Xcode 16.0+**
- Check that **iOS 26 SDK** is installed
- Verify your **Team** is selected in Signing & Capabilities

### Apple Intelligence Not Working
- Apple Intelligence requires iOS 26.0+
- Enable in **Settings → Apple Intelligence**
- Grant permission when prompted

### Data Not Persisting
- SwiftData creates the database automatically
- Check that ModelContainer is properly configured
- Try resetting the simulator: `Device → Erase All Content and Settings`

### Icons Not Displaying
- Some SF Symbols require iOS 26+
- Check that you're running on compatible hardware
- Use fallback icons if needed

## 📱 Screenshots

The app perfectly recreates the reference design with:
- ✅ Pink to purple gradient background
- ✅ Kawaii birthday party illustrations at top
- ✅ "Hoy" title in rounded bold font
- ✅ Hamburger and options menu buttons
- ✅ Collapsible "Pendientes" and "Completado" sections
- ✅ White reminder cards with colorful circular icons
- ✅ Pink checkmark completion buttons
- ✅ Bottom tab bar with kawaii icons
- ✅ Floating + button with gradient and shadow

## 🚧 Future Enhancements

- [ ] iCloud sync across devices
- [ ] Widget support for Home Screen
- [ ] Siri integration for voice reminders
- [ ] Notification scheduling
- [ ] Categories and tags
- [ ] Dark mode variant with deeper purples
- [ ] Custom illustrations (user-uploadable kawaii characters)
- [ ] Haptic feedback for interactions
- [ ] Confetti animation on completion
- [ ] Export/Import reminders

## 📄 License

This project is open source and available for personal and educational use.

## 🙏 Credits

- **Design Inspiration**: Kawaii aesthetic and pastel color trends
- **Technology**: SwiftUI, SwiftData, Apple Intelligence
- **SF Symbols**: Apple's comprehensive icon library
- **Built with**: OpenClaw AI Assistant

## 💖 About

Kawai Reminders combines the delightful kawaii aesthetic with cutting-edge iOS 26 technology to create a reminder app that's not just functional, but genuinely joyful to use. Every interaction is crafted to bring a smile to your face while keeping you organized.

---

**Made with 🎀 and AI**  
*iOS 26 • SwiftUI • Apple Intelligence • Liquid Glass*
