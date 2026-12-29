# Art style

Brandon asked for this look on 29 December 2026. Everything added to the game should match it, unless Brandon asks for a change.

**In one line:** a modern anime film look, in the spirit of *Your Name*: glowing skies, clean lines, bright edges of light and rich colour. It never copies a film, a character or a frame.

![The portraits and town](art_style.png)

## People

- **Adults only.** Every character is clearly an adult, in face, build and clothes. The men have firm jaws. No childlike faces or proportions.
- **Never sexual.** Everyone is clothed, in every picture.
- **Faces:** short and soft, and large in the frame. Mara and Tess have slimmer faces that taper to a small chin. `slim` in `portraits.mjs` sets this.
- **Proportions:** the eyes sit about halfway down the head, counting the hair. The hair stays fairly low on the crown, and the fringe stops above the eyes. `HAIR` and `UPS` in `portraits.mjs` set this for everyone.
- **Lines:** thin, clean and smooth, brown or a dark tint of the colour beside them. Never pure black, never wobbly.
- **Shading:** flat colour with one crisp, slightly violet shadow. A low sun behind them on the right puts a thin pale edge of light on the hair. A soft blush.
- **Eyes:** medium sized. The iris is dark at the top and glows at the bottom, with one large light and one tiny one. The women get one small outer lash.
- **Nose and mouth:** one small stroke and a touch of shade for the nose, a simple curved line for a calm smile.
- **Hair:** large locks with a crisp darker side, tips a little lighter than the roots, and a few slim points of light on the crown. No single strands.
- **Necklaces:** a chain starts and ends at the two sides of the neck, so it reads as going all the way round. Use `chain` in `portraits.mjs`.
- **Behind them:** an evening sky in the person's own colour, deep at the top and bright at the horizon, with a few stars, tall clouds lit along the edge, dark hills with tiny lights, and soft discs of light. A circle with a cream rim.

| Person | Name in code | Looks | Colour |
| --- | --- | --- | --- |
| Mara | `her` | Shoulder-length brown hair that flips out at the ends, brown eyes, teal top with a pale collar, gold necklace with a pink drop | Pink |
| Dorian | `dorian` | Very short black hair, full beard, dark vest with orange trim | Orange |
| Victor | `victor` | Late thirties, dark swept hair, grey temples, blue eyes, suit | Slate blue |
| Eli | `eli` | Long dark hair, violet eyes, small gold earring, purple shirt | Purple |
| Jonah | `jonah` | Ginger hair and beard, round glasses, cream jumper | Green |
| Tess | `tess` | Blonde hair in a bun, blue eyes, freckles, dungarees, gold necklace with a blue drop | Apricot |
| Noor | `noor` | Dark curls, gold hoops, gold necklace, open smile, coral top | Teal |
| Ines | `ines` | Dark bob with a fringe, red glasses, blazer | Lime |
| Adam, the player | `you` | Short brown hair, brown eyes, light stubble, lime hoodie | Rose |

These looks are settled. Keep them the same in every new picture of the same person.

## Places

- **Sky:** the star of every picture. Strong, deep colour that fades to a bright horizon, with huge, crisp clouds.
- **Greenery everywhere:** full, round trees, hedges, meadow grass, ivy and small flowers, in layered dabs from deep shade to bright light.
- **Buildings:** cream, ochre and brick, with worn terracotta roofs and a little moss. Edges are clean and straight.
- **Water:** clear reflections, many small glints and a path of light under the sun or moon.
- **Light:** morning is pink and gold, afternoon is vivid blue, night is deep blue with stars, a violet and pink horizon and warm windows.
- **Finish:** clean, with a gentle lens flare from the sun or moon. No paper texture or grain.

## Adding art

The pictures are drawn by scripts in `tools/art`, so new ones come out in the same hand.

- `portraits.mjs` draws the people. To add one, add an entry to `C`.
- `town.mjs` draws the town at three times of day. Its helpers for trees, hedges, clouds, roofs and walls can be reused for new places. Do not move the buildings without also moving their hit boxes at the top of `scr_ui_screens`.
- `icons.mjs` draws the game's own icons: solid white shapes that still read at 20 pixels.
- `node build.mjs --preview` draws to `tools/art/out`. `node build.mjs` also writes the images into `spr_face` and `spr_town`. Run `npm install` in `tools/art` first.
- A new person also needs a new frame at the end of `spr_face`, added in GameMaker, and their name at the end of `global.ui_faces` in `scr_ui_kit`.

Pictures made another way, such as the optional scene art in [IMAGES.md](IMAGES.md), should follow this page too. Compare each new picture with the sheet above before adding it.
