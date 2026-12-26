# Empat Tahun — Creative reset (proposal, not implemented)

## North star
A third-person student-life sandbox in fictional Bogor. The player lives four years, not a checklist of four years. A memorable day combines a class commitment, a person with their own plans, and a choice about time or money.

## Reference translation
- Bully: readable third-person traversal, school timetable, social hubs, short playable classes and consequences for skipping. No copied missions, characters, maps or violence.
- Stardew Valley: predictable routines, relationship scenes unlocked through meaningful shared experiences, seasonal changes and a home that grows with the player. No daily gift treadmill.
- Warung Life Simulator: intimate Indonesian retail, local food and prices, street sounds, rain, kos life and informal conversations. Avoid generic city dressing.
- Own identity: Bogor student neighborhood, wet concrete, tiled roofs, narrow but navigable streets, angkot-inspired fictional transit, campus organizations and commuter life.

## Visual reset
The existing P3 lineup is a render of modular models, not the final target. The repeated head and clothing construction reads as toy-like. Establish a single art benchmark before multiplying assets:
1. Chaca: bespoke adult silhouette, sculpted face and hair, layered ochre blouse and tailored trousers, grounded hands and feet, understated accessories. Front/side/back and gameplay-distance approval.
2. Two roommates with genuinely different face shapes, posture, hair and outfits. Avoid recolors as substitutes for identity.
3. Shared rig and animation vocabulary: idle, walk, turn, greet, sit, talk, carry. Test foot contact, hand placement, clipping and facial readability.
4. World: coherent stylized 3D, controlled shape language, subtle surface wear, readable signs attached to buildings, shaded walkways and varied storefronts. No floating labels or decorative clutter blocking routes.
5. Lighting: warm overcast Bogor daylight, cool rain, warm interiors; consistent materials and restrained contrast. UI should feel like a student agenda, not a dashboard of badges.

## Playable first-week slice
Day 1: arrive, meet Chaca, unpack, choose a meal and meet a roommate. Teach through actions; allow recovery if shops close.
Day 2: attend an introductory class, learn a mechanic through a short activity, choose study or a social invitation.
Day 3: first group task; coordinate roles with a roommate or classmate. Follow through on a promise.
Day 4: organization open house; choose to join, observe or leave. A small task has a visible outcome.
Day 5: rain changes routes and routines; find shelter, meet someone naturally, or take transit.
Day 6: part-time shift and optional hangout; spending and time trade-offs, no mandatory grind.
Day 7: review the week in a diary, see consequences and preview next week. Never punish a missed optional scene permanently.

## Systems
- NPC schedules: location, availability, activity and relationship memory; readable hints rather than omniscience. Distinct preferences and boundaries; no friendship points for spam.
- Academic: schedule, attendance, task deadlines, group work, study and feedback. Grades reflect preparation and choices, not arbitrary quizzes alone.
- Economy: food, transport, work and discretionary spending. Housing/tuition assumptions explicit. Ensure recovery paths and no softlocks.
- Social: acquaintance -> friend -> trusted friend via scenes and actions; optional romance only with consent. No single morality score.
- Progression: orientation, general studies, department, projects, internship, graduation. Endings combine academic, social, wellbeing and experience.
- Save: preserve migration and backups; test interrupted writes and Android suspend/resume before expansion.

## Delivery gates
A. Audit and stabilize: reproduce Claude audit issues; test tutorial recovery, economy, save integrity and mobile performance. Do not merge stacked fixes blindly.
B. Visual vertical slice: one finished Chaca, two roommates, one street and one dorm room. Capture real Godot gameplay screenshots and measure Android frame time; no concept render presented as gameplay.
C. First week: implement day-by-day loop and playtest choices, NPC schedules, recovery and touch controls.
D. Semester: expand only after first week is enjoyable; then add organization, department and internship systems.

## Acceptance
No claim of completion without a playable build, actual screenshots, regression results and device testing. Keep PC support and Android-first performance. Preserve original saves and use separate branches for risky work. No paid tools required; no merge without owner approval.
