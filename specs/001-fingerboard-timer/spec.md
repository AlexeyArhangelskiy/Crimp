# Feature Specification: Fingerboard Training App — MVP

**Feature Branch**: `002-fingerboard-timer`

**Created**: 2026-06-07

**Status**: Draft

**Input**: User description: "Build an application — see BR.md"

## User Scenarios & Testing *(mandatory)*

### User Story 1 — Configure and Run a Workout Session (Priority: P1)

A climber opens the app, enters their hang protocol (hang duration, rest between reps, reps per set, rest between sets, number of sets, and an exercise name), taps Start, and the app guides them hands-free through the entire session — counting down each phase, switching phases automatically, and signalling every transition with audio and vibration regardless of whether the screen is locked or the ringer is silenced.

**Why this priority**: This is the core product. Without a working timer, no other feature has value. It must work as a standalone MVP — one screen, one workout, no presets needed.

**Independent Test**: A user with no prior presets opens the app, fills in all six workout fields (e.g. name="10mm crimps", hang=8s, rest-rep=5s, reps=7, rest-set=60s, sets=3), taps Start, locks the screen, and the app completes all 3 sets with correct audio and vibration at every transition — without the user touching the phone again.

**Acceptance Scenarios**:

1. **Given** a user opens the Workout Builder, **When** they fill in all six fields with valid values, **Then** a live summary of total session duration is displayed and the Start button becomes enabled.
2. **Given** a valid workout is configured, **When** the user taps Start, **Then** the Timer screen opens immediately showing phase=HANG, set 1, rep 1, and a countdown at the full hang duration — with no additional confirmation step.
3. **Given** the timer is counting down a phase, **When** the countdown reaches zero, **Then** the app transitions to the next phase, plays the appropriate audio cue (start-of-hang or end-of-hang), and vibrates — regardless of whether the screen is locked or the ringer/silent switch is engaged.
4. **Given** the final hang of the final set completes, **When** the session ends, **Then** a completion screen appears with a "Back to Home" button.
5. **Given** the timer is running, **When** the user taps Pause, **Then** the countdown freezes at the exact remaining second; tapping Resume continues from that same second.
6. **Given** the timer is running, **When** the user taps Stop, **Then** a confirmation dialog appears before exiting; confirming returns to the home screen without completing the session.
7. **Given** the timer is running and an incoming call arrives, **When** the call begins, **Then** the timer pauses automatically; after the call the user resumes manually.

**Edge Cases**:

- `rest between reps = 0`: no rest phase between reps — the next HANG begins immediately after the previous one ends.
- `rest between sets = 0`: no set-rest phase — the next rep begins immediately after the last rep of a set.
- `sets = 1`: no set-rest phase occurs at all.
- App goes to background mid-session: timer continues; current phase and remaining time are visible on the lock screen.
- Device volume is zero: vibration still fires; no audio-related error is shown to the user.

---

### User Story 2 — Save and Relaunch Workout Presets (Priority: P2)

A climber saves a valid workout configuration under a unique name and can relaunch it from the home screen with a single tap — bypassing reconfiguration entirely on repeat training days.

**Why this priority**: High-frequency use case for regular training. Significantly reduces friction but depends on Story 1 being complete and functional.

**Independent Test**: A user configures a workout, saves it as "Beastmaker 10mm", navigates to the home screen, sees the preset listed with a summary ("7 × 8s hang · 3 sets"), taps it once, and the timer starts immediately — without re-entering any parameters.

**Acceptance Scenarios**:

1. **Given** a valid workout is configured, **When** the user taps "Save as Preset" and provides a unique name, **Then** the preset appears on the home screen with a correct human-readable summary.
2. **Given** a preset is listed on the home screen, **When** the user taps it, **Then** the Timer screen launches immediately using that preset's configuration.
3. **Given** a preset is listed on the home screen, **When** the user long-presses it (or uses a swipe action), **Then** "Edit" and "Delete" options appear.
4. **Given** the user selects Edit, **When** the Workout Builder opens, **Then** all six fields are pre-filled with the preset's saved values.
5. **Given** the user selects Delete, **When** they confirm the dialog, **Then** the preset is removed and no longer appears on the home screen.
6. **Given** a preset named "10mm crimps" already exists, **When** the user tries to save a different config under the same name, **Then** an inline error is shown and no duplicate or overwrite occurs.
7. **Given** presets have been saved, **When** the app is force-quit and relaunched, **Then** all presets are present and fully functional.
8. **Given** no presets exist, **When** the home screen loads, **Then** an empty state is shown with a clear prompt to create the first workout.

**Edge Cases**:

- User edits a preset's fields and taps Start without saving: the session runs with the edited values; the stored preset is unchanged.
- User attempts to save a preset with an empty name: save is blocked with an inline error.

