// Scenes: anything that stops the day and asks for a decision. Most new content goes here.
//
//   title, text: what is shown. Tokens: {her} {you} {line} {r} {w}
//   choices:     label, hint, cond (when it is offered), text, fx, run
//                check { trait, dc } rolls against a trait and then uses ok or fail
//   fx:          bond trust taste suspicion energy money body charm status care,
//                heat { rival: n }  pal { rival: n }  side { woman: n }  deter { rival: days }
//   title, text and label can have a version for each stage: text0 for friends, text1 for dating.
//   from, upto:  the stages a scene or a choice belongs to. 0 friends, 1 dating, 2 married.
//   day, from_end: fixed dates.  is_random, when_ok: may turn up on any night.
//
// Functions here must not use local variables from outside themselves. GML does not keep them.

global.wsc_scenes = {};
global.wsc_scene_ids = [];

/// @desc Adds a scene to the game.
function wsc_add_scene(_name, _scene) {
	global.wsc_scenes[$ _name] = _scene;
	array_push(global.wsc_scene_ids, _name);
}

wsc_add_scene("opening", {
	title: "The last {line}",
	text: [
		"Tess next door has finished her roof and invited the whole street to stand under it.",
		"You came because {her} said she might. You have known her since the autumn, when Jonah introduced you. She remembers your name, laughs at about half of your jokes, and lives alone in a flat by the office. You like her very much. You have not told anybody.",
		"You are not the only one. Dorian from the gym has carried a full keg in under one arm. Victor, her director, came for ten minutes and has stayed for three hours. Eli is playing guitar on the stairs. Jonah, your oldest friend, has noticed that her glass is empty before you have.",
		"In your hall at home there is a photograph of your father, and his, and his. There are no brothers or cousins. The line goes back three hundred years, and it stops at your shoes."
	],
	choices: [
		{
			label: "Fill her glass and stay to talk",
			text: "You talk until the music stops. \"You're easy to talk to,\" {her} says, as if she had only just found out. \"Come and find me some time.\"",
			fx: { bond: 6 }
		},
		{
			label: "Offer to walk her home",
			text: "It is ten minutes, and you make it last twenty. At the door she says, \"That was nice,\" and looks at you a moment longer than she needs to.",
			fx: { trust: 8, bond: 3 }
		},
		{
			label: "Stay by the wall, and watch them all try",
			text: "You see who makes her laugh, and who only thinks he does. Late on she looks across the room, straight at you, and raises her glass. She knew where you were all along.",
			fx: { taste: 10, trust: 3 }
		}
	]
});

// ----- Friends -----
wsc_add_scene("official", {
	title: "{her} and {r}",
	upto: 0,
	text: [
		"{her} wants to tell you herself, before you hear it at the Lantern. She turns her cup round twice. \"{r} and I,\" she says. \"I think it's going to be a real thing.\""
	],
	choices: [
		{
			label: "Tell her how you feel",
			check: { trait: "charm", dc: 56 },
			ok: {
				text: "It comes out in the wrong order, and it is all true. She puts the cup down. \"Why didn't you say?\" says {her}. Then: \"I need to think.\" She does not go to {r}'s that night, or the next.",
				fx: { bond: 6, trust: 5 },
				run: function(s, r) { return wsc_add_heat(s, r, -20); }
			},
			fail: {
				text: "You start in the middle and never find the beginning. \"Oh, {you},\" she says, and holds your hand for a moment. Then she goes to meet {r}.",
				run: function(s, r) { return wsc_fx_leave(s, r); }
			}
		},
		{
			label: "Say that you are happy for her",
			text: "\"I am,\" you say, and you nearly are. She hugs you for a long time. You are still her friend, and friends can wait.",
			fx: { trust: 10, bond: 4 },
			run: function(s, r) { return wsc_fx_leave(s, r); }
		}
	]
});

wsc_add_scene("rain", {
	is_random: true,
	upto: 0,
	title: "One umbrella",
	when_ok: function(s) { return (s.gone == ""); },
	text: [
		"The sky opens over the harbour. {her} runs into the same doorway as you, soaked and laughing. You have an umbrella. It is not a big one."
	],
	choices: [
		{
			label: "Give it to her and get wet",
			text: "\"Don't be stupid,\" she says, and takes your arm, and holds it over both of you. It covers nobody. You walk the whole way like that.",
			fx: { bond: 7, care: 1 }
		},
		{
			label: "Make her laugh until it stops",
			check: { trait: "charm", dc: 46 },
			ok: {
				text: "It stops after ten minutes. Neither of you mentions it for another twenty.",
				fx: { bond: 9, charm: 1 }
			},
			fail: {
				text: "You do your impression of the harbour master. The harbour master is also in the doorway.",
				fx: { bond: 3 }
			}
		},
		{
			label: "Say little, and look at her",
			text: "She wrings out her hair and pretends not to notice you looking. After a while she stops pretending.",
			fx: { taste: 6, bond: 2 }
		}
	]
});

wsc_add_scene("wardrobe", {
	is_random: true,
	upto: 0,
	title: "Four floors up",
	when_ok: function(s) { return (s.gone == ""); },
	text: [
		"{her} has bought a wardrobe. It is on the pavement. She lives on the fourth floor. \"I'll pay you in pizza,\" she says."
	],
	choices: [
		{
			label: "Carry it",
			check: { trait: "body", dc: 48 },
			ok: {
				text: "You get it up there without stopping. She says nothing at all about your arms, twice.",
				fx: { bond: 9, body: 1, energy: -12 }
			},
			fail: {
				text: "It gets stuck on the third floor with you behind it. She passes you pizza through the gap. It is, she says, the best evening she has had in weeks.",
				fx: { bond: 6, energy: -12 }
			}
		},
		{
			label: "Ring Dorian, who will do it in one go",
			text: "He does it in one go. She gives him the first slice.",
			fx: { bond: 2, taste: 3, heat: { dorian: 8 } }
		}
	]
});

