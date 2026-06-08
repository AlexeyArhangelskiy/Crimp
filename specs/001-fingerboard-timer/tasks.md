---
description: "Task list for Fingerboard Training App — MVP"
---

# Tasks: Fingerboard Training App — MVP

**Input**: Design documents from `specs/001-fingerboard-timer/`

**Prerequisites**: plan.md ✅ · spec.md ✅ · research.md ✅ · data-model.md ✅ · contracts/screens.md ✅

**Tests**: Included — constitution mandates TDD (Test-First is NON-NEGOTIABLE).

**Organization**: Tasks grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story?] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (US1 = Configure & Run, US2 = Presets)
- Paths relative to repository root (single Flutter project)

---

## Phase 1: Setup

**Purpose**: Flutter project scaffolding and CI baseline.

- [x] T001 Create Flutter project at repository root with package name `com.crimp.fingerboard`
- [x] T002 Configure `pubspec.yaml` with all dependencies: `just_audio`, `audio_session`, `flutter_background_service`, `vibration`, `hive`, `hive_flutter`, `riverpod`, `flutter_riverpod`, `uuid`; dev deps: `hive_generator`, `build_runner`, `fake_async`, `flutter_test`, `integration_test`
- [x] T003 [P] Configure CI pipeline in `.github/workflows/ci.yml`: `flutter analyze` (zero errors gate) + `flutter test --coverage` (80% gate)
- [x] T004 [P] Add placeholder audio assets `assets/audio/start_cue.mp3` and `assets/audio/end_cue.mp3`; register `assets/audio/` in `pubspec.yaml`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: All models, services, and providers that every user story depends on.

**⚠️ CRITICAL**: No user story work can begin until this phase is complete.

- [x] T005 Create `WorkoutConfig` value object with field validation (`name` 1–50 chars, `hangDuration` 1–60, `restBetweenReps` 0–120, `repsPerSet` 1–20, `restBetweenSets` 0–300, `sets` 1–10) and computed `totalDurationSeconds` in `lib/models/workout_config.dart`
- [x] T006 [P] Create `Phase` enum (`HANG`, `REST_REP`, `REST_SET`, `DONE`) and `SessionState` model (`phase`, `currentSet`, `currentRep`, `remainingSeconds`, `paused`) in `lib/models/session_state.dart`
- [x] T007 [P] Create `Preset` entity (`id` UUID, `name`, `config`, `createdAt`) with Hive `TypeAdapter` annotation in `lib/models/preset.dart`
- [x] T008 Run `dart run build_runner build` to generate Hive adapters; initialise Hive and open `presets` box in `lib/main.dart`; wrap app in Riverpod `ProviderScope`
- [x] T009 Write unit tests for `WorkoutConfig`: all field boundary conditions, `totalDurationSeconds` formula, edge cases (`restBetweenReps=0`, `sets=1`) in `test/unit/workout_config_test.dart`
- [x] T010 [P] Implement `PresetRepository` (Hive CRUD: `getAll` sorted by `createdAt` asc, `save`, `update`, `delete`; `DuplicateNameException` on name collision) in `lib/services/preset_repository.dart`
- [x] T011 [P] Implement `AudioService` (`playStartCue`, `playEndCue` via `just_audio` on playback stream; configure `AVAudioSession.playback` category via `audio_session` on init) in `lib/services/audio_service.dart`
- [x] T012 [P] Implement `HapticsService` (`vibrate()` wrapper; silent no-op if device has no vibrator) in `lib/services/haptics_service.dart`
- [x] T013 Implement `TimerService` (phase transition engine following `data-model.md` logic; emits `Stream<SessionState>` at 1 Hz; `start`, `pause`, `resume`, `stop` methods; ±200 ms accuracy target) in `lib/services/timer_service.dart`
- [x] T014 [P] Write unit tests for `TimerService` using `fake_async`: full phase sequence, `restBetweenReps=0` skip, `sets=1` no set-rest, pause/resume freezes tick, stop terminates stream in `test/unit/timer_service_test.dart`
- [x] T015 [P] Write unit tests for `PresetRepository`: save/retrieve, update, delete, `DuplicateNameException` on duplicate name, sort order in `test/unit/preset_repository_test.dart`
- [x] T016 Create Riverpod `PresetProvider` (exposes `List<Preset>` from `PresetRepository`) in `lib/providers/preset_provider.dart`
- [x] T017 [P] Create Riverpod `SessionProvider` (`StreamProvider<SessionState>` wrapping `TimerService`) in `lib/providers/session_provider.dart`

**Checkpoint**: All unit tests pass; `flutter analyze` clean — user story work can now begin.

---

## Phase 3: User Story 1 — Configure and Run a Workout Session (Priority: P1) 🎯 MVP

**Goal**: A user can configure a workout, start the timer, and be guided hands-free through the full session with audio and vibration — including on the lock screen and over silent mode.

