# P3 — Test report
Date: 2026-12-25 | Godot 4.8.stable, GL Compatibility
Scope: local automated headless tests. No real-device or direct rendered game playtest.

## Commands
```sh
godot --headless --path . --editor --import --quit
godot --headless --path . --fixed-fps 60 -- --self-test
```

Result: 69 PASS, 0 FAIL. Import succeeded; no GDScript parse errors. Self-test exits 0.

```text
[PASS] nineteen residents/vendors/lecturers, eight animated traffic actors, 3D character pivots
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
[PASS] book transfers from suitcase to animated forearm
[PASS] book remains attached when character model is refreshed
[PASS] walk to desk, place book and progress tutorial
[PASS] same-building roommate conversation memory
[PASS] exit to shared compound
[PASS] meal and economy retained
[PASS] part-time wage survives refinement
[PASS] motorbike traffic advances down lane
[PASS] save core tutorial state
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
[PASS] save P3 with needs, bag and decoration
[PASS] restore needs, purchases and installed room decor
[PASS] remove and retain purchased decoration
[PASS] nineteen facial presets and backed name-only NPC labels
[PASS] low hydration changes expression and movement speed
[PASS] NPC cross-room routine uses corridor waypoints
[PASS] dorm has solid roof above hallway
[PASS] static meshes grouped into fewer render instances
[PASS] dedicated Chaca model and modular character garments
[PASS] unique retail signs and contiguous four-vendor street
[PASS] solid building blocks character traversal
[PASS] walk to campus gate using widened path
[PASS] campus preview has its own academic cast
CAMPUS_ROUTE_AUDIT: reached=true player=(98.44253, 0.000794, -2.018295) lecturer=(98.8, 0.0, -3.1) target=maya
[PASS] physical route from campus arrival to lecturer
[PASS] academic quiz changes persistent score and energy
[PASS] academic activity cannot be repeated same day
[PASS] return from campus to street
[PASS] purchase and equip flannel changes real model geometry
[PASS] duplicate purchases and unowned outfits rejected
[PASS] minimarket products enter inventory
[PASS] hawker purchase restores needs and builds relationship
[PASS] daily relationship cap, biography and readable journal
[PASS] save P3 wardrobe, academic history and journal
[PASS] reload P3 wardrobe, academic history and journal
[PASS] deterministic afternoon rain and local particles
[PASS] rain stays outdoors and economy mode reduces particles
[PASS] creator budget is a spending scenario, not attribute penalty
[PASS] weekly spending envelope replenishes on day eight
[PASS] mobile economy graphics mode limits traffic, shadows and FPS cap
[PASS] legacy P1 save migration defaults new stats without losing cash
STATIC_BATCH_AUDIT: 416 boxes → 94 groups
SELF_TEST_RESULT: PASS
```

## Interpretation
- Physical tests move the character through the kos courtyard, dorm and campus; a solid building blocks character travel. Not exhaustive collision coverage of every mesh/prop.
- Several commerce, quiz, and save assertions use internal action calls to test logic and do not simulate every mouse click. Touch movement and landscape UI fit are synthetic tests. The old test route was revised to avoid newly solid NPCs.
- Static batching audit: 416 compatible boxes combined into 94 groups. Reduced graphics toggles shadow, normals, traffic, particle count and target frame cap; **not** a measured GPU draw-call counter or FPS benchmark.
- Source GLBs and font imported. Blender lineup was rendered and visually inspected; no full Godot rendering test or Android/iOS export was possible here. Need to test Godot graphics, collisions and frame pacing on real PC and HP.
- Character animation uses modular pivots and parametric faces, no production skeletal rig or navigation mesh. The campus is a preview zone and PKU scores are prototype points, not a finished IPK/semester system. No romance or graduation endings implemented yet.
