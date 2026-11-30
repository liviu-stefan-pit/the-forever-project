# ForeverGuide probe: Durotar, Troll Warrior 1 (2026-11-29)

Output of `/fg probe` on a live client, unedited. Findings are in
`docs/FOREVER_GUIDE_ADDON_PLAN.md` §2.

Reading notes:

- **Confirmed:** map to world conversion, facing sign, `SetRotation` direction, APIs and events, minimap size.
- **Inconclusive:** the "walked north" sample (8.3 yd, about 48 degrees west of north). The facing at that
  moment is not in the report, so the cause is unknown. Position and facing pass independently.
- **Zephras Isle:** the rect is not zero. `UnitPosition` there is not tested.
- **Darkspear Islands:** not in the probe's map list.
- **Memory:** read with the probe window open and no forced garbage collection.

```text
ForeverGuide probe 0.0.1
client: 1.60.1 build 71139 toc 16001 project 18
when: 2026-11-29 19:54 UTC
player: Troll Warrior 1, Durotar / Valley of Trials
race token Troll id 8, class token WARRIOR id 1

== position (stand still)
best map: 1411 xy 0.4282, 0.6821
UnitPosition: x=-596.20 y=-4226.60 z=0.00 instance=1
GetInstanceInfo: Kalimdor type=none instanceID=1
on taxi: no, in instance: no
plan 6.1 check: map->world north=-596.20 west=-4226.59, off from UnitPosition by 0.01 yd (expect < 1)

== facing
GetPlayerFacing: exists, state ok
at open (face north): 6.2228 rad = 356.5 deg
after turning right to face east: 4.6660 rad = 267.3 deg
turn right changed facing by 270.8 deg -> facing is CCW from north (as planned)
after walking north: dX=5.50 dY=6.20 (expect dX > 0, dY ~ 0), map dy=-0.0015 (expect < 0)

== map rects: instance | GetMapWorldSize w x h | centre x,y | corner 0,0 | corner 1,1 | top, left
1411 Durotar: inst 1 | 5287.50 x 3525.00 | 45.83, -4606.25 | 1808.33, -1962.50 | -1716.67, -7250.00 | 1808.33, -1962.50
1412 Mulgore: inst 1 | 6154.17 x 4102.08 | -1784.38, -597.92 | 266.67, 2479.17 | -3835.42, -3675.00 | 266.67, 2479.17
1413 The Barrens: inst 1 | 10133.33 x 6756.25 | -1765.62, -2443.75 | 1612.50, 2622.92 | -5143.75, -7510.42 | 1612.50, 2622.92
1420 Tirisfal Glades: inst 0 | 4518.75 x 3012.50 | 2331.25, 773.96 | 3837.50, 3033.33 | 825.00, -1485.42 | 3837.50, 3033.33
1421 Silverpine Forest: inst 0 | 4200.00 x 2800.00 | 266.67, 1350.00 | 1666.67, 3450.00 | -1133.33, -750.00 | 1666.67, 3450.00
1454 Orgrimmar: inst 1 | 1402.60 x 935.42 | 1806.17, -4381.90 | 2273.88, -3680.60 | 1338.46, -5083.21 | 2273.88, -3680.60
1456 Thunder Bluff: inst 1 | 1043.75 x 695.83 | -1197.92, -5.21 | -850.00, 516.67 | -1545.83, -527.08 | -850.00, 516.67
1458 Undercity: inst 0 | 959.38 x 640.10 | 1557.89, 393.51 | 1877.95, 873.19 | 1237.84, -86.18 | 1877.95, 873.19
2521 Zephras Isle: inst 2991 | 5562.50 x 3708.33 | 3102.08, 1450.00 | 4956.25, 4231.25 | 1247.92, -1331.25 | 4956.25, 4231.25

== APIs
MenuUtil: yes (CreateContextMenu yes)
Frame:SetResizeBounds: yes, SetMinResize: no
Texture:SetRotation: yes, SetColorTexture: yes
C_Map GetMapWorldSize yes, GetWorldPosFromMapPos yes, GetPlayerMapPosition yes, CreateVector2D yes
C_QuestLog GetLogIndexForQuestID yes, IsQuestFlaggedCompleted yes, GetQuestObjectives yes, ReadyForTurnIn yes
C_PlayerInfo.GetContentDifficultyQuestForPlayer yes, GetBindLocation yes = Valley of Trials, C_TaxiMap.GetAllTaxiNodes yes
issecretvalue yes, C_EventUtils.IsEventValid yes, C_Timer.After yes, debugprofilestop yes, AddonCompartmentFrame yes
events: QUEST_ACCEPTED=yes QUEST_REMOVED=yes QUEST_TURNED_IN=yes QUEST_LOG_UPDATE=yes UNIT_QUEST_LOG_CHANGED=yes QUEST_DATA_LOAD_RESULT=yes PLAYER_LEVEL_UP=yes
events: GOSSIP_SHOW=yes GOSSIP_CLOSED=yes QUEST_DETAIL=yes QUEST_FINISHED=yes TAXIMAP_OPENED=yes TAXIMAP_CLOSED=yes HEARTHSTONE_BOUND=yes MERCHANT_CLOSED=yes TRAINER_CLOSED=yes PLAYER_REGEN_ENABLED=yes ZONE_CHANGED_NEW_AREA=yes

== screen
Minimap: 198.0 x 198.0, scale 1.00, effective 0.89, zoom 0, shape ROUND (no GetMinimapShape)
UIParent: 1536 x 864, effective scale 0.89

== arrow test
red arrow (SetRotation -90 deg, should point RIGHT): RIGHT
green arrow (should point to world north while you turn): YES, follows north

== addon
data packs registered: 6 (barrens-12-20, durotar-1-12, mulgore-1-12, silverpine-11-15, tirisfal-1-12, zephras-isle)
memory: 1519.7 KB
```
