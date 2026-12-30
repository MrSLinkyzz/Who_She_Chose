# Who She Chose

A management game about natural selection, made in GameMaker. You are the last of your family line. There is a woman you like, you are only friends so far, and four other men have noticed her too. **For adults only.** Every character is an adult, everyone makes their own choices, and nothing is described graphically.

## Play

Open `Who_She_Chose.yyp` in GameMaker and press Run (F5).

Click a place on the town map to see what you can do there. Click, Space or Enter turns the page in a dialogue box, and number keys answer a scene. The buttons in the corner open your phone and the menus for her, the rivals, the others, you and the journal. Escape goes back one step, or pauses. F11 switches full screen. The game saves itself after every move. You can also keep up to six games of your own with Save and Load in the pause menu. Load is on the main menu too. Full screen and master volume are in Settings, on the main menu and in the pause menu.

## How it works

- Win her interest and ask her out. Once you are close and have saved enough money, ask her to marry you, and she moves in. Children come up when you are both ready.
- A game lasts 56, 112 or 168 days, with three parts to each day. Actions cost energy, and rent is due on Sundays.
- What she is drawn to (body, charm, status, care) is dealt fresh every game. Talk with her to find out.
- Conception is decided on ovulation day. Everyone who was with her in the five days before competes on timing, fertility and how much she wants him.
- She tells you her plans each day. Once she is close to a rival, some of them are lies. Follow her, look at her phone or ask Ines.
- Watching raises its own stat, which opens an arrangement with terms, inviting rivals, and giving up your chance on purpose. It also gives you a short fertility boost.
- Your phone has messages and a store. Get friendly enough with somebody, rivals included, and you can ask for their number. Then they text you now and then, and you can text them once a day. It takes no time. The phone opens by itself when a text comes, unless you ignore that person in Messages. The 2x button in a chat makes replies come twice as fast.
- Once she likes a rival enough, he asks for her number and they start to text each other. What they write gets bolder as they get closer. The text interceptor from the phone's store shows you those chats in Messages, under Hers.
- The spycam from the store adds a Spycam app to your phone. It records every time she sleeps with a rival, at his place or at hers. Some of their secret meetings are at her flat.
- Records, next to the journal, shows what two more gadgets from the store tell you: her sexual history, and whether she is pregnant, by whom and how far along. You buy each gadget separately for each woman.
- Once she likes a rival a lot, there is a chance each time they meet that she starts dating him. If you are together but not married, she can leave you for him that way, if she wants him more than she is close to you.
- Three side characters offer other ways to have an heir, at some risk.
- There are 14 endings, and doing nothing leads to some of them.

## Where things are

| Asset | What it holds |
| --- | --- |
| `scr_data` | Cast, places, weekly schedule, difficulty, what you see when spying, endings |
| `scr_scenes` | Events and their choices. Most new content goes here |
| `scr_actions` | What you can do with each part of the day |
| `scr_outcomes` | Results of watching, confronting and so on |
| `scr_engine` | The rules: heat, conception, time, saving |
| `scr_phone` | The phone's rules: numbers, messages, orders |
| `scr_texts` | What everybody writes, and what you can write back. Add new texts here |
| `scr_her_texts` | What she and the rivals write to each other. Add new exchanges here |
| `scr_history` | The sexual history that is counted for each woman, and what the two gadgets say |
| `scr_spycam` | The spycam's recordings, and what each one shows |
| `scr_store` | What the phone's store sells. The top of the file shows how to add an item |
| `scr_upgrades` | Permanent upgrades bought with Gene Points (starting traits, starting Watching and penis size): prices, saving, effects |
| `scr_ui` | Runs the interface: settings, input, what each button does |
| `scr_ui_screens` | Main menu, new game, town map, scenes, ending |
| `scr_ui_menus` | The pop-up menus |
| `scr_ui_phone` | The phone: home screen, messages, store, spycam |
| `scr_ui_kit` | Panels, buttons, text, icons |
| `Sprites/Interface` | The town, the portraits, the spycam pictures, the icons and the panel shapes |
| `Sounds` | The phone alert and the message sound. `tools/sound/make.py` makes them |
| `obj_game` | Runs the game. It is the only object, and sits in `Room1` |

You can add your own pictures for people and scenes. See `docs/IMAGES.md`. The look of the game is described in `docs/ART_STYLE.md`, and `tools/art` draws it. Credits are in `docs/CREDITS.md`.

`web/` holds the first prototype, which runs in a browser. It is no longer developed. `tools/check` checks the GML and plays simulated games without GameMaker: `npm install`, then `npm run check`.