wsc_add_scene("quiz", {
	is_random: true,
	upto: 0,
	title: "Quiz night",
	when_ok: function(s) { return (s.gone == ""); },
	text: [
		"The Lantern's quiz needs teams of two. Eli is already pulling out a chair for {her}. She looks round the room, and sees you."
	],
	choices: [
		{
			label: "Wave her over",
			check: { trait: "status", dc: 46 },
			ok: {
				text: "You know all the capitals, and she knows all the songs. You win a ham. You agree to share custody of the ham.",
				fx: { bond: 9, status: 1, heat: { eli: -5 } }
			},
			fail: {
				text: "You come ninth out of nine. \"We were robbed,\" says {her}, and buys you a drink.",
				fx: { bond: 5 }
			}
		},
		{
			label: "Partner Ines, and keep an eye on them",
			text: "You and Ines win easily. You could not say what any of the questions were. {her} and Eli have their heads very close together.",
			fx: { taste: 6, heat: { eli: 6 }, side: { ines: 7 } },
			run: function(s) { return wsc_learn(s, "eli"); }
		}
	]
});

wsc_add_scene("keys", {
	is_random: true,
	upto: 0,
	title: "Locked out",
	when_ok: function(s) { return (s.gone == ""); },
	text: [
		"{her} rings at eleven. Her keys are inside, and she is not. The locksmith says two hours. \"You were the first person I thought of,\" she says, and then goes quiet, as if she had heard it too."
	],
	choices: [
		{
			label: "Bring a blanket and wait with her",
			text: "You sit on the stairs and tell each other the worst things you did at school. When the locksmith comes, you are both a little sorry.",
			fx: { bond: 10, care: 1, energy: -10 }
		},
		{
			label: "Ask Tess to open the door",
			text: "Tess has it open in forty seconds and will not say where she learned. {her} is impressed by both of you.",
			fx: { bond: 4, side: { tess: 6 } }
		}
	]
});

wsc_add_scene("nudge", {
	is_random: true,
	upto: 0,
	title: "Ines has a question",
	when_ok: function(s) { return (s.gone == "" && s.bond >= 32); },
	text: [
		"Ines puts her coffee down opposite yours. \"Do you like {her},\" she says, \"or do you just happen to be standing near her all the time?\""
	],
	choices: [
		{
			label: "\"I like her. A lot.\"",
			text: "\"Good,\" says Ines. \"Then say so before somebody else does. You didn't hear it from me, but she asked what you were doing on Friday.\"",
			fx: { bond: 6, side: { ines: 3 } }
		},
		{
			label: "\"I like watching other people like her.\"",
			cond: function(s) { return s.taste >= 15; },
			text: "Ines puts her head on one side. \"That,\" she says, \"is the most interesting thing you have ever told me.\"",
			fx: { taste: 7, side: { ines: 6 } }
		},
		{
			label: "\"We're just friends.\"",
			text: "\"Of course,\" says Ines, in the voice she uses for witnesses.",
			fx: { bond: -2, side: { ines: 6 } }
		}
	]
});

// ----- Dating -----
wsc_add_scene("toothbrush", {
	is_random: true,
	from: 1, upto: 1,
	title: "The second toothbrush",
	when_ok: function(s) { return (s.gone == ""); },
	text: [
		"There is a toothbrush in your bathroom that is not yours. It is green. {her} has said nothing about it."
	],
	choices: [
		{
			label: "Clear a shelf for her",
			text: "She finds it empty, with her name on a piece of tape. By the evening it is full. You did not know that anybody owned that many small bottles.",
			fx: { bond: 9 }
		},
		{
			label: "Say nothing either",
			text: "You both say nothing, very happily, for a week.",
			fx: { bond: 4, trust: 2 }
		}
	]
});

wsc_add_scene("key", {
	is_random: true,
	from: 1, upto: 1,
	title: "A key",
	when_ok: function(s) { return (s.gone == "" && s.bond >= 50); },
	text: [
		"{her} slides something across the table under her hand. It is the key to her flat. \"In case I'm locked out,\" she says. \"Obviously.\""
	],
	choices: [
		{
			label: "Give her yours",
			text: "You take it off the ring there and then. She closes her hand around it and does not make a joke, which is how you know.",
			fx: { bond: 8, trust: 7 }
		},
		{
			label: "\"I'll only use it when you ask me to.\"",
			text: "\"I know,\" she says. \"That's why you've got it.\"",
			fx: { trust: 12 }
		},
		{
			label: "\"And if I come in when you're not alone?\"",
			cond: function(s) { return s.taste >= 25; },
			text: "She laughs, and then she looks at you, and the laugh changes into something else. \"Then I suppose you'd have to sit down,\" says {her}.",
			fx: { taste: 9, trust: 3 }
		}
	]
});

wsc_add_scene("weekend", {
	is_random: true,
	from: 1, upto: 1,
	title: "Two days off",
	when_ok: function(s) { return (s.gone == ""); },
	text: [
		"{her} has found a cabin up the coast. There is no signal, and there is one bed and a stove. \"Say yes before I read you the reviews,\" she says."
	],
	choices: [
		{
			label: "Say yes",
			hint: "$120",
			cond: function(s) { return s.money >= 120; },
			text: "The stove smokes, and it rains sideways. Nobody finds you for two days. On the way back she falls asleep on your shoulder and you miss the stop on purpose.",
			fx: { money: -120, bond: 13, trust: 5, energy: 15 }
		},
		{
			label: "\"I'm saving up for something.\"",
			text: "\"For what?\" says {her}. You say it is a surprise. She looks at you sideways for the rest of the evening, and is in a very good mood.",
			fx: { bond: 4 }
		}
	]
});

wsc_add_scene("proposal", {
	title: "The question",
	from: 1,
	text: [
		"You have the money for it: the hall, the band, and a van for her things. You have had it for days. You keep taking it out and counting it, like a man in a fairy tale.",
		"{her} is doing the crossword with her feet in your lap. \"Seven letters,\" she says. \"Promise.\""
	],
	choices: [
		{
			label: "Ask her",
			hint: "For the wedding, the hall and the move",
			cond: function(s) { return s.money >= wsc_wedding_cost(s); },
			run: function(s) {
				s.money -= wsc_wedding_cost(s);
				wsc_fx(s, { bond: 10, trust: 8 });
				wsc_push(s, "wedding");
				if (s.flags[$ "ring"] ?? false) { return "You get down on the floor, which she thinks is about the pencil. Then she sees your grandmother's ring. \"Yes,\" says {her}, before you have said anything. \"Yes. Ask me properly. Yes.\""; }
				return "You get down on the floor, which she thinks is about the pencil. \"Yes,\" says {her}, before you have finished. She writes it in the crossword. It does not fit, and she leaves it there.";
			}
		},
		{
			label: "\"Wedding's got seven letters too\"",
			hint: "Not tonight",
			text: "\"It doesn't fit with six down,\" she says. She does not look up, and she is smiling at the page.",
			fx: { bond: 1 }
		}
	]
});

