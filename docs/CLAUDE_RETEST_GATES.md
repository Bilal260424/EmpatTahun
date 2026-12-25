# Claude Retest Gates — P3 Audit Remediation

Purpose: provide a repeatable verification checklist for the remediation stack before any PR is merged. This document does not claim that any test has passed.

## Test environment and evidence

Record for every run:
- Git commit SHA and branch tested.
- Godot version (must be 4.8.x) and operating system.
- Whether the run is headless, editor/runtime, emulator, or physical Android device.
- Device model, Android version, display resolution, renderer, and graphics preset when applicable.
- Exact command or manual steps, pass/fail, relevant log excerpt, and screenshot/video for visual or touch checks.

Do not mark a manual/device-only test as passed based only on a headless self-test.

## A. Tutorial recovery and economy

1. Start a new game and advance to tutorial stages 1, 2, and 3 in separate runs. Set the clock to 23:59 and sleep. Confirm the day advances to 2, the tutorial stage is preserved, and the player is not trapped at 23:59.
2. At stage 3, set cash to zero and close the warteg (test after its actual configured closing time). Confirm the emergency meal is discoverable, restores needs, advances the tutorial exactly once, and does not create negative cash.
3. After the tutorial, set cash, food, and water to zero. Sleep and verify next-day recovery, work eligibility, and no negative stats.
4. Attempt rest and every time-consuming activity with insufficient remaining minutes before 23:59. Confirm rejected actions do not grant energy, money, points, relationships, or other rewards.
5. Complete a shift with zero, one, two, and three correct orders. Verify wages match the documented performance formula and no incorrect answer grants a guaranteed base wage.
6. Run seven in-game days for each budget profile (careful, balanced, flexible). Track daily spending, food/water, work income, weekly allowance, sleep, and any point where progress becomes impossible. Confirm no permanent softlock and record remaining cash at each day boundary.

## B. Save integrity and migration

1. Save a valid P3 game, then load it. Compare profile, day/time, cash, needs, inventory, wardrobe, decorations, relationships, academic progress, tutorial stage, and zone.
2. Test malformed JSON, a non-dictionary root, missing required fields, wrong field types, nested invalid profile values, and `inventory: null`. Each must fail safely without partially mutating the active game state.
3. Create a valid backup, corrupt the primary save, and verify backup recovery. Also test when both primary and backup are invalid.
4. Test a P3 legacy save located under the prior P3 user-data directory and confirm migration to the stable save location without overwriting the source until a valid migrated save is written.
5. Start a new game while a prior save exists. Confirm the prior save is backed up and can be restored.
6. Trigger application pause and window close after gameplay has started; verify autosave. Confirm title-screen or character-creation state does not overwrite a valid save.
7. Test unsupported newer save versions and verify a clear, non-destructive error.

## C. NPC movement, schedules, and collision

1. Observe all residents/vendors through schedule transitions, including the shared evening destinations. Confirm NPCs do not remain permanently blocked behind one another or on top of a destination marker.
2. Deliberately block a roommate's route and observe the recovery behavior. Record whether the NPC replans, waits, or remains stuck. A deterministic stuck-timeout recovery is still an outstanding acceptance gate unless demonstrated in the tested commit.
3. Check roommate collision exceptions in both dorms. Confirm NPCs do not overlap visibly, jitter, or pass through walls/furniture in ways that break navigation.
4. Verify the player's interaction target remains reachable when an NPC is standing near a vendor or doorway.

## D. Dialog, camera, and character animation

1. At title screen, press Escape repeatedly. Confirm the required title overlay remains visible and cannot expose gameplay.
2. Open required new-day/orientation dialogs and press Escape. Confirm they remain until the intended action is taken. Verify ordinary dialogs still dismiss correctly.
3. Inspect the dorm camera from entrances, beds, desks, and corridors. Record any roof/wall occlusion and verify the player remains framed.
4. Compare walk and run at multiple speeds and directions, including start/stop and turning. Look for foot sliding, limb clipping, and gait phase drift. This is still procedural animation; do not treat it as production skeletal animation.
5. Inspect male and female player creator previews and actual in-game movement, not just creator thumbnails.

## E. Rendering and mobile interaction

1. Capture draw calls, visible instances, frame time, and FPS in the market/stall scene for standard and low-detail presets. Record renderer and resolution; do not infer Android performance from editor draw-call counts alone.
2. Repeat on a physical Android device. Test sustained play, thermal behavior, frame pacing, memory, and scene transitions.
3. Verify touch movement and Interact simultaneously using two fingers. Repeat with different finger order, release order, UI overlays, and device aspect ratios.
4. Verify the interact button does not steal the movement stick and that touch release always clears movement.
5. Inspect shadows, small character accessories, and culling at near/mid/far distances for visible popping or disappearing important details.

## F. CI and final acceptance

1. Run the repository's existing Godot 4.8 headless self-test and capture the complete log and exit code.
2. Run the GitHub Actions workflow from the PR branch or a test branch; record whether project import and self-test both pass.
3. Review every failed or skipped check. A skipped hardware/manual check must remain marked pending.
4. Report results grouped as: PASS, FAIL, BLOCKED, NOT TESTED. Include evidence and exact commit SHA.
5. Do not merge any PR in the remediation chain until the Product Owner explicitly approves.

## Current known limitations

- This checklist is a test plan, not test evidence.
- No physical Android benchmark or multitouch test is implied by the code changes.
- No rendered runtime screenshot/camera acceptance has been recorded here.
- The NPC stuck-timeout fallback and seven-day budget simulation remain explicit validation gaps.
- The procedural gait improvements do not replace a production skeletal rig or character-specific animation set.
- The self-test runner remains in `scripts/main.gd`; its extraction is deferred to avoid a risky untested refactor during remediation.
