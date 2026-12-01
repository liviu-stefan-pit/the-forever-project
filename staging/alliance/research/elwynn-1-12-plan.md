# elwynn-1-12: plan note (Dec 2026 rewrite)

Source of truth: `staging/alliance/plans/elwynn-1-12.json`. Research: `human-elwynn-westfall.md`. Nothing playtested.

## What changed and why

- **One route.** The old balanced/speedrun split, `@b`/`@s` steps and the balanced-only segments 08/09 are gone.
  Town stops and field trips are `group` steps (13 town stops); class, Priest and Hunter lines are their own steps.
- **Northshire** keeps every quest plus the whole Forever book chain (91741 → 92124 → 91743 → 91745 → 91752 →
  91758 → 91772). The Nibbled-On Book is a drop: the field trip says to loot every kobold. Class letters are one
  step per class (accept at McBride, hand in at the trainer), including Forever's Human Hunter letter 92479.
- **No hearth out of eastern Elwynn.** After Eastvale the route walks west on the road and hands in Rare Books
  (91777) at Brother Paxton in Northshire on the way to Goldshire. This replaces the old second Northshire visit.
- **One line for the level-10 part:** Goldshire (class quests, Hunter taming) → Stormwind (61, flight path 352,
  class chains) → back east (46, 59, Warrior 1666/1667, Warlock 1688, Rogue 2206) → the south farms (114, 88) →
  Westbrook (239/11) → top-off → the bridge into Westfall. Westbrook moved last, so the pack ends next to the
  Westfall bridge.
- **Hunter taming tips fixed:** Rockhide Boars and Young Forest Bears spawn just south of Goldshire (data 47.3,75.8
  and 45.6,76.0), Gray Forest Wolves on the east shore of Crystal Lake (58.5,63). `at` overrides point there.
- **Cut:** Hogger 176 (elite 11, now a tip only), Croaky 91740 and Elmpaw 91746 (elite), 123/147 and 184 (rare drop
  starts), 91751/91753 (profession-locked), 91738 (mechanics unknown), Stormwind errands 332-334.
- **Left to Redridge:** 97220/97222 Philmor's shipment. It would close part of the gap below, but `redridge-16-20`
  offers it to every start inside its shared Stormwind town stop, so taking it here would double the accept for
  Humans.

## Sim levels (worst case, class-less)

Northshire stop 4 ~5.1 · leaving Northshire 6.0 · Goldshire stop 6 ~6.3 · Goldshire stop 7 8.6 · Eastvale
stop 9 10.4 · Goldshire stop 10 10.8 · Stormwind 10.9 · Westbrook 11.6 → top-off to 12.0. All classes walk clean.

## Spikes and the top-off

`grind-12`: about **43 Riverpaw Outrunners** (9-10) at Forest's Edge from 11.6, worst case. The builder flags it as
over ~40. **Explained, not fixed:** no unused Elwynn quest is left that is safe and reliable. The options were
elites (Hogger, Croaky, Elmpaw), drop starts (123, 184), profession quests, and 97220, which Redridge owns. The worst-case walk counts one kill per objective; the
fields for 46 and 11 alone usually give the missing XP. If the lead wants the gap closed in data, the cleanest fix
is to give 97220/97222 a `starts` filter in Redridge's Stormwind stop and take it in this pack's Stormwind stop
(+810 XP, ~33 kills).

No other spike: every field trip is at or below the player's level (Nimsy and Goldtooth are the toughest, 6-8).

## Hand-over (top-level `handover`)

Farmer Furlbrow's camp, Westfall (60.0, 19.4), level 12.0, hearth Goldshire, flight path Stormwind. Carried: 109
(Gryan, Sentinel Hill), Rogue 2206 (Shaw), Warlock 1688 (Gakin); Westfall turns in all three. Paladin 2998 needs
level 12 and starts only in Goldshire, so the Westfall Stormwind trip walks Paladins out to Brother Wilhelm.

## Unverified

Forever book chain drop rates; Nimsy's elite status; Kobold Geomancers dropping both Rare Books; whether the three
Hunter tames can be chained without extra trips; the Hunter tips' boar/bear spots.
