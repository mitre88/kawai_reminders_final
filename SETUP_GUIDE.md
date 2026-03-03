# 🎀 Kawai Reminders - Detailed Setup Guide

Complete step-by-step instructions to get Kawai Reminders running on your device.

## 📋 Table of Contents
1. [System Requirements](#system-requirements)
2. [First-Time Setup](#first-time-setup)
3. [Opening the Project](#opening-the-project)
4. [Configuring Code Signing](#configuring-code-signing)
5. [Running on Simulator](#running-on-simulator)
6. [Running on Physical Device](#running-on-physical-device)
7. [Enabling Apple Intelligence](#enabling-apple-intelligence)
8. [Troubleshooting](#troubleshooting)

---

## 📱 System Requirements

### Development Machine
- **macOS**: Sequoia (15.0) or later
- **Xcode**: Version 16.0 or later
- **Disk Space**: At least 5GB free
- **RAM**: 8GB minimum (16GB recommended)

### Target Devices
- **iOS**: Version 26.0 or later
- **iPhone**: Any model supporting iOS 26
- **iPad**: Any model supporting iOS 26 (universal app)

---

## 🚀 First-Time Setup

### Step 1: Install Xcode
1. Open the **App Store** on your Mac
2. Search for "**Xcode**"
3. Click **Get** or **Update**
4. Wait for download and installation (this can take 30+ minutes)
5. Open Xcode and agree to the license agreement
6. Wait for additional components to install

### Step 2: Install iOS 26 SDK
1. Open **Xcode**
2. Go to **Xcode → Settings** (⌘,)
3. Click **Platforms** tab
4. Find **iOS 26.0** and click **Get** if not installed
5. Wait for the SDK to download

### Step 3: Set Up Apple ID (Required for Device Testing)
1. In Xcode, go to **Xcode → Settings**
2. Click **Accounts** tab
3. Click the **+** button in the bottom-left
4. Select **Apple ID**
5. Sign in with your Apple ID
6. Wait for personal team to appear

---

## 📂 Opening the Project

### Method 1: Double-Click
1. Open **Finder**
2. Navigate to `~/Desktop/kawai reminders/`
3. Double-click `KawaiReminders.xcodeproj`
4. Xcode will open automatically

### Method 2: Terminal
```bash
cd ~/Desktop/kawai\ reminders/
open KawaiReminders.xcodeproj
```

### Method 3: From Xcode
1. Open **Xcode**
2. Click **File → Open**
3. Navigate to `~/Desktop/kawai reminders/`
4. Select `KawaiReminders.xcodeproj`
5. Click **Open**

---

## ✍️ Configuring Code Signing

### Automatic Signing (Recommended)
1. In Xcode, select **KawaiReminders** project in the navigator (left sidebar)
2. Select **KawaiReminders** target under TARGETS
3. Click the **Signing & Capabilities** tab
4. Check **Automatically manage signing**
5. Select your **Team** from the dropdown
   - Personal Team: "Your Name (Personal Team)"
   - Organization: Your organization name
6. Xcode will automatically generate a bundle identifier
   - Example: `com.yourname.KawaiReminders`

### Manual Signing (Advanced)
1. Uncheck **Automatically manage signing**
2. Select your **Provisioning Profile**
3. Select your **Signing Certificate**
4. Enter a unique **Bundle Identifier**

---

## 🖥️ Running on Simulator

### Quick Start
1. In the top toolbar, click the **device selector** (next to the Run button)
2. Choose any iOS 26 simulator:
   - **iPhone 15 Pro** (recommended)
   - **iPhone 15**
   - **iPad Pro 12.9"**
3. Press **⌘ + R** or click the **Play ▶️** button
4. Wait for the app to build (first build may take 2-3 minutes)
5. The simulator will launch automatically
6. Kawai Reminders will open

### Simulator Tips
- **Rotate**: ⌘ + Left/Right Arrow
- **Home**: ⌘ + Shift + H
- **Screenshot**: ⌘ + S (saves to Desktop)
- **Reset**: Device → Erase All Content and Settings

---

## 📱 Running on Physical Device

### Prerequisites
- Apple ID signed into Xcode (see Step 3 above)
- iPhone/iPad with iOS 26 installed
- USB cable (or Wi-Fi sync enabled)

### Steps
1. **Connect your device** to your Mac via USB
2. **Trust your Mac** on the device when prompted
3. In Xcode, select your device from the device selector
   - It will appear by name (e.g., "Alex's iPhone")
4. Press **⌘ + R** to build and run
5. If you see **"Untrusted Developer"** error on device:
   - Open **Settings** on your iPhone
   - Go to **General → VPN & Device Management**
   - Tap your **Apple ID** or developer certificate
   - Tap **Trust**
   - Return to home screen and launch the app

### Wi-Fi Deployment (Optional)
1. Connect device via USB first
2. In Xcode, go to **Window → Devices and Simulators**
3. Select your device
4. Check **Connect via network**
5. Disconnect USB cable
6. Device will remain available for deployment

---

## 🤖 Enabling Apple Intelligence

### On Simulator
Apple Intelligence is automatically available in iOS 26 simulators.

### On Physical Device
1. Open **Settings** app
2. Scroll to **Apple Intelligence & Siri**
3. Toggle **Apple Intelligence** ON
4. Agree to terms and conditions
5. Wait for on-device models to download (requires Wi-Fi)
6. Return to Kawai Reminders

### Granting Permissions
When you first use AI features:
1. App will request **Apple Intelligence** permission
2. Tap **Allow** or **Continue**
3. AI suggestions will start appearing immediately

### Verifying AI Features
To test if Apple Intelligence is working:
1. Open Kawai Reminders
2. Tap the **+ button** to add a reminder
3. Look for **"Sugerencias de Apple Intelligence"** section
4. If you see suggestions, AI is working! 🎉

---

## 🐛 Troubleshooting

### Build Errors

#### Error: "No such module 'SwiftData'"
**Solution**: Update to iOS 26 SDK
```
Xcode → Settings → Platforms → iOS 26.0 → Get
```

#### Error: "Code signing required"
**Solution**: 
1. Select project in navigator
2. Signing & Capabilities tab
3. Check "Automatically manage signing"
4. Select your Team

#### Error: "Bundle identifier already in use"
**Solution**: Change the bundle identifier
1. Project settings → General
2. Change **Bundle Identifier** to something unique
3. Example: `com.yourname.KawaiReminders123`

### Runtime Errors

#### App Crashes on Launch
**Solution**: 
1. Clean build folder: ⌘ + Shift + K
2. Delete derived data: Xcode → Settings → Locations → Derived Data → Delete
3. Rebuild: ⌘ + B
4. Run: ⌘ + R

#### Data Not Saving
**Solution**: Reset the app
- **Simulator**: Device → Erase All Content and Settings
- **Device**: Delete app and reinstall

#### Icons Not Showing
**Solution**: Some SF Symbols require iOS 26
- Update to iOS 26 beta
- Or use fallback icons (edit `ReminderIcon` enum)

### Apple Intelligence Issues

#### No AI Suggestions
**Checklist**:
- [ ] iOS 26+ installed
- [ ] Apple Intelligence enabled in Settings
- [ ] App has permission
- [ ] Device is connected to internet (first time only)
- [ ] Wait 30 seconds for models to load

#### Suggestions in Wrong Language
**Solution**:
1. Settings → General → Language & Region
2. Set **iPhone Language** to **Spanish** (for Spanish)
3. Or edit `AppleIntelligenceService.swift` templates

### Device Not Appearing in Xcode

#### Solution 1: Restart Connection
1. Unplug device
2. Quit Xcode
3. Restart device
4. Restart Mac
5. Plug in device
6. Open Xcode

#### Solution 2: Reset Location & Privacy
1. Settings → General → Transfer or Reset iPhone
2. Reset → Reset Location & Privacy
3. Reconnect to Mac
4. Trust computer again

---

## 🎓 Learning Resources

### SwiftUI
- [Apple SwiftUI Documentation](https://developer.apple.com/documentation/swiftui)
- [SwiftUI Tutorials](https://developer.apple.com/tutorials/swiftui)

### SwiftData
- [Apple SwiftData Documentation](https://developer.apple.com/documentation/swiftdata)
- [Building Apps with SwiftData](https://developer.apple.com/videos)

### Apple Intelligence
- [Apple Intelligence Overview](https://developer.apple.com/apple-intelligence)
- [Foundation Models Documentation](https://developer.apple.com/documentation)

---

## 📞 Need Help?

### Common Questions

**Q: Can I use this on iOS 25 or earlier?**  
A: No, the app requires iOS 26 for Liquid Glass effects and Apple Intelligence APIs.

**Q: Do I need a paid Apple Developer account?**  
A: No! A free Apple ID is sufficient for personal device testing. Paid account is only needed for App Store distribution.

**Q: Why is my first build so slow?**  
A: Xcode needs to index files and compile dependencies. First build takes 2-5 minutes; subsequent builds are much faster.

**Q: Can I customize the kawaii characters?**  
A: Yes! Edit `KawaiiHeader.swift` and replace the emoji with your own characters or SF Symbols.

**Q: How do I change the color scheme?**  
A: Edit the gradient colors in `ContentView.swift` (lines defining background gradient).

---

## ✅ Setup Complete!

You should now have:
- ✅ Xcode installed and configured
- ✅ Project opened successfully
- ✅ App running on simulator or device
- ✅ Apple Intelligence enabled and working
- ✅ Full understanding of the codebase

**Enjoy building with Kawai Reminders!** 🎀✨

---

*Last updated: 2026-02-27*
