# HabitRewarder

Offline-first, cross-platform Android & iOS habit reward tracker built with **Flutter**, **Riverpod**, **Drift (SQLite)**, **json_serializable**, and **GoRouter**.

## Core Capabilities
- **Good Habits**: Custom rational conversion ratios (e.g. `60m` Good Habit = `20m` Reward Credit) with curated cross-platform `iconKey` and ARGB `colorValue`.
- **Reward Habits**: Separate list of reward activities with optional `costMultiplier` (defaults to `1.0`).
- **Reward Balance Engine**: Internal integer-second precision (`(logged_seconds * ratio).round()`). Allows negative balances (overdraft) with a red warning card when `< 0` and a green card when positive.
- **Dual Logging Modes**: Both **Live Timer** (persisted via UTC timestamps in SQLite so elapsed time survives restarts) and **Manual Duration** entry.
- **Transaction Ledger**: Auditable earn/spend ledger with snapshots, filters, and non-destructive Undo (`isUndone` + `undoneAt`).
- **Cross-Platform JSON Backup & Restore**: Versioned `BackupPayload(schemaVersion, exportedAt, goodHabits, rewardHabits, transactions)` validated before atomic `Replace All` restore.

## Setup & Code Generation

Because Flutter/Dart platform scaffolding (`android/`, `ios/`) and `.g.dart` generated files are produced by Flutter tooling, run:

```bash
# 1. Generate Android & iOS platform runners (preserves lib/, test/, pubspec.yaml)
flutter create . --platforms=android,ios

# 2. Fetch packages
flutter pub get

# 3. Generate Drift DAOs/database & json_serializable models
dart run build_runner build --delete-conflicting-outputs

# 4. Analyze and run tests
flutter analyze
flutter test
```
