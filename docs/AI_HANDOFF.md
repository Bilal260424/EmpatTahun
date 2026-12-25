# AI handoff — Empat Tahun
Baseline: P3 Babakan yang Hidup, 25 December 2026. Read README.md, docs/P3_DESIGN.md, docs/ART_DIRECTION_v0.1.md and docs/TEST_REPORT_P3.md before changing code. Check current main and branch diffs; this is a snapshot, not a substitute for source.

## Roles and workflow
- Bilal is product owner and final approver. ChatGPT/JIPI coordinates implementation and integration. Claude may review designs, code and tests; suggestions are not automatically approved. No assistant is assumed to share chat history or access.
- One task per branch from current main; avoid simultaneous edits to the same files. Use PRs, not direct main edits. Never merge without Bilal's approval. Do not commit secrets, credentials or personal data. Do not send private repository content to another service without Bilal's authorization.
- For each task record objective, scope, files, acceptance criteria, tests, known risks, and handoff. Review diffs and run tests before merging. Record actual test results, not assumed passes. Keep work within free tools and no paid API requirements.
- At end of each session update this handoff with current commit, branch, changes, remaining issues and next action. A new chat should read this file and relevant source first.

## Baseline
Godot 4.8 project; main.tscn, scripts/, assets/, art_source/, tools/. P3 is a vertical slice, not a finished four-year game. 19 NPCs, modular character models, Kos Bone and campus preview, basic needs, shopping, wardrobe, relationships, save migration, academic quiz, synthetic touch controls. See P3_DESIGN for detail. Reported 69 headless checks pass; no rendered runtime or physical-device benchmark yet. Blender lineup is not a Godot screenshot. No audio or production skeletal rig yet.

## Next work (proposed, not approved implementation)
1. Audit P3 runtime visually on PC and phone; collect screenshots and performance observations.
2. P4: character polish, skeletal animation, NPC avoidance, physical commerce interactions, original audio and mobile playtesting. Scope into small testable tasks; preserve art direction and save compatibility.
3. Later: orientation and active classes, organizations, semester progression, branching endings. Follow P3_DESIGN roadmap.

## Verification
Run godot --headless --path . --editor --import --quit then godot --headless --path . --fixed-fps 60 -- --self-test (Godot 4.8). Headless tests do not establish visual quality or actual device FPS. Document manual checks separately.

## Claude review brief
Read this file and the relevant design/source. Review the proposed change for regressions, feasibility, performance and save compatibility. Return prioritized findings with file/line references, reproduction steps and suggested tests. Do not change files or merge without owner approval. Share findings with Bilal for integration.

## Current handoff
Branch docs/ai-handoff-p3: documentation only. No gameplay changes. Next: review this handoff and choose P4 scope with Bilal.