**Independent Test**: Open app, fill all six fields, tap Start, lock screen → complete session fires all audio/vibration cues → DONE screen appears.

### Tests for User Story 1 (write first — must fail before implementation)

- [x] T018 [P] [US1] Write widget tests for `WorkoutBuilderScreen`: blank → Start disabled; partially invalid → Start disabled; all valid → Start enabled + summary shown; in `test/widget/workout_builder_test.dart`
- [x] T019 [P] [US1] Write widget tests for `TimerScreen`: running state shows phase/position/countdown; pause freezes countdown; resume continues; DONE state shows completion + back button; stop shows confirmation dialog; in `test/widget/timer_screen_test.dart`

### Implementation for User Story 1

- [x] T020 [P] [US1] Create `FieldInput` widget (labelled integer input with unit, min/max validation, inline error message) in `lib/widgets/field_input.dart`
- [x] T021 [P] [US1] Create `DurationSummary` widget (displays computed `totalDurationSeconds` in `Xm Ys` format; hidden when config is invalid) in `lib/widgets/duration_summary.dart`
- [x] T022 [US1] Implement `WorkoutBuilderScreen` (six `FieldInput` fields, `DurationSummary`, Start button enabled only on valid config, "Save as Preset" button stub) in `lib/screens/workout_builder_screen.dart` (depends on T020, T021)
- [x] T023 [US1] Implement `TimerScreen` layout (countdown ≥ 72 pt, phase label, "Set N/T · Rep N/T" position, Pause/Resume toggle, Stop button, DONE state with Back to Home) in `lib/screens/timer_screen.dart`
- [x] T024 [US1] Wire `SessionProvider` to `TimerScreen` so display updates on every `SessionState` tick in `lib/screens/timer_screen.dart` (depends on T023)
- [x] T025 [US1] Integrate `AudioService` and `HapticsService` into `TimerScreen`: `playStartCue` + `vibrate` on → HANG; `playEndCue` + `vibrate` on HANG →; `vibrate` on all other transitions in `lib/screens/timer_screen.dart` (depends on T024)
- [x] T026 [US1] Implement background execution in `TimerService`: `flutter_background_service` foreground service (Android notification showing phase + remaining time); iOS Audio background mode entitlement + background task in `lib/services/timer_service.dart` (depends on T013)
- [x] T027 [US1] Implement auto-pause on incoming call via `audio_session` interruption listener (`InterruptionType.began` → pause, user resumes manually) in `lib/services/timer_service.dart` (depends on T026)
- [x] T028 [US1] Write integration test for full session flow: launch builder → fill fields → tap Start → verify phase sequence → verify DONE screen in `test/integration/full_session_test.dart`

**Checkpoint**: User Story 1 is fully functional and independently testable. Quickstart scenarios A–C and G–I can be validated.

---

## Phase 4: User Story 2 — Save and Relaunch Workout Presets (Priority: P2)

**Goal**: Users can save named presets and relaunch them with one tap, with persistence across restarts.

**Independent Test**: Save "My Preset" → HomeScreen shows it with correct summary → one tap launches timer immediately → force-quit and relaunch → preset still present.

### Tests for User Story 2 (write first — must fail before implementation)

- [x] T029 [P] [US2] Write widget tests for `HomeScreen`: empty state shows CTA; populated state renders preset cards; delete confirmation dialog appears and removes preset on confirm in `test/widget/home_screen_test.dart`
- [x] T030 [P] [US2] Write widget tests for preset name dialog: empty name blocked with inline error; duplicate name blocked with inline error; unique name accepted in `test/widget/workout_builder_test.dart`

### Implementation for User Story 2

- [x] T031 [P] [US2] Create `PresetCard` widget (shows preset name and summary string `"{repsPerSet} × {hangDuration}s hang · {sets} set(s)"`; tap navigates to TimerScreen; long-press reveals Edit/Delete actions) in `lib/widgets/preset_card.dart`
- [x] T032 [US2] Implement `HomeScreen` (empty state with "Create your first workout" CTA; populated state with scrollable `PresetCard` list; "+ New Workout" button) in `lib/screens/home_screen.dart` (depends on T031)
- [x] T033 [US2] Implement `PresetNameDialog` (text input pre-filled with `WorkoutConfig.name`; inline error for empty or duplicate name; confirm saves and navigates to HomeScreen) in `lib/widgets/preset_name_dialog.dart`
- [x] T034 [US2] Add "Save as Preset" flow to `WorkoutBuilderScreen`: open `PresetNameDialog` on tap; call `PresetRepository.save`; navigate to HomeScreen on success in `lib/screens/workout_builder_screen.dart` (depends on T033)
- [x] T035 [US2] Add Edit preset flow: `HomeScreen` Edit action opens `WorkoutBuilderScreen` pre-filled with preset's config + id; builder calls `PresetRepository.update` on save (preserves `id` and `createdAt`) in `lib/screens/workout_builder_screen.dart`
- [x] T036 [US2] Add Delete preset with confirmation dialog to `HomeScreen`: confirm calls `PresetRepository.delete`; cancel dismisses without change in `lib/screens/home_screen.dart`
- [x] T037 [US2] Implement one-tap preset launch: `PresetCard` tap navigates directly to `TimerScreen` with preset's `WorkoutConfig` (no builder) in `lib/screens/home_screen.dart`
- [x] T038 [US2] Wire complete navigation graph in `lib/main.dart`: HomeScreen (root) ↔ WorkoutBuilderScreen ↔ PresetNameDialog → HomeScreen; HomeScreen → TimerScreen → HomeScreen

