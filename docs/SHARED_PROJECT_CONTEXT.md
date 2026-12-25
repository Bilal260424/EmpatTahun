# EmpatTahun — shared project context

This is a coordination index for Bilal, ChatGPT/JIPI and Claude. Repository source and current owner decisions take precedence. This document is a snapshot, not proof of implementation.

## Start here
Read README.md, docs/P3_DESIGN.md, docs/ART_DIRECTION_v0.1.md, docs/TEST_REPORT_P3.md and docs/AI_HANDOFF.md (initially on docs/ai-handoff-p3). Inspect current branch and recent commits before working. Never assume another AI has access to chat history. Use the repository as shared project knowledge; keep credentials and personal data out of it.

## Vision
Original Indonesian university student-life simulation, built in Godot 4.8. P3 Babakan yang Hidup is a vertical slice, not a complete four-year game. Maintain zero-cost development, original assets, and an Indonesian campus and kos atmosphere. Bilal is product owner and final approver; JIPI coordinates implementation, Claude provides independent review.

## Current priorities (owner direction)
1. Character Foundation before new maps or large gameplay expansion.
2. Audit the protagonist selection and animation pipeline: owner reports female selection still plays male animation. Reproduce and trace selection, saved state, model, skeleton, animation library and controller; do not assume the root cause. Provide regression tests for both selections.
3. Improve character art direction: owner considers current characters visually generic and AI-like. Establish a distinctive, consistent stylized 3D identity, strong silhouettes, varied faces, hair, clothing and expressive motion. Review visual references and approve a small prototype before scaling.
4. Develop two protagonist bases and Ibu Chaca (young, fashionable kos entrepreneur), then roommates, lecturers and other NPCs. Preserve the owner's intended character identities. Avoid treating gender as a gameplay ability difference; support appropriate animation variants without stereotypes.

## Known baseline and limitations
P3 documentation reports 19 named NPCs and 69 headless checks passing. This does not establish visual quality or real-device performance. Blender lineup is not a runtime screenshot. Verify current source and rerun tests before making claims. No production skeletal rig was reported in the initial handoff.

## Review and workflow
Work on focused branches, not directly on main. Get owner approval for major changes and merges. Record objective, scope, changed files, tests actually run, limitations, screenshots or runtime evidence, and next action. Review save compatibility and mobile performance. Claude review is advisory; JIPI should validate findings against source. Never claim tests passed unless executed.

## Outstanding
- Claude's testing report was linked in chat but its contents have not been reviewed. Obtain an accessible copy and validate findings.
- Character animation bug and visual redesign remain unresolved.
- Character bible, visual prototype and acceptance criteria need owner review.
- Repository visibility and any changes since P3 must be checked; do not assume public access.

## Suggested documentation
Maintain this index, AI_HANDOFF.md, art direction, character bible, bug tracker and development log as needed. Record review reports with reproduction steps and evidence. Keep design proposals distinct from approved decisions. Update handoff at session end with branch, commit, actual tests, unresolved issues and next task.
