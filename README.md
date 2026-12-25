<div align="center">

# ✨ PulsePath GenUI

**Generative UI Travel & Fitness Dashboard built with Flutter**

Instead of plain text or Markdown chat bubbles, PulsePath turns natural-language prompts into **structured JSON payloads** that render **native, interactive Flutter widgets** — live workout timers, expandable day itineraries, packing checklists, and budget/stat cards.

<p>
  <img src="https://img.shields.io/badge/Flutter-3.50-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter 3.50" />
  <img src="https://img.shields.io/badge/Dart-3.14-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart 3.14" />
  <img src="https://img.shields.io/badge/Riverpod-3.5-00B0FF?style=for-the-badge&logo=dart&logoColor=white" alt="Riverpod 3.5" />
  <img src="https://img.shields.io/badge/Material_3-Adaptive-0D9488?style=for-the-badge" alt="Material 3" />
  <img src="https://img.shields.io/badge/Mode-Zero_API_Key_Demo-10B981?style=for-the-badge" alt="Zero API Key Demo" />
</p>

</div>

---

## 🚀 Overview

**PulsePath GenUI** is a production-grade MVP demonstrating how to build **AI-driven Generative UI** in Flutter with strict type safety and clean separation of concerns.

- Works **out of the box** with zero API keys using a deterministic local `MockGenUiService`.
- Exercises the **exact same JSON contract** (`GenUiLayoutResponse.fromJson`) that a real LLM would return.
- Swap in **Gemini**, **Firebase AI Logic**, or **OpenAI** by implementing a single `GenUiRepository` interface.

---

## ✨ Features

| Category | Capability |
| :--- | :--- |
| **🧠 Natural-Language Prompt Bar** | Floating Material 3 prompt bar pinned at the bottom with 6 quick-tap suggestion chips (*3-day Pokhara trip*, *20-min bodyweight workout*, *5-day Tokyo (\$1200)*, *30-min upper body*, *Bali + morning workouts*, *15-min yoga mobility*). |
| **🔀 Dynamic Prompt Analyzer & Remix** | Parses intent (`travel`, `trek`, `workout`, `yogaMobility`, `running`, or `hybrid`), days, minutes, budget + currency (`$`, `€`, `£`, `₹`, `NPR`), equipment, difficulty, vibe, and group type — plus a **Remix** button that generates fresh variations (`Remix #1`, `Remix #2`, …). |
| **🧬 Hybrid Travel + Fitness Layouts** | Mixed prompts like *"4-day Bali trip with 15-min morning workouts"* dynamically emit both a multi-day `DayAccordionWidget` and a live `WorkoutTimerWidget`. |
| **🧾 Live JSON Payload Inspector** | Tap the `{ }` button in the active plan bar to inspect the exact formatted JSON payload driving the rendered native widgets. |
| **🧩 Dynamic Native Widgets** | Polymorphic `GenUiBlock` sealed class rendered into real interactive Flutter components via an exhaustive switch dispatcher (`GenUiRenderer`). |
| **⏱️ Live Workout Timer** | Interactive countdown timer (`Start` / `Pause` / `Reset`) with circular progress indicator and per-exercise completion checkboxes. |
| **🗺️ Expandable Itineraries** | Multi-day `ExpansionTile` accordions with timed stops, icons, travel notes, and done checkboxes with per-day completion counts. |
| **✅ Interactive Checklists** | Packing & setup checklists with category badges and a live progress bar (`2 / 6 completed`). |
| **📊 Budget & Metrics Cards** | Clean metric breakdowns with summary headers, captions, and normalized progress bars. |
| **🛡️ Graceful Fallbacks** | Unknown AI widget `type` values render a clean `UnknownBlockCard` instead of crashing the app. |
| **🎨 Adaptive Light & Dark Mode** | Material 3 theme seeded with teal (`#0D9488`), instant light/dark toggle in the app bar. |
| **✨ Smooth Motion & Shimmer** | Staggered fade + slide entrance animations (`flutter_animate`) and skeleton shimmer loading state with animated generation stage copy. |
| **📌 Recent & Pinned Plans** | In-memory history with a **Recent Plans** bottom sheet, plan count badge, and pin-to-top sorting. |

---

## 🏗️ Architecture

The project follows **Clean Architecture** with **feature-first** organization:

