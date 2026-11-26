# HabitRewarder

An offline-first, cross-platform (Android & iOS) habit and reward balance tracker built with **Flutter**, **Riverpod**, **Drift (SQLite)**, **json_serializable**, and **GoRouter**.

Earn reward time by completing good habits, spend it on your favorite rewards, and track every minute in an auditable transaction ledger.

---

## Core Features

- **Good Habits**: Define positive habits with custom rational conversion ratios (e.g. `60m` of a Good Habit = `20m` of Reward Credit), plus a curated cross-platform `iconKey` and ARGB `colorValue`.
- **Reward Habits**: Maintain a separate list of reward activities with an optional `costMultiplier` (defaults to `1.0`).
- **Reward Balance Engine**: Calculates balances with internal integer-second precision (`(logged_seconds * ratio).round()`). Supports negative balances (overdraft) with a red warning card when `< 0` and a green card when positive.
- **Dual Logging Modes**:
  - **Live Timer**: Persisted via UTC timestamps in SQLite so elapsed time survives app restarts.
  - **Manual Duration**: Log completed sessions or reward time directly.
- **Transaction Ledger**: Auditable earn/spend history with snapshots, filters, transaction detail sheets, and non-destructive Undo (`isUndone` + `undoneAt`).
- **Cross-Platform JSON Backup & Restore**: Exports a versioned `BackupPayload` (`schemaVersion`, `exportedAt`, `goodHabits`, `rewardHabits`, `transactions`), validates imports with a restore preview, and performs an atomic `Replace All` restore.

---

## Tech Stack

| Layer | Libraries |
| --- | --- |
| **Framework & Language** | Flutter, Dart (`>=3.5.0 <4.0.0`) |
| **State Management** | `flutter_riverpod` |
| **Navigation** | `go_router` |
| **Local Database** | `drift`, `drift_flutter`, `sqlite3_flutter_libs` |
| **Serialization** | `json_annotation`, `json_serializable` |
| **Utilities** | `equatable`, `uuid`, `path_provider`, `file_picker` |
| **Codegen & Linting** | `build_runner`, `drift_dev`, `flutter_lints` |

---

## Project Structure

```text
lib/
├── main.dart                  # App entry point
├── app/                       # App shell, GoRouter configuration, theme & icons
├── core/                      # Errors, formatters, JSON converters, shared widgets
├── data/                      # Drift database, tables, DAOs, mappers, repositories, file service
├── domain/                    # Domain models, repository interfaces, balance engine, backup validator
├── features/
│   ├── dashboard/             # Balance card, active timer banner, quick habit logging
│   ├── habits/                # Good & reward habit lists and creation/edit forms
│   ├── ledger/                # Filterable transaction history and detail sheets
│   └── settings/              # Backup export/import and restore preview
└── state/                     # Riverpod providers for DB, habits, timers, balance, ledger, backup

test/
├── data/                      # Drift repository integration tests
├── domain/                    # Balance engine & backup serialization unit tests
└── state/                     # Riverpod state flow tests
```

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (with Dart `>=3.5.0 <4.0.0`)
- Android Studio / Xcode for Android & iOS builds

### Setup & Run

```bash
# 1. Fetch dependencies
flutter pub get

# 2. Run the app on a connected device or emulator
flutter run
```

### Code Generation

Generated `.g.dart` files for Drift and `json_serializable` are checked into the repository. If you modify any database tables, DAOs, or `@JsonSerializable` models, regenerate them with:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### Analyze & Test

```bash
# Static analysis
flutter analyze

# Run unit, repository, and state tests
flutter test
```

### Building an Android APK

```bash
# Universal release APK
flutter build apk --release

# Or smaller per-ABI APKs
flutter build apk --split-per-abi
```

The generated APK(s) will be in `build/app/outputs/flutter-apk/`.
