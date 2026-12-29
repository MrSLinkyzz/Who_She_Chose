# Art style

Brandon asked for this look on 29 December 2026. Everything added to the game should match it, unless Brandon asks for a change.

**In one line:** a modern anime film look, close to *Your Name* at golden hour: thin dark lines, flat colour, one hard-edged shadow, and a detailed, misty sky behind. It never copies a film, a character or a frame.

![The portraits and town](art_style.png)

## People

- **Adults only.** Every character is clearly an adult, in face, build and clothes. The men have firm jaws. No childlike faces or proportions.
- **Never sexual.** Everyone is clothed, in every picture.
- **Faces:** short and soft, and large in the frame. Mara and Tess have slimmer faces that taper to a small chin. `slim` in `portraits.mjs` sets this.
- **Proportions:** the eyes sit about halfway down the head, counting the hair. The hair stays fairly low on the crown, and the fringe stops above the eyes. `HAIR` and `UPS` in `portraits.mjs` set this for everyone.
- **Lines:** very thin, dark brown and even. Never thick, never wobbly.
- **Shading:** flat colour and one warm shadow with a hard edge. The sun is low on the left, so the shadow falls under the fringe and across the right side of the face, hair and clothes, eyes included. No pale outline round the hair, and barely any blush, except on Mara.
- **Eyes:** medium sized and simple. A flat, slightly muted iris that is darker at the top, a small pupil and one small light. The women get one small outer lash.
- **Nose and mouth:** a tiny tick for the nose and a thin curved line for a calm smile.
- **Hair:** large locks in two flat tones, a few thin lines, and three to five short warm streaks where the sun catches it. No shiny bands.
- **Earrings:** they hang behind the jaw and under the hair, so only part of each one shows. The women wear no necklaces.
- **Behind them:** gold at the horizon under a dusty blue, thin pink clouds, far hills, a sea of mist and dark treetops. The sky leans slightly toward the person's own colour. A circle with a cream rim.

| Person | Name in code | Looks | Colour |
| --- | --- | --- | --- |
| Mara | `her` | Warm chestnut hair to the shoulders, curling in at the ends, with a fringe swept to the left of the picture and one ear showing. Soft, slightly narrowed brown eyes, rosy cheeks, a wide smile, head tilted a little, black top | Pink |
| Dorian | `dorian` | Very short black hair, full beard, dark vest with orange trim | Orange |
| Victor | `victor` | Late thirties, dark swept hair, grey temples, blue eyes, suit | Slate blue |
| Eli | `eli` | Long dark hair, violet eyes, small gold earring, purple shirt | Purple |
| Jonah | `jonah` | Ginger hair and beard, round glasses, cream jumper | Green |
| Tess | `tess` | Blonde hair in a bun, blue eyes, freckles, dungarees | Apricot |
| Noor | `noor` | Dark curls, gold hoops, open smile, coral shirt with a pink collar | Teal |
| Ines | `ines` | Dark bob with a fringe, red glasses, blazer | Lime |
| Adam, the player | `you` | Short brown hair, brown eyes, light stubble, lime hoodie | Rose |

These looks are settled. Keep them the same in every new picture of the same person.

## Places

- **Sky:** the star of every picture. Natural, slightly dusty colour that fades to a warm horizon, with huge clouds and small, thin ones above them. Mist lies in the valleys.
- **Greenery everywhere:** full, round trees, hedges, meadow grass, ivy and small flowers, in layered dabs from deep shade to bright light.
- **Buildings:** cream, ochre and brick, with worn terracotta roofs and a little moss. Edges are clean and straight.
- **Water:** clear reflections, many small glints and a path of light under the sun or moon.
- **Light:** morning is gold and peach, afternoon is a clear soft blue, night is deep blue with stars, a rose horizon and warm windows. Shadows on walls are strong and flat.
- **Finish:** clean, with a soft bloom round the sun or moon. No discs of lens light, paper texture or grain.

## Adding art

The pictures are drawn by scripts in `tools/art`, so new ones come out in the same hand.

- `portraits.mjs` draws the people. To add one, add an entry to `C`.
- `town.mjs` draws the town at three times of day. Its helpers for trees, hedges, clouds, roofs and walls can be reused for new places. Do not move the buildings without also moving their hit boxes at the top of `scr_ui_screens`.
- `icons.mjs` draws the game's own icons: solid white shapes that still read at 20 pixels.
- `node build.mjs --preview` draws to `tools/art/out`. `node build.mjs` also writes the images into `spr_face` and `spr_town`. Run `npm install` in `tools/art` first.
- A new person also needs a new frame at the end of `spr_face`, added in GameMaker, and their name at the end of `global.ui_faces` in `scr_ui_kit`.

Pictures made another way, such as the optional scene art in [IMAGES.md](IMAGES.md), should follow this page too. Compare each new picture with the sheet above before adding it.