```mermaid
flowchart LR
    UI["Dashboard Screen\n(Prompt Bar, Remix & Chips)"] --> State["Riverpod Notifier\n(genUiDashboardProvider)"]
    State --> Repo["GenUiRepository\n(Abstract Interface)"]
    Repo --> Mock["MockGenUiService\n+ ParsedPrompt Engine"]
    Repo -.-> Remote["RemoteGenUiService\n(Gemini / OpenAI Stub)"]
    Mock --> Parser["GenUiLayoutResponse.fromJson\n& Sealed GenUiBlock"]
    Parser --> Renderer["GenUiRenderer\n(Exhaustive Switch)"]
    Renderer --> W1["HeaderCardWidget"]
    Renderer --> W2["DayAccordionWidget"]
    Renderer --> W3["WorkoutTimerWidget"]
    Renderer --> W4["ChecklistCardWidget"]
    Renderer --> W5["BudgetOrStatCardWidget"]
    Renderer --> W6["UnknownBlockCard"]
```

### Layer Responsibilities

- **`core/`** — Shared theme (Material 3 light/dark), app constants & suggestion chips, typed exceptions, and defensive JSON parsing helpers.
- **`features/gen_ui/domain/`** — Pure immutable models (`GenUiLayoutResponse`, sealed `GenUiBlock` hierarchy) and the `GenUiRepository` contract. Zero UI or network dependencies.
- **`features/gen_ui/data/`** — Concrete repository implementations:
  - `ParsedPrompt` (`prompt_analyzer.dart`): Extracts intent, duration (days/minutes), budget + currency, destination/subject, equipment, difficulty, pace, vibe, and group type from free-form text.
  - `MockGenUiService`: Procedurally builds varied Travel, Trek, Workout, Yoga/Mobility, Running, and Hybrid JSON payloads (with curated stops for Pokhara, Tokyo, Bali, Goa, and Paris plus dynamic builders for any city) and decodes them through the real parser.
  - `RemoteGenUiService`: Ready-to-wire stub including the full `systemPromptTemplate` schema contract.
- **`features/gen_ui/presentation/`** — Riverpod state (`Notifier` / `NotifierProvider`), `GenUiRenderer` dispatcher, native interactive cards, shimmer skeleton, bottom sheet, and the main dashboard screen.

---

## 🧩 Dynamic Widget Schema (JSON Contract)

Every AI response conforms to `GenUiLayoutResponse` containing a list of polymorphic `blocks`. Each block is dispatched on its `type` field:

| `type` | Widget Class | Purpose |
| :--- | :--- | :--- |
| `header_card` | `HeaderCardWidget` | Hero title, subtitle, category badge (e.g., `Travel • 3 Days`), and quick-stat chips. |
| `day_accordion` | `DayAccordionWidget` | Collapsible daily itinerary with timed stops, icons, notes, and completion checkboxes. |
| `workout_timer` | `WorkoutTimerWidget` | Live countdown timer (`Start` / `Pause` / `Reset`) + checkable exercise circuit list. |
| `checklist_card` | `ChecklistCardWidget` | Packing or equipment checklist with category tags and live completion progress bar. |
| `budget_or_stat_card` | `BudgetOrStatCardWidget` | Cost breakdown or fitness intensity summary with progress bars and captions. |
| *(any unknown type)* | `UnknownBlockCard` | Safe fallback card informing the user about an unsupported block type. |

<details>
<summary><b>📄 Example JSON Payload (truncated)</b></summary>

```json
{
  "id": "plan_001",
  "prompt": "3-day weekend trip to Pokhara",
  "title": "3-Day Pokhara Weekend Escape",
  "domain_tag": "Travel",
  "created_at": "2026-12-25T16:40:00Z",
  "blocks": [
    {
      "id": "plan_001_header",
      "type": "header_card",
      "title": "Pokhara Lakeside & Sarangkot",
      "subtitle": "Sunrise Annapurna views, Phewa Lake paddling, and café hopping.",
      "badge": "Travel • 3 Days",
      "stats": [
        { "label": "Budget", "value": "$240 est.", "icon": "wallet" },
        { "label": "Pace", "value": "Balanced", "icon": "speed" }
      ]
    },
    {
      "id": "plan_001_packing",
      "type": "checklist_card",
      "title": "Smart Packing Checklist",
      "subtitle": "Light essentials for lake breezes & sunrise chill",
      "items": [
        { "id": "pk_1", "label": "Lightweight windbreaker", "category": "Clothing", "is_checked": true },
        { "id": "pk_2", "label": "Portable power bank", "category": "Tech", "is_checked": false }
      ]
    }
  ]
}
```

