# Character production pass — semi-realistic stylized 3D

## Status
The existing modular GLBs remain in use. This pass adjusts social animation blending and preserves accessory selections on wardrobe refresh. It does not replace the character meshes or certify their appearance. Runtime visual QA is still required.

## Target
Adult Indonesian student-life cast, believable proportions, expressive but restrained acting, readable silhouettes at third-person camera distance. Avoid plastic skin, floating accessories and identical faces.

## Chaca
Young fashionable boarding-house owner. Warm, confident, approachable. Distinctive blouse, tailored trousers, subtle brass accessories, satchel and watch. Keep the fictional design distinct from a literal likeness. Prioritize a bespoke head, hair silhouette, layered clothing and expressive face rig.

## Production order
1. Chaca: model and inspect front, side and back; test walking, greeting, talking and sitting.
2. Roommates: distinct silhouettes, faces, outfits and hair; test in the boarding house.
3. Lecturers and shopkeepers: distinct age cues, clothing and posture.
4. Player: modular hair, face and clothing; verify wardrobe persistence.
5. Export optimized GLB with consistent scale, pivots, material names and mobile budget.

## Acceptance
- No floating accessories, clipping or visible seams at normal camera distance.
- Greetings return to idle and do not override walking.
- Eyes and brows remain attached during expressions.
- Test on PC and Android; record screenshots and frame rate.
- Validate project import and integration tests before merge. Headless tests do not replace visual review.
