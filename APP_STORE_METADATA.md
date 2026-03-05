# Kawaii Reminders - App Store Metadata

## App Information

- **Bundle ID**: com.alexmitre.kawaireminders
- **Bundle ID Record ID**: Y8P2JF952V
- **Platform**: iOS 26+
- **Category**: Productivity
- **Secondary Category**: Utilities
- **Version**: 1.0
- **Build**: 1
- **Primary Locale**: en-US

---

## Metadata (English - en-US)

**Name (30 chars max):**
Kawaii Reminders

**Subtitle (30 chars max):**
AI Task Manager with Sakura

**Description (4000 chars max):**
Meet Kawaii Reminders — the most adorable and intelligent task manager for iOS 26.

Powered by Apple Intelligence running entirely on your device, Kawaii Reminders brings you Sakura: a kawaii AI assistant who knows your schedule, motivates you to get things done, and makes productivity genuinely fun.

KEY FEATURES:

Smart AI Chat with Sakura
Chat with Sakura, your on-device AI companion powered by Apple Foundation Models. Ask about your pending tasks, get productivity tips, or just have a conversation — all 100% private, no internet required.

Natural Language Reminders
Type your reminders naturally in English, Spanish, or French. Our AI automatically detects priority (urgent, high, normal) and suggests the perfect icon for each task.

Beautiful Liquid Glass Design
Built natively for iOS 26 with Liquid Glass aesthetics. Every animation, transition, and interaction feels fluid and delightful.

Smart Notifications
Never miss a deadline. Set precise notification times for each reminder and get alerted exactly when you need it.

Organized Dashboard
Your reminders are automatically prioritized by urgency. Collapse or expand sections, track today's tasks in the Calendar view, and monitor your progress in Stats.

Trilingual Support
Switch between English, Spanish, and French instantly — the entire app adapts in real time.

Complete Privacy
All AI processing happens on-device via Apple Foundation Models. Your reminders and conversations never leave your iPhone.

Accessibility First
Full VoiceOver support, Dynamic Type compatibility, and high-contrast friendly design ensure everyone can use Kawaii Reminders.

DESIGNED FOR iOS 26
Kawaii Reminders is built exclusively for iOS 26, taking full advantage of the new Liquid Glass visual system, Apple Foundation Models for on-device AI, and SwiftData for persistent local storage.

**Keywords (100 chars max):**
reminders,tasks,kawaii,AI,productivity,sakura,organizer,to-do,apple intelligence,cute

**Support URL:**
https://github.com/mitre88/kawaii-reminders

**Marketing URL (optional):**
https://kawaii-reminders.vercel.app

---

## Metadata (Spanish - es-MX)

**Name:**
Kawaii Reminders

**Subtitle:**
Gestor de tareas con IA Sakura

**Description:**
Conoce Kawaii Reminders: el gestor de tareas mas adorable e inteligente para iOS 26.

Impulsado por Apple Intelligence que funciona completamente en tu dispositivo, Kawaii Reminders te presenta a Sakura: una asistente kawaii con IA que conoce tu agenda, te motiva a completar tus tareas y hace la productividad genuinamente divertida.

CARACTERISTICAS PRINCIPALES:

Chat IA con Sakura
Chatea con Sakura, tu companion de IA en dispositivo impulsado por Apple Foundation Models. Pregunta sobre tus tareas pendientes, recibe consejos de productividad o simplemente conversa — todo 100% privado, sin internet.

Recordatorios en Lenguaje Natural
Escribe tus recordatorios de forma natural en español, ingles o frances. Nuestra IA detecta automaticamente la prioridad y sugiere el icono perfecto.

Diseno Liquid Glass
Construido nativamente para iOS 26 con la estetica Liquid Glass. Cada animacion e interaccion se siente fluida y deliciosa.

Notificaciones Inteligentes
Nunca pierdas un plazo. Configura tiempos de notificacion precisos y recibe alertas exactamente cuando las necesitas.

Panel Organizado
Tus recordatorios se priorizan automaticamente por urgencia. Ve las tareas de hoy en la vista Agenda y monitorea tu progreso en Estadisticas.

Soporte Trilingue
Cambia entre español, ingles y frances al instante — toda la app se adapta en tiempo real.

Privacidad Total
Todo el procesamiento de IA ocurre en dispositivo via Apple Foundation Models. Tus recordatorios y conversaciones nunca salen de tu iPhone.

---

## What's New (Version 1.0)

Initial release of Kawaii Reminders — your kawaii AI-powered task manager.

- On-device AI chat with Sakura (Apple Foundation Models)
- Natural language reminder creation with auto-priority detection
- iOS 26 Liquid Glass design
- Smart notifications with custom scheduling
- Trilingual support: English, Spanish, French
- Full VoiceOver and Dynamic Type accessibility support

---

## App Review Information

**Demo Notes:**
Kawaii Reminders uses Apple Foundation Models for on-device AI chat. The AI chat feature requires a device with Apple Intelligence (iPhone 15 Pro or later with iOS 26). On simulator or older devices, the chat section shows "AI not available" gracefully.

The app does NOT require login or account creation. All data is stored locally.

**Contact:**
- First Name: Alex
- Last Name: Mitre
- Phone: (Available upon request)
- Email: (Available upon request)

---

## Build & Archive Commands

### Clean Build (verify compilation)
```bash
cd "/Users/dr.alexmitre/Desktop/kawai reminders"
xcodebuild clean build \
  -project KawaiReminders.xcodeproj \
  -scheme KawaiReminders \
  -destination "generic/platform=iOS" \
  -configuration Release
```

### Archive
```bash
cd "/Users/dr.alexmitre/Desktop/kawai reminders"
xcodebuild archive \
  -project KawaiReminders.xcodeproj \
  -scheme KawaiReminders \
  -destination "generic/platform=iOS" \
  -archivePath ~/Desktop/KawaiReminders.xcarchive \
  -configuration Release \
  DEVELOPMENT_TEAM="8UTGJ9D5B6"
```

### Export IPA
```bash
xcodebuild -exportArchive \
  -archivePath ~/Desktop/KawaiReminders.xcarchive \
  -exportPath ~/Desktop/KawaiReminders-Export \
  -exportOptionsPlist ExportOptions.plist
```

### Upload via altool
```bash
xcrun altool --upload-app \
  -f ~/Desktop/KawaiReminders-Export/KawaiReminders.ipa \
  --apiKey A7X78RHFU7 \
  --apiIssuer <ISSUER_ID>
```

---

## ASC CLI Commands (Post-Build)

```bash
# List builds for the app (after upload)
asc builds list --app-id <APP_ID>

# Create app localization
asc apps app-store-versions localizations create \
  --app <APP_ID> \
  --locale en-US \
  --name "Kawaii Reminders" \
  --subtitle "AI Task Manager with Sakura"

# Submit for review
asc apps app-store-versions submit --app <APP_ID> --version 1.0
```

---

## ASO Keywords Strategy

**Primary Keywords:**
- kawaii reminders
- AI task manager iOS
- cute to-do list
- Apple Intelligence reminders
- sakura AI assistant

**Long-tail Opportunities:**
- kawaii productivity app
- on-device AI reminders
- iOS 26 liquid glass app
- natural language reminders
- trilingual task manager