</details>

---

## 📁 Project Structure

```text
fitness_app/
├── lib/
│   ├── main.dart                                   # ProviderScope & MaterialApp entry point
│   ├── core/
│   │   ├── constants/
│   │   │   └── app_constants.dart                  # App metadata & suggestion chip presets
│   │   ├── errors/
│   │   │   └── gen_ui_exception.dart               # Typed GenUI exceptions
│   │   ├── theme/
│   │   │   └── app_theme.dart                      # Material 3 adaptive light/dark themes
│   │   └── utils/
│   │       └── json_parser_helpers.dart            # Defensive JSON parsing utilities
│   └── features/
│       └── gen_ui/
│           ├── data/
│           │   ├── mock_gen_ui_service.dart        # Procedural dynamic JSON generator & Remix engine
│           │   ├── prompt_analyzer.dart            # Natural-language intent & parameter parser
│           │   └── remote_gen_ui_service.dart      # LLM stub + system prompt template
│           ├── domain/
│           │   ├── models/
│           │   │   ├── gen_ui_block.dart           # Sealed GenUiBlock & 5 subtypes + fallback
│           │   │   └── gen_ui_layout_response.dart # Root immutable layout response model
│           │   └── repositories/
│           │       └── gen_ui_repository.dart      # Abstract repository interface
│           └── presentation/
│               ├── providers/
│               │   └── gen_ui_providers.dart       # Riverpod providers & dashboard notifier
│               ├── screens/
│               │   └── gen_ui_dashboard_screen.dart # Main dashboard, prompt dock & welcome UI
│               └── widgets/
│                   ├── budget_or_stat_card_widget.dart
│                   ├── checklist_card_widget.dart
│                   ├── dashboard_shimmer_skeleton.dart
│                   ├── day_accordion_widget.dart
│                   ├── gen_ui_renderer.dart        # Exhaustive switch renderer + animations
│                   ├── header_card_widget.dart
│                   ├── icon_mapper.dart            # JSON icon token -> Material IconData
│                   ├── recent_plans_sheet.dart     # Saved & pinned plans bottom sheet
│                   ├── unknown_block_card.dart     # Graceful unsupported-block fallback
│                   └── workout_timer_widget.dart   # Live countdown timer + exercises
├── test/
│   └── widget_test.dart                            # JSON contract, dynamic parsing, hybrid, Remix & UI tests
└── pubspec.yaml
```

---

## 🛠️ Tech Stack

- **Flutter** `3.50.0` (Channel stable) / **Dart** `3.14.0`
- **State Management:** [`flutter_riverpod`](https://pub.dev/packages/flutter_riverpod) `^3.5.0`
- **Animations & Shimmer:** [`flutter_animate`](https://pub.dev/packages/flutter_animate) `^4.5.2`
- **UI System:** Material 3 (`material_ui`) + Material Icons

---

## ⚡ Getting Started

### Prerequisites
- Flutter SDK `>=3.50.0` (Dart `>=3.14.0`)
- An iOS Simulator, Android Emulator, Chrome, or desktop target

### Run Locally

```bash
# 1. Install dependencies
flutter pub get

# 2. Launch the app (runs immediately in Demo Mode)
flutter run

# 3. Static analysis
flutter analyze

# 4. Run unit & widget tests
flutter test
```

---

## 🔌 Connecting a Live LLM

To switch from local `MockGenUiService` to **Gemini**, **Firebase AI Logic**, or **OpenAI**:

1. Implement the API call inside `RemoteGenUiService.generateLayout()` in [`lib/features/gen_ui/data/remote_gen_ui_service.dart`](lib/features/gen_ui/data/remote_gen_ui_service.dart) using the built-in `systemPromptTemplate`.
2. Override `genUiRepositoryProvider` in [`lib/features/gen_ui/presentation/providers/gen_ui_providers.dart`](lib/features/gen_ui/presentation/providers/gen_ui_providers.dart):

```dart
final genUiRepositoryProvider = Provider<GenUiRepository>((ref) {
  return const RemoteGenUiService(apiKey: String.fromEnvironment('LLM_API_KEY'));
});
```

---

<div align="center">
  Built with Flutter • Clean Architecture • Generative UI
</div>
