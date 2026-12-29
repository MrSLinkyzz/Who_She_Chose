# Adding pictures later

New pictures should match the approved look in [ART_STYLE.md](ART_STYLE.md).

The game comes with a drawn town, portraits and icons, and never needs more. When a sprite with one of the names below exists, the game shows it. A person's picture replaces their drawn portrait everywhere, a scene's picture replaces the large portrait above the dialogue box, and an action's picture pops up over the map until you click on.

1. In GameMaker, create a sprite and name it from the table below.
2. Give it the tag `art` in the Asset Browser, so that GameMaker keeps it when it removes unused assets.

| Where | Sprite name | Example |
| --- | --- | --- |
| Title screen | `art_title` | |
| A person | `art_portrait_<name>` | `art_portrait_her`, `art_portrait_eli` |
| A scene | `art_scene_<scene>` | `art_scene_storm` |
| A scene about one person | `art_scene_<scene>_<name>` | `art_scene_spy_eli` |
| After an action | `art_act_<action>` | `art_act_cook` |
| An ending | `art_ending_<ending>` | `art_ending_dynasty` |

Scene names are in `scr_scenes`, action names in `scr_actions`, and ending names in `scr_data`. If there is no picture for the person, the game uses the one for the scene. Portraits look best square, at 512 x 512 or larger, with a round cut-out. Scenes fit a space of 900 x 440. A sprite with several frames plays as an animation at ten frames a second.
