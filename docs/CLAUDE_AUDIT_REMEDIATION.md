# P3 Claude Audit — Remediation Tracker

Baseline reviewed: Claude audit PDF dated 26 December 2026, commit `93fe921`.
Product constraints: Android-first, PC compatibility, balanced economy, tutorial remains mandatory, zero-cost tooling, no merge without Product Owner approval.

This tracker distinguishes code changes from validation. A draft PR is not a verified fix.

## Remediation status

| # | Claude finding | Work branch / PR | Implementation status | Validation still required |
|---|---|---|---|---|
| 1 | Tutorial softlock after warteg closes | `fix/p3-tutorial-recovery` · PR #2 | Sleep is allowed after stage 1; stages 1–3 remain unchanged overnight. | Run Godot regression tests for stages 1, 2, 3; confirm Ratna remains reachable after closing. |
| 2 | Zero-money tutorial softlock | PR #2 | One emergency meal offered at stage 3 below Rp2,000, including after closing. | Reproduce Claude's careful-budget purchase sequence in runtime; confirm meal minimum price and one-time behavior. |
| 3 | Corrupt save partially mutates state | `fix/save-integrity-stacked` · PR #9 (stacked on PR #2) | Validate structure before applying state; temp write, read-back, backup and fallback paths. | Test truncated/empty files, null and wrong-type values for every field, failed rename, backup restore; confirm zero script errors. |
| 4 | P3 save directory migration | PR #9 | Stable `EmpatTahun` custom user-data directory and P3 legacy folder candidate. | Verify existing P3 save migration on Windows and Android as well as Linux. Keep Android package name/signing key unchanged. |
| 5 | Progress overwritten / lifecycle loss | PR #9 | Back up before accepting a new character; autosave on application pause and close request. | Test day-20 save → new game → sleep; Android background/resume and force-close scenarios. |
| 6 | Excessive draw calls | `perf/android-rendering-stacked` · PR #12 (stacked on PR #11) | Static Box/Sphere/Cylinder MultiMesh batching, character distance culling, tiny-part shadow reduction. | Compare same-camera draw calls and screenshots; measure frame time on a low-end Android device. Blender per-pivot character mesh consolidation remains outstanding. |
| 7 | Roommates block each other | `fix/npc-dialog-camera-stacked` · PR #10 (stacked on PR #9) | Same-dorm collision exceptions and distinct evening destinations. | Simulate every schedule transition; check both roommates reach destinations within 0.2 m. A stuck-timeout fallback remains outstanding. |
| 8 | ESC dismisses title screen | PR #10 | Title and new-day dialogs are non-dismissible by ESC; ordinary dialogs remain dismissible. | Runtime test ESC on title, creator, ordinary dialog, and work shift. |
| 9 | Dorm camera / visual readability | PR #10 | Indoor camera framing, backpack hide, help-panel contrast, slightly softer daylight. | Capture same-position before/after screenshots; requires Game Director visual approval. |
| 10 | Choices lack consequences | `fix/economy-consequences-stacked` · PR #11 (stacked on PR #10) | No free rest past midnight; time-fit checks; performance-based wages; order recall step; 9-question bank with shuffled answers. | Seven-day playtest for careful/balanced/flexible budgets. Day-8 orientation event added; seven-day economy tuning remains outstanding. |
| 11 | Walk/run animation | PR #10 | Gait phase tied to movement distance; run lean and stride amplitude. | Record side-view clips at NPC walk, player walk, and run speeds; inspect foot sliding and character-specific quality. |
| 12 | Monolithic main.gd / test gaps | Not yet implemented | Existing self-test still lives in `scripts/main.gd`. | SaveManager extracted in PR #9; test runner still lives in `scripts/main.gd`. | Extract test runner, move tests out of runtime build, and add edge-case coverage without a broad rewrite. |
| 13a | Moving pedestrian colliders | PR #10 | Pedestrian collider changed to AnimatableBody3D. | Test player contact and pedestrian path on runtime physics. |
| 13b | Android two-finger interaction | PR #10 | Direct second-finger path added for the on-screen Interact control. | Verify joystick + Interact simultaneously on physical Android hardware. |
| 13c | Sky update frequency | PR #10 | Skip redundant updates when clock/weather are unchanged and cloud transition is settled. | Profile on device to confirm the reduced updates behave correctly. |

## Draft pull requests

- PR #2 — Tutorial and zero-cash recovery: https://github.com/Bilal260424/EmpatTahun/pull/2
- PR #9 — Save integrity, migration and lifecycle (stacked on PR #2): https://github.com/Bilal260424/EmpatTahun/pull/9
- PR #10 — NPC, dialogs, camera, locomotion and touch (stacked on PR #9): https://github.com/Bilal260424/EmpatTahun/pull/10
- PR #11 — Economy consequences and quiz (stacked on PR #10): https://github.com/Bilal260424/EmpatTahun/pull/11
- PR #12 — Static geometry rendering optimization (stacked on PR #11): https://github.com/Bilal260424/EmpatTahun/pull/12
- PR #8 — Godot 4.8 headless CI workflow: https://github.com/Bilal260424/EmpatTahun/pull/8

## Release gate

Do not mark the Claude audit as resolved until:
1. All draft PRs are reviewed together against the current base branch and merged only after Product Owner approval.
2. Godot 4.8 headless tests pass on the integrated result.
3. Save migration, recovery, lifecycle and overwrite scenarios pass.
4. Seven-day economy playtests are recorded for all three budgets.
5. Draw-call and frame-time measurements are captured on a physical Android device.
6. NPC schedule, ESC, camera, locomotion and multitouch checks pass in runtime.
7. The remaining test-runner extraction under #12 and Android atmosphere profiling are completed or explicitly accepted as deferred by the Product Owner.

## Current verification limitation

Changes above were authored through GitHub source updates. No Godot executable or physical Android device was available in this work session, so none of the new runtime tests, screenshots, frame-time measurements, or platform migration tests are claimed as passed.