wsc_add_scene("wedding", {
	title: "Married",
	from: 1,
	text: [
		"The hall is too small and the band is too loud. Tess has built an arch. Ines cries, and denies it under questioning. All four of the men you worried about have come, in good suits.",
		"The next morning a van brings {her}'s things to your house: eleven boxes of books, the wardrobe, and a plant that has never been well. She hangs a new photograph at the end of the row in the hall. It is the two of you."
	],
	choices: [
		{
			label: "Dance with her until they turn the lights off",
			text: "You carry her shoes home, and then, for the last forty metres, her. \"Hello, {line},\" she says at the door.",
			fx: { bond: 10 },
			run: function(s) { wsc_fx_marry(s); }
		},
		{
			label: "Let every one of them dance with her, and watch",
			cond: function(s) { return s.taste >= 25; },
			text: "She goes from one to the next, and over every shoulder she finds your face. \"You enjoyed that,\" she says in the dark afterwards, in your house, which is her house. It is not a question, and she is not cross.",
			fx: { bond: 6, taste: 10, trust: 5 },
			run: function(s) { wsc_fx_marry(s); }
		}
	]
});

wsc_add_scene("children", {
	title: "The other question",
	from: 1,
	text: [
		"It is late, and neither of you is asleep. You tell {her} about the photographs in the hall, and about being the last one. She is quiet for a bit.",
		"\"I'm not doing it for a wall,\" she says. \"But I've thought about it. With you, I've thought about it.\" She turns over to see your face. \"What about you?\""
	],
	choices: [
		{
			label: "\"I want that. With you.\"",
			hint: "You stop being careful",
			text: "\"Then let's,\" says {her}. Neither of you can stop grinning, and it is another hour before anybody sleeps.",
			fx: { bond: 8 },
			run: function(s) { s.trying = true; s.her.cycleKnown = true; }
		},
		{
			label: "\"Not yet.\"",
			hint: "You can talk about it again",
			text: "\"Not yet is fine,\" she says, and means it, and puts her cold feet on you.",
			fx: { trust: 4 }
		},
		{
			label: "\"I do. I'm not even sure it has to be mine.\"",
			cond: function(s) { return s.taste >= 40; },
			hint: "You stop being careful",
			text: "She props herself up on one elbow. \"Say that again,\" says {her}, slowly. You say it again. It is the same sentence, and it is a different night.",
			fx: { trust: 8, taste: 8 },
			run: function(s) { s.trying = true; s.her.cycleKnown = true; }
		}
	]
});

wsc_add_scene("spy", {
	title: "You should not be here",
	choices: [
		{ label: "Stay and watch", run: function(s, r) { return wsc_fx_watch(s, r); } },
		{ label: "Break it up", run: function(s, r) { return wsc_fx_break_up(s, r); } },
		{
			label: "Go home",
			text: "You walk back by the long road. You know what you know. The question is what kind of animal it makes you.",
			run: function(s, r) { return wsc_learn(s, r); }
		}
	]
});

wsc_add_scene("caught", {
	title: "She has seen you",
	text: [
		"{her} crosses the street straight towards you. There is no pretending that you were passing.",
		"\"How long have you been following me?\""
	],
	choices: [
		{
			label: "Tell her the truth",
			text0: "\"I like you. I didn't know how to say it.\" She is angry, and under that, not only angry. \"Then say it,\" says {her}. \"With words. From the front.\"",
			text: "\"I was scared I was losing you.\" She is angry, and under that, not only angry. \"Then talk to me. Don't hunt me.\"",
			fx: { trust: -4, suspicion: 12, bond: 1 }
		},
		{
			label: "Lie badly",
			text: "\"I was buying a lamp.\" You are not holding a lamp.",
			fx: { trust: -14, suspicion: 25, bond: -4 }
		},
		{
			label: "\"I like watching you when you don't know.\"",
			cond: function(s) { return s.taste >= 25; },
			text: "She opens her mouth, closes it. The colour comes up her neck. \"Ask me next time,\" she says, and does not say no.",
			fx: { trust: 2, suspicion: 8, taste: 6 }
		}
	]
});

wsc_add_scene("confront", {
	title: "About {r}",
	text: [
		"You wait until the plates are dry. Then you say his name, and nothing else. {her} stops moving."
	],
	choices: [
		{
			label: "Demand that she end it",
			run: function(s, r) { return wsc_fx_demand(s, r); }
		},
		{
			label: "Tell her you forgive her",
			run: function(s, r) { return wsc_fx_forgive(s, r); }
		},
		{
			label: "Tell her you want to know everything",
			hint: "Leads to an open arrangement",
			cond: function(s) { return s.taste >= 25; },
			run: function(s, r) { return wsc_fx_confess(s, r); }
		},
		{
			label: "Let it go",
			text: "\"What about him?\" she says. \"Nothing,\" you say. \"He was in town.\" She watches you put the plates away.",
			fx: { taste: 2, trust: -2 }
		}
	]
});

wsc_add_scene("terms", {
	title: "Terms",
	text: [
		"You talk until three in the morning, more honestly than you ever have. She will not hide from you any more. She will go to who she likes, and she will come back and tell you.",
		"\"So,\" she says, sitting up in the dark. \"What are the rules?\""
	],
	choices: [
		{
			label: "She is always careful with them",
			hint: "Protection. She keeps the promise more often when she trusts you",
			text: "\"Always,\" she says, and holds out a hand to shake on it, which makes you both laugh.",
			run: function(s) {
				s.open = true;
				s.terms = "careful";
			}
		},
		{
			label: "Her fertile days are yours",
			hint: "You two try for a child. No rivals near ovulation",
			text: "\"The important days.\" She thinks about it. \"You and me, then. Properly. All right. Those are yours, if you use them.\"",
			run: function(s) {
				s.trying = true;
				s.open = true;
				s.terms = "window";
				s.her.cycleKnown = true;
			}
		},
		{
			label: "No rules",
			hint: "Whatever happens, happens",
			text: "\"None?\" She lies back down very slowly. \"You know what that could mean.\" You do. That is why your heart is going like that.",
			fx: { taste: 8 },
			run: function(s) {
				s.open = true;
				s.terms = "none";
			}
		}
	]
});

