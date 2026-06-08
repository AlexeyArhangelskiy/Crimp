# Research: Fingerboard Training App — MVP

**Branch**: `002-fingerboard-timer` | **Date**: 2026-06-07
**Plan**: [plan.md](plan.md)

## Decision 1 — Cross-Platform Framework

**Decision**: Flutter (Dart 3.x)

**Rationale**:
- Background timer accuracy requirement (±200 ms) is best met by Dart isolates + a foreground service; React Native's async JS bridge introduces unpredictable latency.
- Audio-over-silent is a first-class use case on Flutter via direct `AVAudioSession` (iOS) and `AudioManager` (Android) platform channels; Expo does not abstract this reliably without ejection.
- `fake_async` in the Flutter test framework allows deterministic time-advancement in unit tests, making the ±200 ms accuracy requirement directly testable without real-time waits.
- Haptics + audio timing synchronisation is simpler in Flutter's single-threaded main isolate paired with a foreground service.

**Alternatives considered**:
- React Native / Expo: ruled out — background execution and audio-over-silent require ejection, adding native module complexity that erodes the cross-platform advantage.
- Native Swift + Kotlin: ruled out — doubles implementation surface with no user-facing benefit for an MVP of this scope.

---

## Decision 2 — Background Timer & Lock Screen

**Decision**: `flutter_background_service` (foreground service on Android) + iOS Background Modes (audio stream keeps app alive); `audio_session` package for interruption handling on both platforms.

**Rationale**:
- A foreground service with a persistent notification is the only Android mechanism that survives background reliably without OS kill.
- On iOS, routing audio through the media stream (not notifications) and enabling the Audio background mode keeps the timer alive; `ActivityKit` Live Activities (iOS 16.2+) display phase + time on the lock screen and Dynamic Island.
- `audio_session` handles `AVAudioSession` interruption notifications (iOS) and `AudioFocusRequest` (Android) with a single Dart API, covering the auto-pause-on-call requirement.

**Alternatives considered**:
- `workmanager` (periodic background fetch): ruled out — 15-minute minimum interval is not suitable for a sub-60-second hang-rest cycle.
- `android_alarm_manager_plus`: supplementary option for exact-alarm scheduling but insufficient on its own for a live countdown UI.

---

## Decision 3 — Audio Over Silent Mode

**Decision**: Play audio through the media/playback stream (not ringtone or notification streams); configure `AVAudioSession` category to `.playback` on iOS.

**Rationale**:
- iOS silent switch suppresses ringtone and notification audio streams but not the playback stream. The ringer mode requirement (AC-02-7) is satisfied by routing through playback.
- Android `AudioManager.STREAM_MUSIC` likewise plays through media volume, unaffected by the ringer toggle.
- `just_audio` manages stream routing on both platforms and supports low-latency audio assets from the app bundle.

**Alternatives considered**:
- System sound APIs (`SystemSound`, `AudioServicesPlaySystemSound`): ruled out — silenced by iOS silent switch.
- Notification audio: ruled out — subject to Do Not Disturb and silent mode on both platforms.

---

## Decision 4 — Local Persistence

**Decision**: Hive (key-value embedded store, no native dependencies)

**Rationale**:
- Preset data is simple (a small list of value objects); a relational schema is unnecessary overhead.
- Hive is pure Dart with no native compilation step, simplifying CI and reducing binary size.
- Survives app termination and device restart (written to device file system); satisfies FR-024.

**Alternatives considered**:
- `drift` (SQLite ORM): ruled out for MVP — over-engineered for a flat list of presets; revisit if workout history is added post-MVP.
- `shared_preferences`: ruled out — not designed for structured object collections.

---

## Decision 5 — State Management

**Decision**: Riverpod (code-generation variant) for app-wide state; `StateNotifier` for `SessionState` countdown.

**Rationale**:
- `TimerService` must expose a stream of `SessionState` ticks to the `TimerScreen`; Riverpod `StreamProvider` maps cleanly onto this.
- Riverpod's compile-time safety aligns with the Code Quality principle (static analysis gate).
- No global mutable singletons; all state is scoped and testable in isolation.

**Alternatives considered**:
- `bloc`: viable but more boilerplate than necessary for 3 screens.
- `setState` / `InheritedWidget`: too low-level for cross-screen timer state that persists through navigation.

---

## All NEEDS CLARIFICATION Resolved

| Item | Resolution |
|------|-----------|
| Framework | Flutter / Dart 3.x |
| Background execution | `flutter_background_service` + iOS Audio background mode |
| Audio over silent | `just_audio` via playback stream; `AVAudioSession.playback` on iOS |
| Lock screen display | iOS Live Activities (`ActivityKit`); Android foreground service notification |
| Local storage | Hive |
| State management | Riverpod |
| Auto-pause on call | `audio_session` interruption listener |
