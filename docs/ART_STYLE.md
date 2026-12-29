# Art style

Brandon approved this look on 29 December 2026. Everything added to the game should match it, unless Brandon asks for a change.

**In one line:** a hand-painted storybook anime look: warm, gentle and natural. It is in the spirit of classic hand-painted anime films, but never copies a film, a character or a frame.

![The approved portraits and town](art_style.png)

## People

- **Adults only.** Every character is clearly an adult, in face, build and clothes. The men have firm jaws. No childlike faces or proportions.
- **Never sexual.** Everyone is clothed, in every picture.
- **Faces:** short and soft, and large in the frame. The face nearly fills the circle.
- **Proportions:** the eyes sit about halfway down the head, counting the hair. The hair stays fairly low on the crown, and the fringe stops above the eyes. `HAIR` and `UPS` in `portraits.mjs` set this for everyone.
- **Lines:** thin and brown or a dark tint of the colour beside them. Never pure black.
- **Shading:** flat colour, one shadow tone with a barely softened edge, light from the upper left, a soft blush.
- **Eyes:** medium sized, a dark iris in two tones, one clear highlight, a simple upper lid line. The women get one small outer lash.
- **Nose and mouth:** one small stroke and a touch of shade for the nose, a simple curved line for a calm smile.
- **Hair:** painted in a few large locks, with a darker tone underneath and a few thin lines. No single strands, no shiny bands.
- **Behind them:** a washed sky and dabbed leaves in the person's own colour, inside a circle with a cream rim.

| Person | Name in code | Looks | Colour |
| --- | --- | --- | --- |
| Mara | `her` | Long brown hair, brown eyes, teal top with a pale collar | Pink |
| Dorian | `dorian` | Very short black hair, full beard, dark vest with orange trim | Orange |
| Victor | `victor` | Late thirties, dark swept hair, grey temples, blue eyes, suit | Slate blue |
| Eli | `eli` | Long dark hair, violet eyes, small gold earring, purple shirt | Purple |
| Jonah | `jonah` | Ginger hair and beard, round glasses, cream jumper | Green |
| Tess | `tess` | Blonde hair in a bun, blue eyes, freckles, dungarees | Apricot |
| Noor | `noor` | Dark curls, gold hoops, open smile, coral top | Teal |
| Ines | `ines` | Dark bob with a fringe, red glasses, blazer | Lime |
| Adam, the player | `you` | Short brown hair, brown eyes, light stubble, lime hoodie | Rose |

These looks are settled. Keep them the same in every new picture of the same person.

## Places

- **Sky:** tall white summer clouds built from many round puffs, over a clear blue.
- **Greenery everywhere:** trees, hedges, grass, ivy and small flowers, painted as layered dabs from dark to light.
- **Buildings:** cream, ochre and faded brick, with terracotta roofs. Edges are slightly uneven, as if drawn by hand. Brick and tile lines stay faint.
- **Water:** soft, broken reflections and a path of light under the sun or moon.
- **Light:** morning is pale gold, afternoon is bright and clear, night is deep blue with warm yellow windows. Never purple.
- **Finish:** a light watercolour wash. No hard gradients, no glossy effects.

## Adding art

The pictures are drawn by scripts in `tools/art`, so new ones come out in the same hand.

- `portraits.mjs` draws the people. To add one, add an entry to `C`.
- `town.mjs` draws the town at three times of day. Its helpers for trees, hedges, clouds, roofs and walls can be reused for new places. Do not move the buildings without also moving their hit boxes at the top of `scr_ui_screens`.
- `icons.mjs` draws the game's own icons: solid white shapes that still read at 20 pixels.
- `node build.mjs --preview` draws to `tools/art/out`. `node build.mjs` also writes the images into `spr_face` and `spr_town`. Run `npm install` in `tools/art` first.
- A new person also needs a new frame at the end of `spr_face`, added in GameMaker, and their name at the end of `global.ui_faces` in `scr_ui_kit`.

Pictures made another way, such as the optional scene art in [IMAGES.md](IMAGES.md), should follow this page too. Compare each new picture with the sheet above before adding it.