wsc_add_scene("invite", {
	title: "Who is it tonight?",
	text: [
		"{her} turns her phone around in her hands. \"You choose,\" she says. \"I want to see who you'd pick.\""
	],
	choices: [
		{ label: "Dorian", who: "dorian", cond: wsc_can_invite, text: wsc_invite_text(), run: wsc_do_invite },
		{ label: "Victor", who: "victor", cond: wsc_can_invite, text: wsc_invite_text(), run: wsc_do_invite },
		{ label: "Eli", who: "eli", cond: wsc_can_invite, text: wsc_invite_text(), run: wsc_do_invite },
		{ label: "Jonah", who: "jonah", cond: wsc_can_invite, text: wsc_invite_text(), run: wsc_do_invite },
		{
			label: "Nobody. Stay in with me",
			text: "She puts the phone face down on the table. \"Good answer,\" she says.",
			fx: { bond: 3 },
			run: function(s) { s.plan[2] = { place: wsc_nest(s), said: global.wsc_places[$ wsc_nest(s)], r: "", secret: false, invited: true, kind: "" }; }
		}
	]
});

wsc_add_scene("give_way", {
	title: "Giving way",
	text: [
		"You have been turning the sentence over for days. If you say it to {her}, it cannot be unsaid.",
		"\"I want it to be {r}'s.\""
	],
	choices: [
		{
			label: "Say it",
			text: "She does not laugh, and she does not argue. She puts her hand against your face and looks for the joke, and when she cannot find it she kisses you, very hard. \"You're sure,\" she says. Three hundred years of men look down from the hall. You are sure.",
			run: function(s, r) {
				s.yielded = r;
				s.terms = "none";
				s.rivals[$ r].heat = max(85, s.rivals[$ r].heat);
				wsc_fx(s, { taste: 15, trust: 8 });
			}
		},
		{
			label: "Keep it to yourself",
			text: "You say you were thinking about dinner."
		}
	]
});

wsc_add_scene("offer_tess", {
	title: "Tess has a proposal",
	text: [
		"Tess turns off the lathe. \"I'll be plain. I'm having a kid. I've got the house, the money and the patience. I looked at clinics, and it's a catalogue of strangers.\"",
		"She wipes her hands. \"I'd rather it were someone I like. No strings, no weekends. You'd just know that it was there.\""
	],
	choices: [
		{
			label: "Say yes",
			text: "\"Right,\" says Tess, and for the first time since you met her she seems not to know where to put her hands.",
			run: function(s) {
				s.women.tess.on = true;
			}
		},
		{
			label: "Say you need to ask {her} first",
			from: 1,
			cond: function(s) { return s.gone == ""; },
			text: "",
			run: function(s) {
				if ((s.trust + s.bond) >= 105 || s.open) {
					s.women.tess.on = true;
					s.women.tess.blessed = true;
					return "{her} is quiet for the length of a cup of tea. \"She asked you properly,\" she says at last. \"That's more than most people do. Yes. But you come home after.\"";
				}
				wsc_fx(s, { bond: -5, trust: 4 });
				return "\"No,\" says {her}. \"God, {you}. We haven't got one of our own.\" You carry the answer back next door. Tess shrugs. \"Offer stands.\"";
			}
		},
		{
			label: "Say no",
			text: "\"Fair,\" says Tess, and starts the lathe again. \"Offer stands, though.\"",
			fx: { bond: 1 }
		}
	]
});

wsc_add_scene("offer_noor", {
	title: "After closing",
	text: [
		"Noor locks the Lantern's front door with you on the inside of it. \"I've been trying to work out,\" she says, \"whether you're slow or polite.\""
	],
	choices: [
		{
			label: "Kiss her",
			text: "She tastes of limes. \"Slow, then,\" she says, some time later.",
			run: function(s) {
				s.women.noor.on = true;
				wsc_past_kiss(s, s.women.noor);
				wsc_fx(s, { side: { noor: 5 } });
			}
		},
		{
			label: "\"Polite. And taken.\"",
			cond: function(s) { return s.gone == "" && s.stage > 0; },
			text: "\"Shame.\" She unlocks the door again, still smiling. \"I'm here every night.\"",
			fx: { bond: 2 }
		},
		{
			label: "\"Polite. And not ready.\"",
			cond: function(s) { return s.gone != "" || s.stage == 0; },
			text: "\"Fair enough.\" She unlocks the door again and squeezes your arm. \"I'm here every night.\""
		}
	]
});

wsc_add_scene("offer_ines", {
	title: "What Ines wants",
	text0: [
		"\"I'm her best friend,\" Ines says, to her coffee. \"So let me say this once, and you can decide that I didn't.\" She looks up. \"You look at her, and she looks at everybody. I look at you.\""
	],
	text: [
		"\"I'm her best friend,\" Ines says, to her coffee. \"So let me say this once, and you can decide that I didn't.\" She looks up. \"I think she stopped seeing you properly a while ago. I didn't.\""
	],
	choices: [
		{
			label: "Take her hand",
			text: "She turns her palm up under yours. \"This is a terrible idea,\" she says, as a lawyer, and does not move.",
			run: function(s) {
				s.women.ines.on = true;
			}
		},
		{
			label: "Pretend you did not hear",
			text: "\"Thank you,\" she says, and you cannot tell which way she means it.",
			fx: { bond: 2, side: { ines: -6 } }
		}
	]
});

wsc_add_scene("found_out", {
	title: "She knows about {w}",
	text: ["{her} is sitting at the kitchen table with nothing on it. \"{w},\" she says."],
	choices: [
		{
			label: "Admit everything",
			text: "You tell her. It takes a long time and she does not help you with it. \"I see,\" she says finally. \"So we're both just animals, then. Good to know.\"",
			fx: { bond: -14, trust: -10 },
			run: function(s) { return wsc_add_heat(s, wsc_top_rival(s), 8); }
		},
		{
			label: "Deny it",
			text: "You deny it well. That is what finishes it. She has heard you tell the truth, and it never sounds this smooth.",
			fx: { bond: -12, trust: -26 },
			run: function(s) { return wsc_add_heat(s, wsc_top_rival(s), 12); }
		},
		{
			label: "\"Then let's stop pretending. Both of us.\"",
			hint: "Open the relationship",
			cond: function(s) { return (s.taste >= 15 || s.rivals[$ wsc_top_rival(s)].known >= 2); },
			text: "There is a very long silence. \"Both of us,\" she repeats, and something in her shoulders comes down for the first time in weeks.",
			fx: { bond: -5 },
			run: function(s) {
				wsc_push(s, "terms");
			}
		}
	]
});

