# Adding pictures later

The game never needs a picture. When a sprite with the right name exists, the game draws it. When it does not, nothing is drawn and no space is left.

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

Scene names are in `scr_scenes`, action names in `scr_actions`, and ending names in `scr_data`. If there is no picture for the person, the game uses the one for the scene. A sprite with several frames plays as an animation at ten frames a second.
