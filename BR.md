# Fingerboard Training App — Specification

**Version:** 1.0 — MVP  
**Status:** Draft

---

## 1. Overview

### 1.1 Problem Statement

Climbers training on fingerboards (Beastmaker, Tension Board, etc.) must simultaneously hang on a hold and track a timer. Generic interval timers do not support the specific structure of fingerboard training: a fixed hang duration, a short rest between reps, a longer rest between sets, and a rep count — all tied to a named exercise.

### 1.2 Goal

Build a mobile app with a cycle timer purpose-built for fingerboard training, and the ability to save and instantly relaunch named workout presets.

### 1.3 Target User

Intermediate to advanced climbers (V4+ / 6b+) who follow structured training protocols: Repeaters, Max Hangs, No-Hangs.

### 1.4 Out of Scope (MVP)

- Workout history and progress tracking
- Built-in program library
- Multi-block sessions (chaining exercises)
- Wearable integration
- Social features or preset sharing

---

## 2. Domain Model

### 2.1 Entities

#### `WorkoutConfig`

Represents a single configured exercise block.

| Field | Type | Constraints |
|---|---|---|
| `name` | string | Required, 1–50 chars |
| `hangDuration` | integer (seconds) | 1–60 |
| `restBetweenReps` | integer (seconds) | 0–120 |
| `repsPerSet` | integer | 1–20 |
| `restBetweenSets` | integer (seconds) | 0–300 |
| `sets` | integer | 1–10 |

#### `Preset`

A saved, named `WorkoutConfig`.

| Field | Type | Constraints |
|---|---|---|
| `id` | uuid | Auto-generated |
| `name` | string | Required, 1–50 chars, unique |
| `config` | WorkoutConfig | Required |
| `createdAt` | timestamp | Auto-set on save |

#### `SessionState`

Runtime state during an active timer session.

| Field | Type | Description |
|---|---|---|
| `phase` | enum `HANG \| REST_REP \| REST_SET \| DONE` | Current phase |
| `currentSet` | integer | 1-indexed |
| `currentRep` | integer | 1-indexed |
| `remainingSeconds` | integer | Countdown for current phase |
| `paused` | boolean | Whether timer is paused |

### 2.2 Phase Transition Logic

```
For each set (1 → sets):
  For each rep (1 → repsPerSet):
    Phase: HANG (hangDuration seconds)
    If rep < repsPerSet:
      Phase: REST_REP (restBetweenReps seconds)
  If set < sets:
    Phase: REST_SET (restBetweenSets seconds)
Phase: DONE
```

---

## 3. Features

### 3.1 FEAT-01 — Workout Builder

**User Story:** As a climber, I want to configure a workout so that I can define my exact hang protocol before starting.

#### Acceptance Criteria

| ID | Criterion |
|---|---|
| AC-01-1 | All six `WorkoutConfig` fields are editable on a single screen |
| AC-01-2 | Each field has a visible label and unit (e.g. "Hang duration — sec") |
| AC-01-3 | Numeric fields accept only integers within their defined constraints |
| AC-01-4 | The screen shows a live summary: total session duration in seconds/minutes |
| AC-01-5 | A "Start" button is enabled only when all required fields are valid |
| AC-01-6 | Tapping "Start" transitions directly to the Timer screen with no additional confirmation |

#### Edge Cases

- `restBetweenReps = 0`: transition from HANG to next HANG with no rest phase
- `restBetweenSets = 0`: transition from last rep of a set to first rep of next set immediately
- `sets = 1`: no `REST_SET` phase occurs at all

---

### 3.2 FEAT-02 — Timer Execution

**User Story:** As a climber, I want the app to guide me through the full session hands-free so that I can focus on the hang.

#### Acceptance Criteria

| ID | Criterion |
|---|---|
| AC-02-1 | Countdown displays remaining seconds in the current phase in a font size readable at arm's length (≥ 72pt equivalent) |
| AC-02-2 | Current phase label is displayed: "HANG", "REST", or "DONE" |
| AC-02-3 | Current set and rep position is displayed (e.g. "Set 2 / 3 · Rep 5 / 7") |
| AC-02-4 | An audio cue plays at the start of every HANG phase |
| AC-02-5 | An audio cue plays at the end of every HANG phase (distinct from start cue) |
| AC-02-6 | The device vibrates at every phase transition |
| AC-02-7 | Audio cues play regardless of the device's silent/ringer mode (uses haptic + audio stream routed to media, not notifications) |
| AC-02-8 | The timer continues running when the screen is locked |
| AC-02-9 | A "Pause" button is always visible; tapping it freezes the countdown |
| AC-02-10 | While paused, a "Resume" button replaces "Pause" and restores the countdown from where it stopped |
| AC-02-11 | A "Stop" button exits the session and returns to the home screen; it asks for confirmation before discarding a session in progress |
| AC-02-12 | When phase is DONE, the screen shows a completion state and a "Back to Home" button |