wsc_add_scene("positive", {
	title: "Two lines",
	text1: [
		"{her} asks you to come round, and will not say why on the phone. She is holding it flat on her palm, like something that might fly off. \"Well,\" she says. Her voice is not working properly. \"Somebody managed it.\""
	],
	text: [
		"{her} comes out of the bathroom holding it flat on her palm, like something that might fly off. \"Well,\" she says. Her voice is not working properly. \"Somebody managed it.\""
	],
	choices: [
		{
			label: "Hold her",
			text: "You hold on for a long time. You think of the hall, and the photographs. You find you are counting days.",
			fx: { bond: 10 }
		},
		{ label: "Ask whose it is", run: function(s) { return wsc_fx_ask_whose(s); } },
		{
			label: "\"Whoever's it is, I'm here.\"",
			text: "She makes a sound that is almost a laugh and gets the front of your shirt wet. \"You strange, strange man,\" she says.",
			fx: { bond: 12, trust: 12, taste: 6 }
		}
	]
});

// You are together, and she wants to be with a rival instead
wsc_add_scene("forhim", {
	title: "{her} and {r}",
	text: [
		"{her} asks you to meet her outside, which is how you know. She has your spare jumper in a bag, washed and folded.",
		"\"It's {r},\" she says. \"I didn't plan it. I kept waiting for it to stop, and it didn't.\""
	],
	choices: [
		{
			label: "Ask her to choose you",
			check: { trait: "charm", dc: 64 },
			ok: {
				text: "You do not say a word against {r}. You only say what you want, which is her. She is quiet for a long time, and then she puts the bag down. \"All right,\" says {her}. \"I'll tell him.\"",
				run: function(s, r) { return wsc_add_heat(s, r, -15); }
			},
			fail: {
				text: "She listens to all of it. \"I wish you'd said that a month ago,\" she says. She leaves the bag on the bench between you, and goes to {r}.",
				fx: { bond: -14 },
				run: function(s, r) { return wsc_fx_leave(s, r); }
			}
		},
		{
			label: "Let her go to {r}",
			text: "You tell her you understand, and some of you does. She kisses your cheek. {r} is waiting on the other side of the locks, trying not to look.",
			fx: { trust: 10, bond: -8 },
			run: function(s, r) { return wsc_fx_leave(s, r); }
		}
	]
});

wsc_add_scene("leaves", {
	title: "Two suitcases",
	title1: "The bench by the locks",
	text1: [
		"{her} asks you to meet her outside, which is how you know. She has your spare jumper in a bag, washed and folded.",
		"\"I kept waiting for you to turn up,\" she says. \"I don't mean today.\""
	],
	text: [
		"She has packed by the time you get in. She did it neatly. She has left you the good pan.",
		"\"I kept waiting for you to turn up,\" {her} says. \"I don't mean tonight.\""
	],
	choices: [
		{
			label: "Ask her to stay",
			label1: "Ask her for another chance",
			check: { trait: "care", dc: 62 },
			ok: {
				text: "You do not argue. You tell her three true things you should have said long ago. She sits down. \"One more chance,\" she says. \"I mean one.\"",
				fx: { bond: 16 }
			},
			fail: {
				text1: "\"That's what you said last time,\" she says gently. She leaves the bag on the bench between you.",
				text: "\"That's what you said last time,\" she says gently, and the taxi sounds its horn.",
				run: function(s, r) { return wsc_fx_leave(s, r); }
			}
		},
		{
			label: "Carry her cases down",
			label1: "Let her go",
			text1: "You tell her you understand, and you do. She kisses your cheek. It is the kindest you have been to each other in weeks.",
			text: "You put them in the boot. She kisses your cheek. It is the kindest you have been to each other in weeks.",
			fx: { trust: 10, bond: 5 },
			run: function(s, r) { return wsc_fx_leave(s, r); }
		}
	]
});

wsc_add_scene("back", {
	title: "The good pan",
	title0: "It is over with him",
	title1: "The spare jumper",
	text0: [
		"{her} sits down beside you on the harbour wall. \"It wasn't a real thing,\" she says. \"It turns out I kept telling him about you.\" She looks at the boats. \"I'm not saying anything. I'm only telling you that.\""
	],
	text1: [
		"{her} is on your step, wearing your spare jumper, which she must have taken back out of the bag. \"I'm not saying it's fixed,\" she says. \"I'm saying I'd like some eggs.\""
	],
	text: [
		"{her} is on the step with the two suitcases. \"I'm not saying it's fixed,\" she says. \"I'm saying I'd like some eggs.\""
	],
	choices: [
		{
			label: "Make the eggs",
			label0: "\"I'm glad you told me.\"",
			text0: "You sit there until your legs go numb. She is on her own again, and she knows exactly where you are.",
			text: "You make them badly, because your hands are shaking. She eats all of them.",
			fx: { bond: 6 },
			run: function(s) { return wsc_come_home(s); }
		}
	]
});

wsc_add_scene("result", {
	title: "The envelope",
	choices: [
		{ label: "Tell her", run: function(s) { return wsc_fx_tell_result(s); } },
		{
			label: "Burn it",
			text: "It goes up quickly. You will be the only one who knows, and you will know it every day.",
			fx: { taste: 2, trust: -2 }
		}
	]
});

