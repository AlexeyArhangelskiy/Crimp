# Quickstart Validation Guide: Fingerboard Training App — MVP

**Branch**: `002-fingerboard-timer` | **Date**: 2026-06-07
**Plan**: [plan.md](plan.md)

This guide describes how to set up and manually validate that the MVP works end-to-end. It is not a full test suite — automated tests live in `test/`. This guide validates the user-facing golden paths and the non-obvious platform behaviours (background execution, audio over silent).

---

## Prerequisites

- Flutter SDK 3.x installed and on PATH (`flutter doctor` reports no critical issues)
- An iOS simulator (Xcode 15+) **and** an Android emulator (API 28+) available, **or** physical devices
- For background/audio validation: a physical device is strongly preferred over a simulator
- Run `flutter pub get` from the project root before any commands below

---

## Setup

```bash
# Install dependencies
flutter pub get

# Run code generation (Hive adapters + Riverpod providers)
dart run build_runner build --delete-conflicting-outputs

# Verify no analysis errors
flutter analyze

# Run unit + widget tests
flutter test

# Launch on a connected device or simulator
flutter run
```

---

## Validation Scenarios

### Scenario A — Configure and complete a full session (User Story 1, P1)

**Goal**: Verify the timer runs all phases correctly and auto-transitions.

1. Open the app. Confirm the empty home screen shows a "Create your first workout" prompt.
2. Tap the CTA. The Workout Builder opens with all fields blank and Start disabled.
3. Enter: name="Test", hang=3s, rest-reps=2s, reps=3, rest-sets=5s, sets=2.
4. Confirm the live summary shows the expected total: `3×3 + 2×2 + 5 = 18s per set × 2 sets − 1 set-rest = 3×3+2×2+5+(3×3+2×2) = 31s total`. *(Exact value: (3×3 + 2×2)+(3×3 + 2×2) + 5 = 26+5 = 31 seconds.)*
5. Tap Start. Timer screen opens: phase=HANG, Set 1/2, Rep 1/3, countdown=3.
6. Watch phase transitions without touching the phone. Verify sequence:
   - HANG 3s → audio end-cue + vibration → REST 2s → HANG 3s → ... (3 reps) → REST_SET 5s → set 2 ...
7. After the final HANG of set 2, confirm DONE screen appears with "Back to Home".

**Pass condition**: All transitions fire automatically; audio and vibration occur at each transition; final screen shows DONE.

---

### Scenario B — Pause and resume mid-session

1. Start a session (hang=8s, reps=3, sets=1).
2. While in a HANG phase with ~5s remaining, tap Pause.
3. Confirm: countdown freezes; button label changes to "Resume".
4. Wait 5 seconds. Confirm countdown has not moved.
5. Tap Resume. Countdown continues from the frozen value.

**Pass condition**: Countdown is identical before and immediately after pause; resumes correctly.

---

### Scenario C — Stop with confirmation

1. Start any session.
2. Tap Stop mid-session. Confirm a confirmation dialog appears.
3. Tap Cancel. Confirm the timer is still running (or still paused if it was paused).
4. Tap Stop again, then confirm. Confirm app returns to HomeScreen without completing the session.

**Pass condition**: Stop without confirm does nothing; Stop + confirm exits cleanly.

---

### Scenario D — Save, relaunch, edit, and delete a preset

1. Configure a valid workout (any values). Tap "Save as Preset".
2. Enter name "My Preset". Confirm it appears on HomeScreen with a correct summary.
3. Tap the preset card. Confirm TimerScreen launches immediately (no config screen).
4. Return to HomeScreen. Long-press (or swipe) the preset. Tap Edit.
5. Confirm Workout Builder opens pre-filled with saved values. Change hang to 10s. Tap Start (do not save). Confirm timer runs with hang=10s. Return.
6. Confirm the preset on HomeScreen still shows the original hang duration (unsaved edit did not mutate the preset).
7. Long-press the preset. Tap Delete. Confirm dialog. Confirm preset is gone from the list.

**Pass condition**: One-tap launch works; edit pre-fills correctly; unsaved edit doesn't mutate stored preset; delete removes it.

---

### Scenario E — Duplicate preset name rejection

1. Save a preset named "Crimps".
2. Configure another workout. Tap "Save as Preset". Enter name "Crimps".
3. Confirm an inline error appears ("A preset with this name already exists" or equivalent).
4. Confirm no duplicate appears in the list.
5. Change name to "Crimps 2". Confirm save succeeds.

**Pass condition**: Duplicate name blocked with inline error; unique name accepted.

---

### Scenario F — Persistence across restart

1. Save at least two presets.
2. Force-quit the app (swipe away from app switcher).
3. Relaunch. Confirm both presets are present with correct names and summaries.

**Pass condition**: Presets survive a force-quit + relaunch cycle.

---

### Scenario G — Background execution and lock-screen display *(requires physical device)*

1. Start a session (use hang=10s, reps=5, sets=1 for a ~60s session).
2. Lock the screen immediately after the first HANG starts.
3. Confirm: audio start-cue is heard; after 10s the end-cue fires and vibration fires — without unlocking.
4. Unlock after the session completes. Confirm the DONE screen is shown.

**Pass condition**: All audio + vibration fire with screen locked; timer did not pause.

---

### Scenario H — Audio over silent mode *(requires physical device with ringer switched to silent)*

1. Set device ringer/silent switch to silent.
2. Start a session.
3. Confirm audio start-cue and end-cue are **still audible** at each HANG boundary.
4. Confirm vibration still fires.

**Pass condition**: Audio plays despite silent mode; vibration fires.

---

### Scenario I — Auto-pause on incoming call *(requires physical device)*

1. Start a session.
2. Call the device from another phone.
3. Confirm timer pauses automatically when the call begins.
4. End the call. Confirm the timer screen is still showing the paused state.
5. Tap Resume. Confirm timer continues.

**Pass condition**: Timer auto-pauses on call start; user resume works correctly.

---

### Scenario J — Cold start time *(requires physical device, release build)*

```bash
flutter build apk --release   # Android
flutter build ipa              # iOS (requires signing)
```

1. Install the release build on a 2020-or-newer mid-range device.
2. Force-quit the app.
3. Tap the app icon and measure time to HomeScreen visible and interactive.

**Pass condition**: Under 2 seconds.
