# Art style

Brandon chose this look on 29 December 2026. Everything added to the game should match it, unless Brandon asks for a change.

**In one line:** a soft, painted anime portrait look: gentle shading, detailed eyes, fine glossy hair and a warm backdrop out of focus. It never copies a film, a character or a frame.

![The portraits and town](art_style.png)

## People

- **Adults only.** Every character is clearly an adult, in face, build and clothes. The men have firm jaws. No childlike faces or proportions.
- **Never sexual.** Everyone is clothed, in every picture.
- **Faces:** short and soft, and large in the frame. Mara and Tess have slimmer faces that taper to a small chin. `slim` in `portraits.mjs` sets this.
- **Proportions:** the eyes sit about halfway down the head, counting the hair. The hair stays fairly low on the crown, and the fringe stops above the eyes. `HAIR` and `UPS` in `portraits.mjs` set this for everyone.
- **Lines:** warm dark brown, a little heavier round the outside of a shape and very fine inside it. Never pure black.
- **Shading:** soft and blended, with no hard edges. Light comes from the upper left. A soft shadow sits under the fringe and down the right side of the face, and the edge of the face is slightly rosy.
- **Eyes:** detailed. The iris goes from dark at the top to light at the bottom with fine rays, one large light and one small one. The women have a heavy upper lash line with three outer lashes. The men have a plainer, thinner one.
- **Nose, mouth and cheeks:** a small stroke and a dot of light for the nose. Soft pink lips with a small light for the women, a plain curved line for the men. The women have rosy cheeks with a few fine slanted strokes. The men have only a hint of colour.
- **Hair:** large locks filled with many fine strands, darker toward the ends, with a broken band of gold light across the crown.
- **Earrings:** they hang behind the jaw and under the hair, so only part of each one shows. The women wear no necklaces.
- **Behind them:** a dusk sky over misty hills, blurred until only soft bands of colour are left, leaning toward the person's own colour. A circle with a cream rim.

| Person | Name in code | Looks | Colour |
| --- | --- | --- | --- |
| Mara | `her` | Warm chestnut hair to the shoulders, ending in separate tapered locks of uneven length that flick in and out, with a fringe swept to the left of the picture and one ear showing. Soft, slightly narrowed brown eyes, rosy cheeks, a wide smile, head tilted a little, black top | Pink |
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

- **Sky:** slightly dusty colour that fades to a warm horizon, with huge soft-edged clouds and small thin ones above them. Mist lies in the valleys.
- **Greenery everywhere:** round trees with soft light and shade and fine leaves on top, hedges, meadow grass, ivy and small flowers.
- **Buildings:** muted cream, ochre and brick, with worn terracotta roofs and a little moss. Dark brown outlines, straight edges, and walls that turn softly into shade on the right.
- **Water:** clear reflections, many small glints and a path of light under the sun or moon.
- **Light:** morning is gold and peach, afternoon is a clear soft blue, night is deep blue with stars, a rose horizon and warm windows. A light haze lies over the hills.
- **Finish:** clean, with a soft bloom round the sun or moon. No discs of lens light, paper texture or grain.

## Adding art

The pictures are drawn by scripts in `tools/art`, so new ones come out in the same hand.

- `portraits.mjs` draws the people. To add one, add an entry to `C`.
- `town.mjs` draws the town at three times of day. Its helpers for trees, hedges, clouds, roofs and walls can be reused for new places. Do not move the buildings without also moving their hit boxes at the top of `scr_ui_screens`.
- `spycam.mjs` draws what the spycam sees. It uses the same people as `portraits.mjs`, through `bust`, and keeps them clothed. The order of its frames is `global.wsc_cam_ids` in `scr_spycam`.
- `icons.mjs` draws the game's own icons: solid white shapes that still read at 20 pixels.
- `node build.mjs --preview` draws to `tools/art/out`. `node build.mjs` also writes the images into `spr_face`, `spr_town`, `spr_phone` and `spr_spycam`. Run `npm install` in `tools/art` first.
- The phone's screen is 2:3 (472 by 708). A picture for it should be 2:3 too, 944 by 1416 or larger. `spr_phone` is the frame, drawn over the screen so its rounded edge hides the corners of the picture.
- A new person also needs a new frame at the end of `spr_face`, added in GameMaker, and their name at the end of `global.ui_faces` in `scr_ui_kit`.

Pictures made another way, such as the optional scene art in [IMAGES.md](IMAGES.md), should follow this page too. Compare each new picture with the sheet above before adding it.
