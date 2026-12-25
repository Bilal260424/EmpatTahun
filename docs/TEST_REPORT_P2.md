# P2 test report — 25 December 2026

Godot 4.8 official, headless; 48 passed, 0 failed. No rendered/device performance benchmark.

~~~text
[PASS] nine residents/vendors, eight animated traffic actors, 3D character pivots
[PASS] live character creator male preview
[PASS] creator controls fit landscape viewport
[PASS] actual hairstyle visibility and customizable material overrides
[PASS] textured surfaces use normals and public pedestrians are present
[PASS] character acceptance stores custom appearance and gender
[PASS] walk through dense kos courtyard to Ibu Chaca
[PASS] key grants access only to selected building
[PASS] wrong building access denied
[PASS] male dorm populated by male roommates
[PASS] physical route through hallway to assigned male room
[PASS] physical book pickup and carry
[PASS] walk to desk, place book and progress tutorial
[PASS] same-building roommate conversation memory
[PASS] exit to shared compound
[PASS] meal and economy retained
[PASS] part-time wage survives refinement
[PASS] motorbike traffic advances down lane
[PASS] save P1 state
[PASS] load restores appearance, dorm path and memory
[PASS] female character creator changes dorm assignment
[PASS] female player denied male residence
[PASS] female dorm populated by female roommates
[PASS] new route retains correct resident memory
[PASS] sleep at female dorm and auto-save
[PASS] smoothed movement and floor collision
[PASS] synthetic mobile touch movement
[PASS] touch release clears input
[PASS] hunger and hydration independently decay with time
[PASS] variable meal price and satiety with individual sides and drinks
[PASS] scrollable shopping dialog fits landscape viewport
[PASS] meal checkout deducts exact price and restores both needs
[PASS] Madura multi-item quantities enter persistent bag
[PASS] consumable is used from bag and raises hydration
[PASS] electronics purchases
[PASS] duplicate owned decor cannot be purchased
[PASS] insufficient funds does not alter inventory or cash
[PASS] room decoration placement isolated to assigned building
[PASS] save P2 with needs, bag and decoration
[PASS] restore needs, purchases and installed room decor
[PASS] remove and retain purchased decoration
[PASS] nine facial presets and backed name-only NPC labels
[PASS] low hydration changes expression and movement speed
[PASS] NPC cross-room routine uses corridor waypoints
[PASS] dorm has solid roof above hallway
[PASS] static meshes grouped into fewer render instances
[PASS] mobile economy graphics mode limits traffic, shadows and FPS cap
[PASS] legacy P1 save migration defaults new stats without losing cash
STATIC_BATCH_AUDIT: 254 boxes → 52 groups
SELF_TEST_RESULT: PASS
~~~

Static batching: 254 eligible box meshes replaced by 52 spatial/material MultiMesh groups (202 fewer individual render nodes for that subset). This is not measured FPS or GPU draw calls. Physics collision bodies retained.

Limitations: graphics and aesthetics not visually verified, touchscreen events synthetic, no Android/iOS exports or device FPS benchmark. Economy and character tuning are provisional.