**Checkpoint**: All user stories independently functional. Quickstart scenarios D–F can be validated.

---

## Phase 5: Polish & Cross-Cutting Concerns

**Purpose**: Accessibility, performance validation, coverage gate, final review.

- [ ] T039 Run WCAG 2.1 AA accessibility audit on all three screens (keyboard/switch control navigation, contrast ratios, semantic labels on all interactive elements); fix all violations
- [ ] T040 [P] Profile cold-start time on release build on a 2020+ mid-range device; verify < 2 s (quickstart scenario J); document result
- [ ] T041 [P] Run timer accuracy benchmark across 3 full sessions; verify actual phase durations deviate ≤ ±200 ms from configured; document result
- [ ] T042 [P] Execute all quickstart.md validation scenarios (A–J) on a physical iOS and Android device; record pass/fail per scenario
- [ ] T043 Generate Flutter coverage report (`flutter test --coverage`); verify ≥ 80% line and branch coverage; fix gaps
- [ ] T044 [P] Final code review pass: `flutter analyze` zero warnings; no unused imports or dead code; no hardcoded style values outside design tokens

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies — start immediately
- **Foundational (Phase 2)**: Depends on Phase 1 completion — **blocks all user stories**
- **US1 (Phase 3)**: Depends on Phase 2 completion — no dependency on US2
- **US2 (Phase 4)**: Depends on Phase 2 completion — integrates with US1 screens but independently testable
- **Polish (Phase 5)**: Depends on all desired user stories being complete

### User Story Dependencies

- **US1 (P1)**: Start after Phase 2. No dependency on US2.
- **US2 (P2)**: Start after Phase 2. Reuses `WorkoutBuilderScreen` and `TimerScreen` from US1 — US1 should be complete first for integration coherence, though US2 models and widget tests can begin in parallel with US1 implementation.

### Within Each User Story

- Tests MUST be written and confirmed failing before implementation begins
- Models before services; services before screens
- T024 depends on T023; T025 depends on T024; T026 depends on T013; T027 depends on T026
- T032 depends on T031; T034 depends on T033; T035 depends on T034

---

## Parallel Opportunities

### Phase 2 — Parallel within Foundational

```
Parallel group A (models):
  T006 session_state.dart
  T007 preset.dart

Parallel group B (services, after T005 + T008):
  T010 preset_repository.dart
  T011 audio_service.dart
  T012 haptics_service.dart

Parallel group C (unit tests, after models):
  T009 workout_config_test.dart
  T014 timer_service_test.dart
  T015 preset_repository_test.dart

Parallel group D (providers, after T008):
  T016 preset_provider.dart
  T017 session_provider.dart
```

### Phase 3 — Parallel within US1

```
Parallel group (write tests first):
  T018 workout_builder_test.dart
  T019 timer_screen_test.dart

Parallel group (widgets, after tests written):
  T020 field_input.dart
  T021 duration_summary.dart
```

### Phase 4 — Parallel within US2

```
Parallel group (write tests first):
  T029 home_screen_test.dart
  T030 preset name dialog tests

Parallel group (widgets, after tests written):
  T031 preset_card.dart
```

---

## Implementation Strategy

### MVP First (User Story 1 Only) — Phases 1–3

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (**CRITICAL — blocks everything**)
3. Complete Phase 3: User Story 1
4. **STOP and VALIDATE**: Run quickstart scenarios A, B, C, G, H, I on physical device
5. Merge / demo if ready — this is a working product

### Incremental Delivery

1. Setup + Foundational → all infrastructure ready
2. US1 complete → timer works hands-free (MVP shipped)
3. US2 complete → presets + one-tap launch
4. Polish → production-ready

---

## Notes

- [P] tasks operate on different files and have no incomplete dependencies — safe to parallelise
- [US1] / [US2] labels map directly to spec.md user stories for traceability
- Constitution TDD gate: tests in each phase MUST be written and confirmed failing before the corresponding implementation tasks begin
- Commit after each phase checkpoint at minimum
- Do not start Phase 3 or 4 implementation until all Phase 2 unit tests pass
