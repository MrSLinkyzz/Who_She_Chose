# Adding pictures later

The game never needs a picture. An empty slot takes up no space, and a missing file removes itself.

1. Put the file in `media/`.
2. Add a line to `media/manifest.js`:

```js
WSC.MEDIA = {
  'portrait.her': { src: 'media/her.webp', alt: 'Mara' },
  'scene.storm': { src: 'media/storm.mp4', type: 'video', alt: 'Candles on the stairs' },
  'scene.spy.eli': { src: 'media/spy-eli.webp', alt: 'A window over the chandlery' }
};
```

Ids come in five kinds: `start`, `portrait.<person>`, `scene.<event>`, `act.<action>` and `ending.<ending>`. Run `npm run media-ids` to list them all.

For scenes about one person, add the name (`scene.spy.eli`). Without that entry the game falls back to `scene.spy`.
