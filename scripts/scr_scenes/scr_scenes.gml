// Scenes: anything that stops the day and asks for a decision. Most new content goes here.
//
//   title, text: what is shown. Tokens: {her} {you} {line} {r} {w}
//   choices:     label, hint, cond (when it is offered), text, fx, run
//                check { trait, dc } rolls against a trait and then uses ok or fail
//   fx:          bond trust taste suspicion energy money body charm status care,
//                heat { rival: n }  side { woman: n }  deter { rival: days }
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
		"You spend the evening watching people watch {her}. Dorian from the gym, who carries a full keg in under one arm. Victor, her director, who came for ten minutes and has stayed for three hours. Eli, playing guitar on the stairs. Jonah, your oldest friend, who has noticed that her glass is empty before you have.",
		"Walking home, all forty metres of it, she takes your arm. \"I've stopped the pill,\" she says. \"I want a baby, {you}. I'd like it to be with you. But I'm not going to wait for you to decide what you are.\"",
		"In the hall there is a photograph of your father, and his, and his. There are no brothers or cousins. The line goes back three hundred years, and it stops at your shoes."
	],
	choices: [
		{
			label: "\"I want that too.\"",
			text: "She looks at you for a while, checking the workmanship. \"Then show me,\" she says.",
			fx: { bond: 6 }
		},
		{
			label: "\"What if I'm not sure?\"",
			text: "\"Then at least you're honest.\" She lets go of your arm to find her keys, and does not take it again.",
			fx: { trust: 8, bond: -3 }
		},
		{
			label: "\"You had a good time tonight. I liked watching you.\"",
			text: "She laughs, then sees that you mean it. \"Did you?\" she says, slowly, and files it away.",
			fx: { taste: 10, trust: 3 }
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
		"You talk until three in the morning, more honestly than you have in a year. She will not hide from you any more. She will go to who she likes, and she will come home and tell you.",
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
			hint: "No rivals near ovulation",
			text: "\"The important days.\" She thinks about it. \"All right. Those are yours, if you use them.\"",
			run: function(s) {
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
			run: function(s) { s.plan[2] = { place: "home", said: "Home", r: "", secret: false, invited: true, kind: "" }; }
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
			cond: function(s) { return s.gone == ""; },
			text: "",
			run: function(s) {
				if ((s.trust + s.bond) >= 105 || s.open) {
					s.women.tess.on = true;
					s.women.tess.blessed = true;
					return "{her} is quiet for the length of a cup of tea. \"She asked you properly,\" she says at last. \"That's more than most people do. Yes. But you come home after.\"";
				}
				wsc_fx(s, { bond: -5, trust: 4 });
				return "\"No,\" says {her}. \"God, {you}. We haven't even managed our own.\" You carry the answer back next door. Tess shrugs. \"Offer stands.\"";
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
				wsc_fx(s, { side: { noor: 5 } });
			}
		},
		{
			label: "\"Polite. And taken.\"",
			cond: function(s) { return s.gone == ""; },
			text: "\"Shame.\" She unlocks the door again, still smiling. \"I'm here every night.\"",
			fx: { bond: 2 }
		},
		{
			label: "\"Polite. And not ready.\"",
			cond: function(s) { return s.gone != ""; },
			text: "\"Fair enough.\" She unlocks the door again and squeezes your arm. \"I'm here every night.\""
		}
	]
});

wsc_add_scene("offer_ines", {
	title: "What Ines wants",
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
	text: [
		"{her} comes out of the bathroom holding it flat on her palm, like something that might fly off. \"Well,\" she says. Her voice is not working properly. \"Somebody managed it.\""
	],
	choices: [
		{
			label: "Hold her",
			text: "You hold on for a long time. Over her shoulder is the hall, and the photographs. You find you are counting days.",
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

wsc_add_scene("leaves", {
	title: "Two suitcases",
	text: [
		"She has packed by the time you get in. She did it neatly. She has left you the good pan.",
		"\"I kept waiting for you to turn up,\" {her} says. \"I don't mean tonight.\""
	],
	choices: [
		{
			label: "Ask her to stay",
			check: { trait: "care", dc: 62 },
			ok: {
				text: "You do not argue. You tell her three true things you should have said in the autumn. She sits down on a suitcase. \"One more chance,\" she says. \"I mean one.\"",
				fx: { bond: 16 }
			},
			fail: {
				text: "\"That's what you said last time,\" she says gently, and the taxi sounds its horn.",
				run: function(s) { return wsc_fx_leave(s); }
			}
		},
		{
			label: "Carry her cases down",
			text: "You put them in the boot. She kisses your cheek. It is the kindest you have been to each other in a month.",
			fx: { trust: 10, bond: 5 },
			run: function(s) { return wsc_fx_leave(s); }
		}
	]
});

wsc_add_scene("back", {
	title: "The good pan",
	text: [
		"{her} is on the step with the two suitcases. \"I'm not saying it's fixed,\" she says. \"I'm saying I'd like some eggs.\""
	],
	choices: [
		{
			label: "Make the eggs",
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
	day: 11,
	when_ok: function(s) { return wsc_available(s, "victor"); },
	text: [
		"Victor's firm holds its dinner in the old customs house. {her} wears the green dress. There is a card with your name on it at a table near the kitchens, and a card with hers beside Victor's."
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
	day: 25,
	text: [
		"It is the hottest day of the year. {her} has invited people round, and by three o'clock every man you worry about is standing in your garden with one of your beers."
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
	from_end: 9,
	text: [
		"{her} finds you in the hall, looking at the photographs. \"There isn't much of this left,\" she says. She means the summer. She means some other things too.",
		"\"I've never actually heard you say it, {you}. What do you want?\""
	],
	choices: [
		{
			label: "\"A child. With you. I want us to go on.\"",
			text: "She nods slowly. \"Then come to bed and stop looking at dead people.\"",
			fx: { bond: 12 }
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
			text: "\"No, sure,\" he says. {her} has heard it all from the stairs. \"He carried our bed up here,\" she says.",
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
			text: "Most lines end. The world is full of people anyway. You sleep better than you have in a month.",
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
			cond: function(s) { return (s.money >= 160 && (s.gone == "")); },
			hint: "$160",
			text: "You do not make a speech. She puts it on herself and holds her hand up to the light. \"It's too big,\" she says, and closes her fist around it.",
			fx: { money: -160, bond: 12, status: 2 }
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
			cond: function(s) { return (s.gone == ""); },
			text: "\"You smell of beer and virtue,\" she says, and makes room for you on the sofa.",
			fx: { bond: 4 }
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
	when_ok: function(s) { return (s.gone == ""); },
	text: [
		"Rain. No plans. {her} is on the floor in your old jumper, sorting a drawer that has not been opened since you moved in."
	],
	choices: [
		{
			label: "Get down on the floor with her",
			text: "You find the tickets from your first film, a foreign coin, and a photo of the two of you at the harbour, sunburnt and very pleased with yourselves.",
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
	when_ok: function(s) { return (s.gone == ""); },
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
	return "She raises an eyebrow at your answer, and types it. A reply comes in under a minute. \"Eight o'clock,\" she reads. \"Here.\"";
}
function wsc_can_invite(s, _arg, _choice) {
	return wsc_available(s, _choice.who) && s.rivals[$ _choice.who].heat >= 35;
}
function wsc_do_invite(s, _arg, _choice) {
	s.plan[2] = { place: "home", said: global.wsc_rivals[$ _choice.who].name + " is coming over", r: _choice.who, secret: true, invited: true, kind: "" };
}