wsc_add_scene("gala", {
	title: "The company dinner",
	day: 20,
	when_ok: function(s) { return wsc_available(s, "victor"); },
	text: [
		"Victor's firm holds its dinner in the old customs house. {her} wears the green dress. She got you an invitation too. There is a card with your name on it at a table near the kitchens, and a card with hers beside Victor's."
	],
	choices: [
		{
			label: "Move your card next to hers",
			check: { trait: "status", dc: 52 },
			ok: {
				text: "You do it as if it were an obvious clerical error. By dessert the chairman is asking {you} what you think, and Victor is talking to the salt.",
				fx: { bond: 8, status: 3, heat: { victor: -8 } }
			},
			fail: {
				text: "A waiter moves it back. Victor watches this with real sympathy.",
				fx: { status: -2, heat: { victor: 7 } }
			}
		},
		{
			label: "Ask her to dance",
			check: { trait: "charm", dc: 50 },
			ok: {
				text: "You are not good, but you are funny, and she laughs so hard that she has to hold on to you.",
				fx: { bond: 9, charm: 2, heat: { victor: -4 } }
			},
			fail: {
				text: "You tread on the green dress. There is a sound. Victor lends her his jacket.",
				fx: { bond: -2, heat: { victor: 8 } }
			}
		},
		{
			label: "Sit at the back and watch them",
			text: "He leans in; she tilts her head to hear. You find that you can read the whole conversation from forty feet away, and that you do not want it to end.",
			fx: { taste: 10, heat: { victor: 8 } },
			run: function(s) { return wsc_learn(s, "victor"); }
		}
	]
});

wsc_add_scene("barbecue", {
	title: "Everybody's here",
	day: 48,
	text0: [
		"It is a hot, bright Saturday. {her} says your garden is the best one in town and has invited everybody to it. By three o'clock every man you worry about is standing on your grass with one of your beers."
	],
	text: [
		"It is a hot, bright Saturday. {her} has invited people round to yours, and by three o'clock every man you worry about is standing in your garden with one of your beers."
	],
	choices: [
		{
			label: "Host it like a king",
			check: { trait: "charm", dc: 54 },
			ok: {
				text: "You know everyone's name and nobody's glass is empty. {her} leans on your shoulder in front of all of them.",
				fx: { bond: 8, charm: 2, heat: { dorian: -4, victor: -4, eli: -4, jonah: -4 } }
			},
			fail: {
				text: "You burn the first round, and then the second. Jonah takes over quietly. Everybody says how good the food is.",
				fx: { bond: -2, heat: { jonah: 7 } }
			}
		},
		{
			label: "Take on Dorian at arm wrestling",
			cond: function(s) { return wsc_available(s, "dorian"); },
			check: { trait: "body", dc: 68 },
			ok: {
				text: "It takes four minutes and something goes in your shoulder. It is worth it for the noise {her} makes.",
				fx: { bond: 7, body: 2, energy: -15, heat: { dorian: -12 } }
			},
			fail: {
				text: "It takes four seconds. He helps you up. He is nice about it.",
				fx: { energy: -10, heat: { dorian: 7 } }
			}
		},
		{
			label: "Sit back and see who she drifts towards",
			text: "",
			run: function(s) {
				var r = wsc_top_present(s);
				wsc_learn(s, r);
				wsc_fx(s, { taste: 7 });
				wsc_add_heat(s, r, 4);
				return "She gives everybody ten minutes. She gives " + global.wsc_rivals[$ r].name + " twenty-five, and touches her hair the whole time. You would have missed it if you had been busy with the grill.";
			}
		}
	]
});

wsc_add_scene("question", {
	title: "What do you want?",
	from_end: 12,
	when_ok: function(s) { return s.gone == "" || s.stage == 0; },
	text0: [
		"{her} has come to borrow a ladder. She stops in the hall and looks at the photographs, one after the other, all the way along to the gap at the end.",
		"\"You never say much about yourself, {you},\" she says. \"What do you want?\""
	],
	text: [
		"{her} finds you in the hall, looking at the photographs. \"You've been miles away all week,\" she says.",
		"\"I've never actually heard you say it, {you}. What do you want?\""
	],
	choices: [
		{
			label: "\"A child. With you. I want us to go on.\"",
			from: 1,
			text: "She nods slowly. \"So do I,\" she says. \"Then come to bed, and stop looking at dead people.\"",
			fx: { bond: 12 },
			run: function(s) { s.trying = true; }
		},
		{
			label: "\"You. I've wanted to say that for a long time.\"",
			upto: 0,
			cond: function(s) { return s.gone == ""; },
			text: "She holds on to the ladder. \"You picked a good moment,\" says {her}, \"I can't even run away.\" She does not look as if she wants to.",
			fx: { bond: 16, trust: 5 }
		},
		{
			label: "\"I want you to have the best. Even if it isn't me.\"",
			cond: function(s) { return s.taste >= 30; },
			text: "\"You really do mean that,\" she says. You cannot tell whether she is sad or thrilled. You are not sure about yourself either.",
			fx: { trust: 14, taste: 10 },
			run: function(s) { return wsc_add_heat(s, wsc_top_rival(s), 12); }
		},
		{
			label: "\"Nothing. I think I'm happy for it to end with me.\"",
			cond: function(s) { return !s.her.preg.known; },
			text: "It is the first time you have said it out loud. The sky does not fall. In the hall, nobody's expression changes.",
			fx: { trust: 8, bond: -6 },
			run: function(s) {
				s.flags.content = true;
			}
		}
	]
});

wsc_add_scene("album", {
	is_random: true,
	title: "Her mother calls",
	from: 1,
	when_ok: function(s) { return s.gone == ""; },
	text: [
		"{her} has her mother on speaker. Her mother is describing, in detail, a cousin's new baby. \"And how is {you}?\" she says, in the tone of somebody asking after a boiler."
	],
	choices: [
		{
			label: "Take the phone and be delightful",
			check: { trait: "charm", dc: 48 },
			ok: {
				text: "By the end she is laughing and has called you \"darling\". {her} mouths: how?",
				fx: { bond: 6, charm: 1 }
			},
			fail: {
				text: "You make a joke about boilers. There is a silence as long as a winter.",
				fx: { bond: -2 }
			}
		},
		{
			label: "Make tea and stay out of it",
			text: "You bring {her} a cup and rest a hand on her back while she listens. She leans into it.",
			fx: { bond: 3, care: 1 }
		}
	]
});

