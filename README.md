# Who She Chose

A text-first management game about natural selection. You are the last of your family line, the woman you live with wants a child this summer, and four other men have noticed her. **For adults only.** Every character is an adult, everyone makes their own choices, and nothing is described graphically.

## Play

Open `index.html` in a browser. There is nothing to install or build. The game saves itself in that browser. (`npm start` serves it at http://localhost:8080 if you prefer.)

## How it works

- A game lasts 28, 56 or 84 days, with three parts to each day. Actions cost energy, and rent is due on Sundays.
- What she is drawn to (body, charm, status, care) is dealt fresh every game. Talk with her to find out.
- Conception is decided on ovulation day. Everyone who was with her in the five days before competes on timing, fertility and how much she wants him.
- She tells you her plans each day. Once she is close to a rival, some of them are lies. Follow her, look at her phone or ask Ines.
- Watching raises its own stat, which opens an arrangement with terms, inviting rivals, and giving up your chance on purpose. It also gives you a short fertility boost, so watching can be a strategy.
- Three side characters offer other ways to have an heir, at some risk.
- There are 13 endings, and doing nothing leads to some of them.

## Files

| Path | What it holds |
| --- | --- |
| `js/data.js` | Cast, places, weekly schedule, what you see when spying |
| `js/scenes.js` | Events and their choices. Most new content goes here |
| `js/engine.js` | Rules, actions, endings. No page code |
| `js/ui.js`, `css/style.css` | The screen |
| `media/manifest.js` | Optional pictures, empty for now. See `docs/MEDIA.md` |

`npm test` runs the tests. `npm run balance` plays thousands of games with simple bots and prints how they ended.
