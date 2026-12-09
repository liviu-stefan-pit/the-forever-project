# ForeverGuide

The Forever Project's Horde leveling guide (1-60) inside **WoW: Forever 1.60.1**. It looks at your character, proposes the guide and the step
that fit, shows one thing to do at a time, and points an arrow at it. Part of
[The Forever Project](https://github.com/liviu-stefan-pit/the-forever-project).

> **Experimental.** Please report problems at https://github.com/liviu-stefan-pit/the-forever-project/issues.

## Use

- The window is there when you log in. Type `/fg`, or click the minimap button, to show or hide it.
- **Menu**: right-click the window's header or the minimap button. It has the guides and **Options** (what you skipped or put off, where to start, size, background, lock, arrow, dungeons), all in one list beside the window: **<** goes back, **x** or Esc closes it.
- **Markers.** A small arrow floats over the people (gold) and monsters (red) of the step, where the game draws a nameplate. People need friendly nameplates: the window
  offers once to turn them on. Click the step's text to hide or show the markers; **Options** switches them off.
- Steps tick by themselves when the game confirms them. Opening a window or talking to somebody never ticks anything.
- Kill and collect tasks count live, with the numbers of the quest log. A training stop ticks when you opened and closed your class trainer's list; what you buy is up to you.
- New ranks take the place of the old ones on your action bars (Menu switches it off); new abilities are offered with one click.
- **Skip** leaves a task for later. It waits under *Behind you*.
- The addon only suggests. It never changes your guide without a yes.

## Install

Copy the `ForeverGuide` folder of the zip into `World of Warcraft\_forever_\Interface\AddOns\`. It is one folder and one line in
the game's AddOns list. Coming from 0.3 or older: delete every `ForeverGuide_` folder there first, they are not used any more.

## What it does not do

No Alliance, no automatic quest accepting, nothing sent anywhere. On a client that is
not in English, setting your hearthstone and learning a flight path have to be ticked by hand.

## Icon and store images

The icon shows the guide site's F inside two sync arrows (game to site and back), on the guide site's Horde/Alliance disc. The master is
[`branding/icon.svg`](branding/icon.svg) (animated with CSS, still under *reduce motion*); everything else is
rendered from it with `node web/scripts/render-addon-icons.mjs ForeverGuide` (needs Chrome or Edge and ffmpeg).

| File | Use it for |
| --- | --- |
| `media/icon.tga` | In game: the minimap button, and the AddOns list shows it next to the name (`## IconTexture:` in the `.toc`). Ships in the zip. |
| `branding/icon-400.png` | **CurseForge** project avatar (square, 400 x 400). Also the **Wago** project icon. |
| `branding/icon-256.png` | Wago or anywhere that asks for a smaller square logo. |
| `branding/icon.gif` | **WoWInterface**: no project avatar there, so add it as the first screenshot. Also forums and Discord (256 px, animated). |
| `branding/icon.webp` | Animated, 400 px, transparent corners, for pages that take WebP. |
| `branding/icon-128.png`, `icon-64.png` | Small still versions (READMEs, link previews). |
| `branding/icon.svg` | The guide site's Addons page (a copy lives in `web/public/addons/`). |

Store sites change their size rules, so check the upload form; the 400 px PNG is the safe default.
`branding/` is left out of the release zip; only `media/` ships.

## Licence

GPL-3.0-or-later. Quest data derived from QuestieDB (GPL-3.0); see `CREDITS.md` in the repository.