---

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Users MUST be able to configure a workout on a single screen using six parameters: exercise name, hang duration, rest between reps, reps per set, rest between sets, and number of sets.
- **FR-002**: Each input field MUST display its label and unit (e.g. "Hang duration — sec"); numeric fields MUST accept only valid integers within defined min/max ranges.
- **FR-003**: The Workout Builder MUST display a live total session duration summary that recalculates as fields change.
- **FR-004**: The Start button MUST be enabled only when all required fields contain valid values.
- **FR-005**: Tapping Start MUST transition directly to the Timer screen with no intermediate confirmation.
- **FR-006**: The Timer MUST count down each phase (HANG → REST between reps → REST between sets) and transition automatically following the defined phase logic.
- **FR-007**: The Timer screen MUST display: current phase label ("HANG" / "REST" / "DONE"), current set and rep position (e.g. "Set 2 / 3 · Rep 5 / 7"), and remaining seconds — all readable at arm's length.
- **FR-008**: A distinct audio cue MUST play at the start of every HANG phase; a different distinct audio cue MUST play at the end of every HANG phase.
- **FR-009**: The device MUST vibrate at every phase transition.
- **FR-010**: Audio cues MUST play even when the device ringer or silent switch is engaged.
- **FR-011**: The timer MUST continue running when the screen is locked; current phase and remaining time MUST be visible on the lock screen.
- **FR-012**: The Timer screen MUST always show a Pause button; tapping it freezes the countdown at the exact remaining second.
- **FR-013**: While paused, a Resume button MUST replace Pause and restore the countdown from the frozen second.
- **FR-014**: The Timer screen MUST always show a Stop button; tapping it MUST request confirmation before discarding the session and returning to the home screen.
- **FR-015**: An incoming phone call MUST automatically pause the timer; the user resumes manually after the call.
- **FR-016**: When the session completes (phase = DONE), the Timer screen MUST show a completion state and a "Back to Home" button.
- **FR-017**: Users MUST be able to save any valid workout configuration as a named preset from the Workout Builder.
- **FR-018**: Preset names MUST be unique; saving with a duplicate name MUST show an inline error without overwriting the existing preset.
- **FR-019**: The home screen MUST list all saved presets, each displaying the preset name and a concise human-readable summary of its configuration.
- **FR-020**: Tapping a preset MUST launch the Timer immediately using that preset's configuration, without re-entering parameters.
- **FR-021**: Long-pressing a preset (or a swipe action) MUST reveal Edit and Delete options.
- **FR-022**: Edit MUST open the Workout Builder pre-filled with that preset's saved values.
- **FR-023**: Delete MUST request confirmation before removing the preset.
- **FR-024**: Presets MUST persist across app restarts and device reboots.
- **FR-025**: The app MUST function fully offline; no network connection is required for any feature.

### Key Entities

- **WorkoutConfig**: A single configured exercise block, defined by: exercise name, hang duration, rest between reps, reps per set, rest between sets, and number of sets. Captures everything needed to run one training block.
- **Preset**: A saved, uniquely named WorkoutConfig. Lives persistently on the home screen and can be launched, edited, or deleted.
- **SessionState**: Runtime state of an active timer session — tracks the current phase (HANG / REST between reps / REST between sets / DONE), current set number, current rep number, remaining seconds in the phase, and whether the session is paused.

## Success Criteria *(mandatory)*

### Constitution-Required Quality Gates

- **SC-Q01**: Test coverage for this feature MUST reach ≥ 80% line/branch coverage.
- **SC-Q02**: All linting and type-checking MUST pass with zero errors.
- **SC-Q03**: All loading, empty, and error states MUST be handled in every UI component introduced.
- **SC-Q04**: All interactive elements MUST be usable without a pointer device and MUST pass automated WCAG 2.1 AA accessibility checks.
- **SC-Q05**: App cold-start to home screen MUST complete in under 2 seconds on a 2020-or-newer mid-range device.
- **SC-Q06**: Timer phase duration deviation MUST not exceed ±200 ms from the configured duration across a full session.

### Feature-Specific Outcomes

- **SC-001**: A user can configure a workout and start the timer in under 60 seconds from app launch.
- **SC-002**: The phase label, set/rep position, and countdown are all readable on the Timer screen at arm's length without picking up the device.
- **SC-003**: Audio cues and vibration fire at every phase transition during a locked-screen session — verified across 3 full end-to-end test sessions.
- **SC-004**: A preset can be tapped and the timer starts within 1 second of the tap.
- **SC-005**: Preset data survives app termination and device restart in 100% of test runs.
- **SC-006**: A paused timer resumes from the exact second it was paused in 100% of test runs.

## Assumptions

- Target platforms are iOS and Android; web is out of scope for MVP.
- Devices from 2020 or newer (mid-range or better) are the minimum hardware baseline.
- Workout history, analytics, and progress tracking are out of scope for MVP.
- Multi-block sessions (chaining multiple exercises back-to-back) are out of scope for MVP.
- Preset sharing and social features are out of scope for MVP.
- Built-in program libraries are out of scope for MVP.
- Wearable (e.g. Apple Watch) integration is out of scope for MVP.
- Presets are stored locally on the device; no cloud sync or user account is required.
- "Arm's length" readability is defined as a minimum equivalent font size of 72 pt for the primary countdown display.
- Valid ranges for workout parameters follow the BR.md constraints (e.g. hang 1–60 s, reps 1–20, sets 1–10).
