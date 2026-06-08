# Screen Contracts: Fingerboard Training App — MVP

**Branch**: `002-fingerboard-timer` | **Date**: 2026-06-07
**Plan**: [plan.md](../plan.md) | **Data model**: [data-model.md](../data-model.md)

These contracts define the observable interface of each screen — inputs, outputs, navigation events, and the states each screen must render. They are implementation-agnostic.

---

## Navigation Map

```
HomeScreen
├── [empty state CTA]  ──────────────────────────> WorkoutBuilderScreen (new config)
├── [+ New Workout button] ──────────────────────> WorkoutBuilderScreen (new config)
├── [preset card tap] ───────────────────────────> TimerScreen (preset config)
└── [preset long-press / swipe] ─────────────────> inline Edit / Delete actions

WorkoutBuilderScreen
├── [Start] ────────────────────────────────────> TimerScreen (current config, unsaved)
└── [Save as Preset] ───────────────────────────> PresetNameDialog
    ├── [cancel] ───────────────────────────────> back to WorkoutBuilderScreen
    └── [confirm valid name] ───────────────────> HomeScreen

TimerScreen
├── [Stop + confirm] ────────────────────────────> HomeScreen
└── [DONE state: Back to Home] ─────────────────> HomeScreen
```

---

## Screen: HomeScreen

### Inputs
- List of `Preset` objects from the persistence layer (may be empty).

### States the screen MUST render

| State | Trigger | Required UI elements |
|-------|---------|----------------------|
| **Empty** | No presets exist | Illustration or message; CTA button "Create your first workout" |
| **Populated** | ≥ 1 preset exists | Scrollable list of preset cards; "+ New Workout" button |
| **Delete confirmation** | User triggers delete on a preset | Confirmation dialog with preset name; confirm and cancel actions |

### Preset card — required display fields
- Preset `name`
- Human-readable summary: `"{repsPerSet} × {hangDuration}s hang · {sets} set(s)"`
- Tap → navigates to `TimerScreen` with that preset's `WorkoutConfig`
- Long-press or swipe → reveals "Edit" and "Delete" actions inline

### Navigation outputs
| Event | Destination | Payload |
|-------|-------------|---------|
| New workout tapped | `WorkoutBuilderScreen` | empty `WorkoutConfig` |
| Preset tapped | `TimerScreen` | preset's `WorkoutConfig` |
| Edit tapped | `WorkoutBuilderScreen` | preset's `WorkoutConfig` + preset `id` (to enable update-in-place) |

---

## Screen: WorkoutBuilderScreen

### Inputs
- Optional `WorkoutConfig` (pre-fills fields when editing an existing preset)
- Optional preset `id` (present when editing; absent when creating new)

### States the screen MUST render

| State | Trigger | Required UI elements |
|-------|---------|----------------------|
| **New / empty** | No input config | All fields blank; Start disabled; Save as Preset disabled |
| **Partially filled** | Some fields valid, others invalid | Valid fields shown normally; invalid fields show inline error; Start disabled |
| **Valid** | All fields satisfy constraints | Live duration summary visible; Start enabled; Save as Preset enabled |
| **Saving — duplicate name** | Name dialog submitted with a duplicate name | Inline error in name dialog; dialog stays open; no save occurs |

### Field contracts

| Field | Label | Unit shown | Valid range | Input type |
|-------|-------|-----------|-------------|-----------|
| `name` | "Exercise name" | — | 1–50 chars | Text |
| `hangDuration` | "Hang duration" | "sec" | 1–60 | Integer stepper or numeric input |
| `restBetweenReps` | "Rest between reps" | "sec" | 0–120 | Integer stepper or numeric input |
| `repsPerSet` | "Reps per set" | "reps" | 1–20 | Integer stepper or numeric input |
| `restBetweenSets` | "Rest between sets" | "sec" | 0–300 | Integer stepper or numeric input |
| `sets` | "Sets" | "sets" | 1–10 | Integer stepper or numeric input |

**Live summary** (shown when all fields valid):
```
Total: {totalDurationSeconds ÷ 60} min {totalDurationSeconds mod 60} sec
```

### Navigation outputs
| Event | Destination | Payload |
|-------|-------------|---------|
| Start tapped (valid config) | `TimerScreen` | current `WorkoutConfig` |
| Save as Preset confirmed (unique name) | `HomeScreen` | — (preset saved to store) |
| Back / cancel | `HomeScreen` | — |

---

## Screen: TimerScreen

### Inputs
- `WorkoutConfig` (source of all timing parameters)

### States the screen MUST render

| State | Trigger | Required UI elements |
|-------|---------|----------------------|
| **Running** | Session active, not paused | Phase label; set/rep position; countdown (≥ 72 pt equivalent); Pause button; Stop button |
| **Paused** | Pause tapped | Same layout; countdown frozen; Resume button replaces Pause |
| **Done** | Session completes | "DONE" or completion message; "Back to Home" button; no countdown |
| **Stop confirmation** | Stop tapped during running or paused | Confirmation dialog; confirm exits to HomeScreen; cancel resumes prior state |

### Display requirements

| Element | Requirement |
|---------|-------------|
| Phase label | Text: "HANG", "REST", or "DONE"; visible at arm's length |
| Countdown | Remaining seconds as integer; minimum 72 pt equivalent font; dominant visual element |
| Position indicator | Format: "Set {n} / {total} · Rep {n} / {total}"; not shown in DONE state |
| Pause / Resume | Mutually exclusive; exactly one visible at a time during active session |
| Stop | Always visible during running and paused states |

### Side effects (non-UI contracts)

| Event | Side effect |
|-------|-------------|
| Phase → HANG | Play `start_cue` audio; vibrate |
| HANG → next phase | Play `end_cue` audio; vibrate |
| Any other phase transition | Vibrate only |
| Session enters background / screen locked | Timer continues; lock screen shows phase + remaining time |
| Incoming call | Timer auto-pauses; user resumes manually |
| Session completes | Audio + vibration fire for final HANG end; phase set to DONE |

### Navigation outputs
| Event | Destination |
|-------|-------------|
| Stop confirmed | `HomeScreen` |
| "Back to Home" (DONE state) | `HomeScreen` |

---

## Service Contracts

### TimerService

Consumes `WorkoutConfig`, emits a stream of `SessionState` ticks (once per second).

```
start(config: WorkoutConfig) → Stream<SessionState>
pause()
resume()
stop()
```

- Tick rate: 1 Hz nominal; actual phase duration must not deviate from configured by more than ±200 ms.
- When paused, the stream stops emitting; `SessionState.paused = true` is emitted once on pause.
- `stop()` terminates the stream.

### PresetRepository

```
getAll() → List<Preset>               // sorted by createdAt asc
save(preset: Preset) → void           // throws DuplicateNameException if name collision
update(id, name, config) → void       // throws DuplicateNameException if name collision
delete(id: String) → void
```

### AudioService

```
playStartCue() → Future<void>
playEndCue() → Future<void>
```

- Both methods route audio through the media/playback stream.
- Calls are fire-and-forget from the caller's perspective (errors are swallowed internally; no UI feedback for audio failure).

### HapticsService

```
vibrate() → Future<void>
```

- Fires a short vibration pulse. Silently no-ops if the device lacks a vibrator.