#### Edge Cases

- App goes to background mid-session: timer continues; notification or lock-screen widget shows current phase and remaining time
- Incoming phone call: timer pauses automatically; user resumes manually after the call
- Device volume is zero: vibration still fires; no audio error shown

---

### 3.3 FEAT-03 — Presets

**User Story:** As a climber, I want to save and relaunch workouts so that I don't reconfigure every session.

#### Acceptance Criteria

| ID | Criterion |
|---|---|
| AC-03-1 | On the Workout Builder screen, a "Save as Preset" button is available whenever the config is valid |
| AC-03-2 | Tapping it prompts for a preset name (pre-filled with `WorkoutConfig.name` if set) |
| AC-03-3 | Saving fails with an inline error if the name is empty or already used by another preset |
| AC-03-4 | The home screen lists all saved presets, each showing name and a summary (e.g. "7 × 8s hang · 3 sets") |
| AC-03-5 | Tapping a preset launches the Timer screen immediately (one tap = session starts) |
| AC-03-6 | Long-pressing a preset (or a swipe action) reveals "Edit" and "Delete" options |
| AC-03-7 | "Edit" opens the Workout Builder pre-filled with that preset's config |
| AC-03-8 | "Delete" asks for confirmation before removal |
| AC-03-9 | Presets persist across app restarts |
| AC-03-10 | If no presets exist, the home screen shows an empty state with a prompt to create the first workout |

#### Edge Cases

- User edits a preset and starts it without saving: session runs with the edited config; the stored preset is unchanged
- User tries to save a preset with a duplicate name: prompt stays open with an error; no overwrite occurs silently

---

## 4. Screens & Navigation

```
HomeScreen
├── [Empty state] → WorkoutBuilderScreen (new)
├── [Preset card tap] → TimerScreen
└── [+ New Workout button] → WorkoutBuilderScreen (new)

WorkoutBuilderScreen
├── [Start] → TimerScreen
└── [Save as Preset] → PresetNameDialog → HomeScreen

TimerScreen
├── [Stop + confirm] → HomeScreen
└── [Done] → HomeScreen
```

---

## 5. Acceptance Test Scenarios

### Scenario 1 — Happy path: configure and complete a session

```
Given the user opens the app for the first time
When they fill in: name="10mm crimps", hang=8s, rest-rep=5s, reps=7, rest-set=60s, sets=3
And tap Start
Then the timer begins with phase=HANG, set=1, rep=1, countdown=8
When the countdown reaches 0
Then phase transitions to REST_REP, countdown=5, audio end-cue fires, vibration fires
...
When the last hang of the last set completes
Then phase=DONE, completion screen is shown
```

### Scenario 2 — Save and relaunch a preset

```
Given the user has configured a valid workout
When they tap "Save as Preset" and enter name "Beastmaker 10mm"
Then the preset appears on the home screen with summary "7 × 8s hang · 3 sets"
When they tap the preset card
Then the timer starts immediately at set=1, rep=1, phase=HANG
```

### Scenario 3 — Screen lock during session

```
Given the timer is running (phase=HANG, rep=3/7)
When the user locks the screen
Then the countdown continues
And audio and vibration cues still fire at each transition
When the user unlocks the screen
Then the timer screen shows the correct current state
```

### Scenario 4 — Pause and resume

```
Given the timer is running (phase=REST_REP, countdown=3)
When the user taps Pause
Then the countdown freezes at 3
And the button label changes to "Resume"
When the user taps Resume
Then the countdown continues from 3
```

### Scenario 5 — Duplicate preset name

```
Given a preset named "10mm crimps" already exists
When the user saves a new config with name "10mm crimps"
Then an inline error is shown: "A preset with this name already exists"
And no duplicate is created
```

---

## 6. Non-Functional Requirements

| ID | Requirement |
|---|---|
| NFR-01 | Timer tick accuracy: actual phase duration must not deviate from configured duration by more than ±200ms |
| NFR-02 | Timer continues in background and on lock screen (background execution / foreground service) |
| NFR-03 | App cold start to home screen in under 2 seconds on a mid-range device (2020 or newer) |
| NFR-04 | Preset data survives app termination and device restart |
| NFR-05 | Audio cues play independently of system ringer/silent mode |
| NFR-06 | App functions fully offline; no network connection required |