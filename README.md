# Who She Chose

A text-first management game about natural selection, made in GameMaker. You are the last of your family line, the woman you live with wants a child this summer, and four other men have noticed her. **For adults only.** Every character is an adult, everyone makes their own choices, and nothing is described graphically.

## Play

Open `Who_She_Chose.yyp` in GameMaker and press Run (F5).

Mouse to click and scroll, number keys to answer a scene, Page Up and Page Down to scroll, F11 for full screen, Escape to go back to the main menu. The game saves itself after every move. Full screen and master volume are in Settings on the main menu.

## How it works

- A game lasts 28, 56 or 84 days, with three parts to each day. Actions cost energy, and rent is due on Sundays.
- What she is drawn to (body, charm, status, care) is dealt fresh every game. Talk with her to find out.
- Conception is decided on ovulation day. Everyone who was with her in the five days before competes on timing, fertility and how much she wants him.
- She tells you her plans each day. Once she is close to a rival, some of them are lies. Follow her, look at her phone or ask Ines.
- Watching raises its own stat, which opens an arrangement with terms, inviting rivals, and giving up your chance on purpose. It also gives you a short fertility boost.
- Three side characters offer other ways to have an heir, at some risk.
- There are 13 endings, and doing nothing leads to some of them.

## Where things are

| Asset | What it holds |
| --- | --- |
| `scr_data` | Cast, places, weekly schedule, difficulty, what you see when spying, endings |
| `scr_scenes` | Events and their choices. Most new content goes here |
| `scr_actions` | What you can do with each part of the day |
| `scr_outcomes` | Results of watching, confronting and so on |
| `scr_engine` | The rules: heat, conception, time, saving |
| `scr_ui` | Drawing and input |
| `obj_game` | Runs the game. It is the only object, and sits in `Room1` |

Pictures are optional. See `docs/IMAGES.md`.

`web/` holds the first prototype, which runs in a browser. It is no longer developed. `tools/check` checks the GML and plays simulated games without GameMaker: `npm install`, then `npm run check`.
