# ForeverGuide_Test

Development-only recorder for the in-game test round. Never released. Nothing in `addon/ForeverGuide` depends on it.
Player steps: `docs/FOREVER_GUIDE_INGAME_TESTS.md`. Install: `npm run addon:install`. Read: `npm run addon:results`
(both in `web/`).

## Add checks (phases 4-10)

1. Make `Checks/Phase<N>.lua` and list it at the end of `ForeverGuide_Test.toc`.
2. Call `T.add` once per check:

```lua
local _, T = ...

-- Measured, nothing for the player to do. Runs at every login, out of combat.
T.add({
    id = "p4.memory", phase = "4", title = "Memory with one guide loaded", auto = true,
    measure = function()
        local kb = T.memory()
        return kb < 700, { kb = kb }
    end,
})

-- The player does something, the addon sees it, then eyes judge it.
T.add({
    id = "p6.arrow.east", phase = "6", title = "Arrow points right",
    text = "Face north (the N of the minimap). A test arrow is on screen.",
    ask = "Does the arrow point to the right?",
    fit = function() return UnitLevel("player") >= 10 end, who = "a character of level 10 or more",
    here = function() return T.onMap(1411) end, go = "Go to Durotar first.",
    start = function(env) --[[ show the arrow ]] end,
    stop = function(env) --[[ hide it ]] end,
    measure = function(env)
        local f = GetPlayerFacing()
        if not f or math.min(f, 2 * math.pi - f) > 0.2 then return nil, nil, "Turn until you face north." end
        return true, { facing = f }
    end,
})
```

| Field | Meaning |
|---|---|
| `id` | Unique, `p<phase>.<what>`. Never reuse one for something else |
| `phase`, `title` | Text. The tester sees the title |
| `text` | What to do, in plain words, at most 6 lines of the window. Needed unless `auto` |
| `ask` | Yes / No question for what only eyes can judge. At most 2 lines |
| `measure(env)` | Called every half second while shown. `nil, nil, hint` = not yet; else `true`/`"pass"`, `false`/`"fail"` or `"info"`, and data |
| `auto` | No window: runs at every login and must answer at once |
| `fit()`, `who` | Can this character ever do it? `who` says which one is needed |
| `here()`, `go` | Is it in the right place now? `go` tells the tester where to go |
| `each` | Ask on every character. Without it, a pass on one character is enough |
| `start(env)`, `stop(env)` | Around the time on screen. `stop` also runs when the window closes. `env.mem` is free to use |

A check needs `measure`, `ask` or both. With both, Yes appears once `measure` has passed. Checks come in file order;
those that can be done in place come first.

Helpers (`Client.lua`): `T.guide()` (the addon's namespace), `T.call("C_X.Y", ...)`, `T.position()`, `T.mapRect(id)`,
`T.onMap(id)`, `T.listen(env, events, fn)`, `T.perf(fn, n)` (ms and KB of garbage a call), `T.memory()`, `T.loadAddon(name)`.

Rules:
- A check never changes the guide's progress or settings; `start` and `stop` undo each other.
- Data is capped (6000 characters a check), cleaned and stripped of the character's name. Never store another player's name.
- An error in any of these functions is recorded as `error` and the next check runs.
- Lua errors of every ForeverGuide addon go to the error log by themselves, also those a guide event handler swallows.
- Add the step to `docs/FOREVER_GUIDE_INGAME_TESTS.md` and a mock test to `tests/run.lua`.
- `ForeverGuide_TestLoadA` / `B` are empty load-on-demand addons: A is loaded out of combat, B in combat.