wsc_add_scene("storm", {
	is_random: true,
	title: "Power cut",
	text: [
		"The storm takes the lights out at nine. The whole street goes black and starts to laugh. {her} finds the candles, and then there is nothing at all to do."
	],
	from: 2,
	when_ok: function(s) { return (s.gone == ""); },
	choices: [
		{
			label: "Tell her something you never have",
			text: "You tell her about your father's last week, and about the empty chapel. She does not say anything clever. She moves over until there is no space between you.",
			fx: { bond: 9, trust: 6 }
		},
		{
			label: "Check on Tess next door",
			text: "Tess is up a ladder in the dark with a torch in her teeth. You hold the ladder. \"You're useful,\" she decides.",
			fx: { side: { tess: 9 }, bond: -1 }
		},
		{
			label: "Go to bed early",
			text: "You sleep like a stone while the rain does all the work.",
			fx: { energy: 25 }
		}
	]
});

wsc_add_scene("song", {
	is_random: true,
	title: "A new song at the Lantern",
	when_ok: function(s) { return (s.rivals.eli.heat >= 15 && wsc_available(s, "eli")); },
	text: [
		"Eli has written a new one. It is about a woman with a scar on her left knee from falling off a harbour wall. {her} fell off a harbour wall when she was nine."
	],
	choices: [
		{
			label: "Applaud louder than anybody",
			text: "You stand up to do it. Eli, for once, does not know what to do with his face. {her} hides hers in your sleeve.",
			fx: { charm: 2, bond: 4, heat: { eli: -4 } }
		},
		{
			label: "Ask her how he knows about the knee",
			text: "\"I talk to people, {you},\" she says. \"You could try it.\"",
			fx: { bond: -4, trust: -2 },
			run: function(s) { return wsc_learn(s, "eli"); }
		},
		{
			label: "Watch her listen to it",
			text: "She does not know that her lips are moving. She already knows the words.",
			fx: { taste: 7, heat: { eli: 5 } },
			run: function(s) { return wsc_learn(s, "eli"); }
		}
	]
});

wsc_add_scene("sofa", {
	is_random: true,
	title: "Jonah needs a sofa",
	from: 2,
	when_ok: function(s) { return ((s.gone == "") && wsc_available(s, "jonah")); },
	text: [
		"There is a burst pipe at the cottage. Jonah stands on your doorstep with a bag and an apologetic pie. \"It's two nights. Three at most.\""
	],
	choices: [
		{
			label: "Of course he can stay",
			text: "He does the washing-up before you have thought of it. At midnight you can hear the two of them in the kitchen, keeping their voices down so as not to wake you.",
			fx: { care: 3, bond: 2, trust: 4, heat: { jonah: 13 } }
		},
		{
			label: "Pay for a guesthouse",
			cond: function(s) { return s.money >= 90; },
			hint: "$90",
			text: "You are generous about it, and firm. He looks at you a moment longer than he needs to. He knows.",
			fx: { money: -90, heat: { jonah: -6 } }
		},
		{
			label: "Say no",
			text: "\"No, sure,\" he says. {her} has heard it all from the stairs. \"He carried all my boxes up here,\" she says.",
			fx: { bond: -6, heat: { jonah: 3 } }
		}
	]
});

wsc_add_scene("spotter", {
	is_random: true,
	title: "Free session",
	when_ok: function(s) { return wsc_available(s, "dorian"); },
	text: [
		"Dorian falls into step beside you on the harbour road. \"Come in tomorrow, on the house,\" he says. \"I mean it. Half of it is only being shown.\" He does mean it, which is the infuriating part."
	],
	choices: [
		{
			label: "Take the lesson",
			text: "He is an excellent teacher. You hurt in places you had forgotten about. \"She talks about you,\" he says as you leave, and you spend all night on that sentence.",
			fx: { body: 5, energy: -12, heat: { dorian: 4 } }
		},
		{
			label: "\"Stay away from her.\"",
			check: { trait: "body", dc: 60 },
			ok: {
				text: "He looks you over, and something in how you are standing persuades him. \"Understood,\" he says.",
				fx: { deter: { dorian: 7 } }
			},
			fail: {
				text: "\"That's up to her, mate, isn't it?\" he says. He is right, too.",
				fx: { heat: { dorian: 5 } }
			}
		}
	]
});

wsc_add_scene("offerjob", {
	is_random: true,
	title: "Victor buys you lunch",
	when_ok: function(s) { return wsc_available(s, "victor"); },
	text: [
		"Victor has a proposition. There is a position open, and it is a good one. It involves some travel. He slides the figure across the table face down, like a man in a film."
	],
	choices: [
		{
			label: "Take the money and the travel",
			text: "You are a consultant now. You spend some nights in places with identical curtains, and you do not ask yourself what he was buying.",
			fx: { money: 420, status: 7, bond: -7, heat: { victor: 10 } }
		},
		{
			label: "Turn the paper over, read it, and say no",
			text: "\"You could have started higher,\" you tell him. He almost smiles. That night {her} asks why you are in such a good mood.",
			fx: { status: 3, bond: 3, heat: { victor: -4 } }
		},
		{
			label: "\"You could just ask her. I wouldn't stop you.\"",
			cond: function(s) { return s.taste >= 25; },
			text: "It is the only time you will ever see Victor Lang lose his place in a conversation.",
			fx: { taste: 8, heat: { victor: 12 } }
		}
	]
});

wsc_add_scene("dream", {
	is_random: true,
	title: "Four in the morning",
	from: 2,
	when_ok: function(s) { return s.gone == ""; },
	text: [
		"You are awake. {her} is asleep with one hand open on the pillow. Three hundred years of men had to get this right, one after the other, and it has all come down to somebody who forgot to buy milk."
	],
	choices: [
		{
			label: "Get up and run until it is light",
			text: "The town is empty. By the lighthouse you have stopped thinking altogether.",
			fx: { body: 3, energy: -10 }
		},
		{
			label: "Write her a note",
			text: "You leave it in her coat. She does not mention it. It is still in there a week later, folded smaller.",
			fx: { bond: 5, care: 2 }
		},
		{
			label: "Decide that it does not matter",
			text: "Most lines end. The world is full of people anyway. You sleep better than you have in weeks.",
			fx: { energy: 20, trust: 1 }
		}
	]
});

