# Data Model: Fingerboard Training App — MVP

**Branch**: `002-fingerboard-timer` | **Date**: 2026-06-07
**Plan**: [plan.md](plan.md)

---

## Entities

### WorkoutConfig

Represents one configured exercise block. Embedded inside `Preset`; also held transiently in the builder before a session starts.

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `name` | String | Required; 1–50 chars | Display name for the exercise (e.g. "10mm crimps") |
| `hangDuration` | int (seconds) | 1–60 | Duration of each HANG phase |
| `restBetweenReps` | int (seconds) | 0–120 | Duration of REST phase between reps within a set; 0 = no rest |
| `repsPerSet` | int | 1–20 | Number of hang reps per set |
| `restBetweenSets` | int (seconds) | 0–300 | Duration of REST phase between sets; 0 = no rest |
| `sets` | int | 1–10 | Number of sets |

**Validation rules**:
- All fields are required; no nullable fields.
- Integer fields must be within stated bounds; out-of-range values are rejected at input.
- A `WorkoutConfig` is considered **valid** when all fields satisfy their constraints.

**Derived value**:
- `totalDurationSeconds`: computed, not stored.
  ```
  totalDurationSeconds =
    sets × (repsPerSet × hangDuration
            + (repsPerSet - 1) × restBetweenReps)
    + (sets - 1) × restBetweenSets
  ```

---

### Preset

A saved, uniquely named `WorkoutConfig`. Persisted to Hive.

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | String (UUID v4) | Auto-generated on save; immutable | Stable identifier across renames |
| `name` | String | Required; 1–50 chars; unique across all presets | User-visible name |
| `config` | WorkoutConfig | Required | Embedded workout parameters |
| `createdAt` | DateTime (UTC) | Auto-set on first save; immutable | Used for default sort order on home screen |

**Constraints**:
- `name` uniqueness is enforced at save time; case-sensitive comparison.
- `id` is never reused after deletion.
- Editing a preset updates `config` and `name` in place; `id` and `createdAt` are preserved.

**Sort order**: Presets are listed on the home screen ordered by `createdAt` ascending (oldest first) by default.

---

### SessionState

Ephemeral runtime state for an active timer session. Never persisted; reconstructed from `WorkoutConfig` when a session starts.

| Field | Type | Description |
|-------|------|-------------|
| `phase` | `Phase` enum | Current phase of the session |
| `currentSet` | int (1-indexed) | Which set is active |
| `currentRep` | int (1-indexed) | Which rep within the current set is active |
| `remainingSeconds` | int | Countdown for the current phase |
| `paused` | bool | Whether the countdown is frozen |

**`Phase` enum values**:

| Value | Meaning |
|-------|---------|
| `HANG` | Active hang — countdown = `hangDuration` at start |
| `REST_REP` | Rest between reps — countdown = `restBetweenReps` at start |
| `REST_SET` | Rest between sets — countdown = `restBetweenSets` at start |
| `DONE` | Session complete — no countdown |

---

## Phase Transition Logic

```
for set in 1..sets:
  for rep in 1..repsPerSet:
    emit HANG (hangDuration seconds)
    if rep < repsPerSet AND restBetweenReps > 0:
      emit REST_REP (restBetweenReps seconds)
  if set < sets AND restBetweenSets > 0:
    emit REST_SET (restBetweenSets seconds)
emit DONE
```

**Edge case handling**:
- `restBetweenReps = 0`: the `REST_REP` phase is skipped entirely; HANG transitions directly to the next HANG.
- `restBetweenSets = 0`: the `REST_SET` phase is skipped; the last HANG of set N transitions directly to HANG of set N+1.
- `sets = 1`: no `REST_SET` phase ever emitted.

**Audio cue mapping**:

| Transition | Cue |
|------------|-----|
| → HANG | `start_cue` (e.g. ascending beep) |
| HANG → (anything) | `end_cue` (e.g. descending beep) |
| Any other transition | vibration only |

---

## Persistence Layer

```
Hive box name: "presets"
Key: Preset.id (String)
Value: Preset (HiveObject adapter generated via hive_generator)
```

- The box is opened once at app startup.
- All CRUD operations are synchronous from the caller's perspective (Hive writes are async but the result is awaited before updating UI state).
- No migrations are needed for MVP; schema version = 1.
