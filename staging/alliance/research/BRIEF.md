# Research brief: Alliance routes, starting zones to the meeting point (Dec 2026)

Shared brief for the research agents. The game is **World of Warcraft: Forever** (the 2026 Classic-based realm
type with new quests, Skyborne race, Zephras Isle, Hall of Thanes, camping, boats). Not Classic Era, not SoD, not
Anniversary, not Wrath. When a source is about another version, say so and only use it for things Forever did not
change (classic quest order, mob levels), and only after checking our data.

## What exists

- `staging/alliance/` (read its README.md first): plans → built packs for Alliance 1-20, written in the
  *old* balanced/speedrun model. They are being rebuilt in the current Horde model: **one route**, every guide
  after a level-1 one opens with an **arrival step** per way in, shared guides use `start` filters. Read
  `docs/ROUTE_CONTINUITY.md` and `docs/ROUTE_STYLE.md` for that model, and look at
  `research/routes/horde-1-20/barrens-12-20/` + `research/playtests/barrens-plan.md` as the model of a guide
  several starts share.
- Quest data: `content/questie-db-alliance/` (quests.json keyed by id: level, reqLevel, start/end npc, objectives,
  pre/next, xp, zone). Per-zone catalogs: `staging/alliance/catalogs/<zone>.md` (generated, readable).
  `python3 -I staging/alliance/tools/build_pack.py --check staging/alliance/plans/<pack>.json` walks a plan.
- Earlier notes: `staging/alliance/research/gemini-report.md`, `data-doubts.md`.

## How to research

- Use WebSearch (standard mode first, extended for niche/fresh things) and fetch pages with WebFetch. `curl` is
  blocked in this container. Good sources: wowhead (Forever / classic pages and comments), warcrafttavern.com/forever,
  mobalytics.gg/wow-forever, icy-veins, wow.gg, classicwowforever.com, Blizzard news + hotfix posts (news.blizzard.com),
  us.forums.blizzard.com, reddit r/classicwow and Forever subs, popular free leveling guides (Joana-style, Jame's,
  RestedXP free routes, Questie/Guidelime/WoW-Pro guides), YouTube descriptions. Paid guides: only what is public.
- **Play-tested beats data, data beats guides.** Every quest id, NPC and coordinate you recommend must exist in
  `content/questie-db-alliance`. Guides contradict each other: report agreement, not one guide's word.
- Never copy guide prose. Summarise in your own words and cite URLs.
- Label each Forever-specific claim: **verified** (Blizzard post or several independent sources + our data),
  **reported** (one source / forum), **unknown**.

## What to write

One file, `staging/alliance/research/<your-file>.md`, in plain English (short sentences, tables welcome):

1. Sources read (URL, what it is, which game version, how far you trust it).
2. Recommended route for your part, hub by hub, with the level on arrival and leaving each hub, and why
   (mob levels, XP per minute, walking). Name every quest you keep **with its id from our data**, and list the
   ones to cut with the reason (elite, escort, long walk, drop rate, bugged in Forever, bad XP per minute).
3. Forever changes in your zones: new quests (ids), changed/removed quests, hotfixes, bugs, new transport,
   new class/race combos and their class quests, camping / sleeping bag / Legacy perks that matter here.
4. Exit: where your part should end (place, level, hearthstone, flight paths, quests carried), and the hand-over
   to the next part. Level spikes to avoid (see ROUTE_STYLE "Level spikes").
5. Concrete changes to the existing plan file(s) for your part: what to reorder, add, cut, with ids.
6. Open questions that only an in-game test can settle.

Do **not** edit plans, packs, tools or anything outside your one research file in this phase. Be thorough: read
several independent guides, not one. Report back a summary of at most 40 lines.