wsc_add_scene("ring", {
	is_random: true,
	title: "The pawnshop window",
	text: [
		"Your grandmother's ring is in the pawnshop on Tar Street. Your father sold it the winter that nobody talked about. They want $160 for it."
	],
	choices: [
		{
			label: "Buy it back for {her}",
			from: 2,
			cond: function(s) { return (s.money >= 160 && (s.gone == "")); },
			hint: "$160",
			text: "You do not make a speech. She puts it on herself and holds her hand up to the light. \"It's too big,\" she says, and closes her fist around it.",
			fx: { money: -160, bond: 12, status: 2 }
		},
		{
			label: "Buy it back, and keep it for one day",
			upto: 1,
			cond: function(s) { return s.money >= 160; },
			hint: "$160",
			text: "You put it in the drawer with the spare keys. For the rest of the week you keep opening the drawer.",
			fx: { money: -160, status: 2 },
			run: function(s) { s.flags.ring = true; }
		},
		{
			label: "Leave it there",
			text: "It has been somebody else's for longer than it was yours.",
			fx: {}
		}
	]
});

wsc_add_scene("darts", {
	is_random: true,
	title: "Darts night",
	text: [
		"The Lantern is one short for the darts team. Noor points at you with a dart. \"You. You have an honest face and no plans.\""
	],
	choices: [
		{
			label: "Play",
			check: { trait: "charm", dc: 45 },
			ok: {
				text: "You win it on the last throw and are kissed by several fishermen. Noor puts your photo up behind the bar.",
				fx: { charm: 3, side: { noor: 9 } }
			},
			fail: {
				text: "You hit the clock. Noor laughs until she has to sit down. \"Again next week,\" she says.",
				fx: { charm: 1, side: { noor: 5 } }
			}
		},
		{
			label: "Go home to {her}",
			label1: "Go round to {her}'s",
			from: 1,
			cond: function(s) { return (s.gone == ""); },
			text: "\"You smell of beer and virtue,\" she says, and makes room for you on the sofa.",
			fx: { bond: 4 }
		},
		{
			label: "\"I have plans, actually\"",
			upto: 0,
			text: "You do not, and she knows it. \"Of course,\" says Noor. \"Give your plans my love.\"",
			fx: { side: { noor: 2 } }
		}
	]
});

wsc_add_scene("shelf", {
	is_random: true,
	title: "Tess needs another pair of hands",
	text: [
		"Tess has a two-hundred-kilo workbench and a flight of stairs. \"I've done it on my own before,\" she says. \"I didn't enjoy it.\""
	],
	choices: [
		{
			label: "Lift",
			text: "It takes an hour and most of your skin. Tess hands you a beer and studies you as if you were a decent piece of oak.",
			fx: { body: 2, energy: -12, side: { tess: 9 } }
		},
		{
			label: "Plead a bad back",
			text: "\"At your age,\" says Tess, not unkindly, and spits on her hands.",
			fx: { side: { tess: -2 } }
		}
	]
});

wsc_add_scene("ines_warn", {
	is_random: true,
	title: "Ines, off the record",
	from: 1,
	when_ok: function(s) { return (s.rivals[$ wsc_top_rival(s)].heat >= 35 && !s.open); },
	text: [
		"Ines sits down across from you without asking. \"I'm not telling you anything,\" she says. \"I'm asking whether you've been paying attention.\""
	],
	choices: [
		{
			label: "\"Who is it?\"",
			text: "",
			run: function(s) {
				var r = wsc_top_rival(s);
				wsc_learn(s, r);
				wsc_fx(s, { side: { ines: 4 } });
				return "She stirs her coffee for a long time. \"I'd ask her about " + global.wsc_rivals[$ r].name + ",\" she says. \"Kindly, if you can.\"";
			}
		},
		{
			label: "\"I have. I haven't minded as much as I should.\"",
			cond: function(s) { return s.taste >= 20; },
			text: "Ines looks at you with real professional interest. \"Does she know that?\" she says. \"Because I think it would change things.\"",
			fx: { taste: 5, trust: 4, side: { ines: 4 } }
		},
		{
			label: "\"I trust her.\"",
			text: "\"Good,\" says Ines, very evenly, and pays for both coffees.",
			fx: { trust: 5, side: { ines: 3 } }
		}
	]
});

wsc_add_scene("tidy", {
	is_random: true,
	title: "A day with nothing in it",
	from: 2,
	when_ok: function(s) { return (s.gone == ""); },
	text: [
		"Rain. No plans. {her} is on the floor in your old jumper, sorting a drawer that you had both been afraid of."
	],
	choices: [
		{
			label: "Get down on the floor with her",
			text: "You find your old school reports, which she reads aloud, the tickets from your first film, a foreign coin, and a photo of the two of you at the harbour, sunburnt and very pleased with yourselves.",
			fx: { bond: 7 }
		},
		{
			label: "Use the quiet to work",
			text: "You get ahead for once. When you look up it is dark, and she has put a plate beside you without saying so.",
			fx: { money: 80, status: 2, bond: -1 }
		}
	]
});

wsc_add_scene("nursery", {
	is_random: true,
	title: "The small room",
	from: 2,
	when_ok: function(s) { return (s.gone == "" && s.trying && s.her.preg.by == ""); },
	text: [
		"{her} is standing in the box room with a tape measure. \"I'm not doing anything,\" she says. \"I'm only measuring.\""
	],
	choices: [
		{
			label: "Hold the other end of the tape",
			text: "Two metres ten by three. She writes it on the wall in pencil, very small, and dates it.",
			fx: { bond: 8 }
		},
		{
			label: "\"Let's not get ahead of ourselves.\"",
			text: "The tape snaps back into its case. \"No,\" she says. \"Let's not.\"",
			fx: { bond: -6 }
		},
		{
			label: "\"Who do you picture, when you picture it?\"",
			cond: function(s) { return s.taste >= 20; },
			text: "She does not answer quickly enough, and you both hear it. You find that you want to ask again.",
			fx: { taste: 8, trust: 4 },
			run: function(s) { return wsc_learn(s, wsc_top_rival(s)); }
		}
	]
});

// ----- The "Who is it tonight?" choices -----
function wsc_invite_text() {
	return "She raises an eyebrow at your answer, and types it. A reply comes in under a minute. \"Eight o'clock,\" she reads. \"Here, with us.\"";
}
function wsc_can_invite(s, _arg, _choice) {
	return wsc_available(s, _choice.who) && s.rivals[$ _choice.who].heat >= 35;
}
function wsc_do_invite(s, _arg, _choice) {
	s.plan[2] = { place: wsc_nest(s), said: global.wsc_rivals[$ _choice.who].name + " is coming over", r: _choice.who, secret: true, invited: true, kind: "" };
}
