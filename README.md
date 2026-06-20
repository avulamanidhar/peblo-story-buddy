# 📖 Peblo AI Story Buddy & Quiz Component

> An internship assessment project built for **Peblo** — a child-friendly AI story narration and interactive quiz Flutter application.

![Flutter](https://img.shields.io/badge/Flutter-3.x-blue?logo=flutter)
![Riverpod](https://img.shields.io/badge/State-Riverpod-purple)
![Platform](https://img.shields.io/badge/Platform-Android-green?logo=android)
![License](https://img.shields.io/badge/License-MIT-yellow)

---

## 📱 App Demo

| Idle State | Playing State | Quiz State | Success State |
|---|---|---|---|
| 🤖 Robot buddy | 🎙️ Reading aloud | 🧐 Quiz visible | 🥳 Confetti! |

---

## 🏗️ Framework Choice & Reason

**Flutter** was chosen for this project for the following reasons:

| Reason | Detail |
|---|---|
| Single codebase | One codebase targets Android, iOS, and Web |
| Performance | Compiled to native ARM code — smooth on 3GB RAM devices |
| Widget system | Everything is a widget — easy to build child-friendly UI |
| Hot reload | Rapid development and iteration |
| Strong ecosystem | Mature packages for TTS, animations, and state management |

---

## 🧠 State Management — Riverpod

**flutter_riverpod** was chosen over Provider because:
- Compile-safe — no `context` required to read providers
- Automatic disposal of resources
- `FutureProvider` handles async JSON loading with built-in loading/error states
- `StateNotifier` gives a clean, testable state machine

---

## 🔄 State Transition Flow

The entire app is driven by a single state machine:
### State definitions:

| State | UI Behavior |
|---|---|
| `idle` | Show read button, robot emoji 🤖 |
| `loading` | Show spinner, "Preparing..." text |
| `playing` | Show pulsing dot, 🎙️ emoji, disabled button |
| `quizVisible` | Reveal quiz with slide+fade animation |
| `success` | Confetti, 🥳 emoji, success message |
| `error` | Error message, retry + reset buttons |

---

## 📊 Data-Driven Quiz

The quiz is **100% driven by JSON** — no hardcoded UI.

### Quiz JSON (`assets/data/quiz.json`):
```json
{
  "question": "What colour was Pip the Robot's lost gear?",
  "options": ["Red", "Green", "Blue", "Yellow"],
  "answer": "Blue"
}
```

### How it works:
### Future-proof:
To add a 5th option tomorrow, only change `quiz.json`:
```json
{
  "options": ["Red", "Green", "Blue", "Yellow", "Purple"]
}
```
**Zero Dart code changes required.**

---

## 🎙️ Audio Handling

### TTS Engine: `flutter_tts`

| Setting | Value | Reason |
|---|---|---|
| Language | `en-US` | Clear English narration |
| Speech rate | `0.45` | Slower pace — easy for children |
| Pitch | `1.1` | Slightly high — friendly tone |
| Volume | `1.0` | Full volume |

### TTS Event Flow:
### Clean Architecture:
- `TtsService` wraps `flutter_tts` — UI never touches the package directly
- Callbacks are wired by `StoryNotifier` — fully testable
- `dispose()` is called automatically via Riverpod's `ref.onDispose()`

---

## ⚠️ Error Handling

| Scenario | Handling |
|---|---|
| TTS engine fails to start | `onError` callback → ERROR state |
| TTS unavailable on device | Friendly message: "Could not play the story. Please try again!" |
| JSON asset missing | `FutureProvider` error state → "Could not load quiz." |
| User double-taps button | Guard clause in `readStory()` — ignores tap if loading/playing |
| Wrong quiz answer | Shake animation + haptic feedback + "Try Again" message |

### Retry flow:
---

## 💾 Caching Approach

| Data | Cache Strategy |
|---|---|
| Quiz JSON | `FutureProvider` — loaded once, cached for app lifetime |
| TTS Engine | `Provider` — single instance, reused across sessions |
| App State | In-memory via `StateNotifier` — no persistence needed |
| Images/Assets | Flutter's built-in asset bundle — loaded at startup |

No external caching library is needed. Riverpod's provider system handles all caching automatically.

---

## ⚡ Performance Optimizations

### 1. Minimal Rebuilds
- `ConsumerStatefulWidget` used only where `AnimationController` is needed
- `ref.watch` used only on providers that drive UI
- `ref.read` used inside callbacks — does not rebuild on change

### 2. Const Constructors
```dart
// Every static widget uses const — compiled at build time
const Text('Story Time', style: AppTextStyles.heading)
const SizedBox(height: 16)
const EdgeInsets.all(24)
```

### 3. Extracted Widgets
- `_PulsingDot` — extracted so only the dot rebuilds, not the entire card
- `_OptionButton` — extracted so color changes don't rebuild the whole quiz
- `BuddyWidget` — isolated animation controller

### 4. Lightweight Animations
- Only `Transform.translate` used for bounce — GPU-accelerated
- `AnimatedContainer` for color transitions — no explicit controller needed
- Confetti capped at **30 particles** — safe for 3GB RAM devices

### 5. Asset Loading
- JSON loaded via `rootBundle` — synchronous after first load
- `FutureProvider` ensures JSON is never loaded twice

### 6. Animation Controllers Disposed
```dart
@override
void dispose() {
  _bounceController.dispose(); // Prevents memory leaks
  _shakeController.dispose();
  _confettiController.dispose();
  super.dispose();
}
```

---

## 🔍 Flutter DevTools Profiling Guide

To profile this app:

```bash
# Run in profile mode
flutter run --profile

# Open DevTools in browser
flutter pub global activate devtools
flutter pub global run devtools
```

### What to check:
| Tool | What to look for |
|---|---|
| **Performance overlay** | Green bars = 60fps. Red = jank |
| **Widget rebuild tracker** | Should show minimal rebuilds on state change |
| **Memory tab** | Confirm no memory leaks after multiple play cycles |
| **CPU profiler** | Check animation frame times stay under 16ms |

---

## 📁 Project Structure
---

## 📦 Dependencies

```yaml
flutter_riverpod: ^2.5.1   # State management
flutter_tts: ^4.0.2        # Text-to-speech narration
confetti: ^0.7.0            # Celebration animation
```

---

## 🚀 Build & Run Instructions

### Prerequisites
- Flutter SDK 3.x
- Android SDK
- Physical Android device or emulator (3GB+ RAM)

### Run in debug mode
```bash
flutter pub get
flutter run
```

### Build release APK
```bash
flutter build apk --release
```

APK location:
### Build debug APK
```bash
flutter build apk --debug
```

---

## 🤖 AI Assistance Disclosure

This project was developed with the assistance of AI-powered development tools for architecture guidance, debugging support, documentation, code review, and Flutter best practices.

AI assistance was used to:

* Review application architecture and folder structure
* Suggest state management and performance optimizations
* Assist in debugging build and configuration issues
* Generate documentation and README structure
* Provide implementation guidance for Flutter components

All code was reviewed, tested, understood, and verified by the developer before submission. Final implementation decisions, testing, validation, and project submission were performed by the developer.


## 👨‍💻 Developer

## 👨‍💻 Developer

**Name:** Avula Manidhar

**Degree:** Bachelor of Technology (B.Tech)

**Department:** Artificial Intelligence and Data Science (AI & DS)

**Institution:** Saveetha Engineering College

**Project:** Peblo AI Story Buddy & Quiz Component

**Assessment Type:** Flutter Internship Assessment

**Developer Role:** Flutter Developer


---

*Built with ❤️ using Flutter*
Built with ❤️ using Flutter

Developed by Avula Manidhar
B.Tech – Artificial Intelligence and Data Science (AI & DS)
Saveetha Engineering College
