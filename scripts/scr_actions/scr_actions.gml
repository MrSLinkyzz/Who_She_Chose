// Everything the player can do with a part of the day.
//
//   wsc_add_action(name, place, label, hint, options)
//   place: one from scr_data, "her" (where she lives) or "with" (where she is now)
//   options: cost (energy), money, phases (0 morning, 1 afternoon, 2 evening), cond (when offered),
//            run (returns the text to show, or "" if it opened a scene),
//            free (takes no time), odds and odds_text (chance shown in the hint),
//            need (returns why it cannot be done yet, or ""), label0 and label1 (for friends, for dating), side (time with a side character)

global.wsc_action_list = {};
global.wsc_action_ids = [];

/// @desc Adds an action to the game, filling in whatever the options leave out.
function wsc_add_action(_name, _place, _label, _hint, _options) {
	var _action = {
		name: _name, place: _place, label: _label, hint: _hint,
		cost: 0, money: 0, phases: [0, 1, 2], free: false, side: "",
		cond: wsc_always, run: wsc_nothing, odds: wsc_nothing, has_odds: false, odds_text: "to make him back off", need: wsc_nothing
	};
	var _keys = struct_get_names(_options);
	for (var _i = 0; _i < array_length(_keys); _i++) {
		_action[$ _keys[_i]] = _options[$ _keys[_i]];
	}
	_action.has_odds = struct_exists(_options, "odds");
	global.wsc_action_list[$ _name] = _action;
	array_push(global.wsc_action_ids, _name);
}
function wsc_always(s) { return true; }
function wsc_nothing(s) { return ""; }

wsc_add_action("love", "her", "Take her to bed", "Your chance at an heir", {
	cost: 18,
	phases: [2],
	label1: "Stay the night",
	cond: function(s) { return wsc_her_home(s) && s.stage > 0; },
	run: function(s) {
		var top = s.rivals[$ wsc_top_rival(s)].heat;
		var p = wsc_clamp(((0.42 + (s.bond / 190) + ((wsc_your_pull(s) - 42) / 130)) - (top / 420)) + (s.boost > 0 ? 0.08 : 0), 0.08, 0.96);
		// Once she knows what she would be missing
		var more = wsc_clamp(p + wsc_size_bonus(s), 0.08, 0.96);
		var roll = wsc_rnd(s);
		s.lastTouch = s.day;
		if (roll > more) {
			wsc_fx(s, { bond: 1 });
			wsc_past_kiss(s, s.her);
			return wsc_pick(s, [
				"\"Not tonight,\" {her} says, and means it kindly. You read beside her until she falls asleep on your arm.",
				"She kisses you like somebody closing a book at a good place to stop. \"Tomorrow,\" she says."
			]);
		}
		s.flags.content = false;
		if (s.her.preg.by == "") { array_push(s.her.encounters, { by: "you", day: s.day, v: wsc_virility(s) * (s.trying ? 1 : 0.06) }); }
		// Until you are trying for a child, you are careful
		wsc_past_sex(s, s.her, "you", s.trying || s.her.preg.known);
		s.lastLove = s.day;
		wsc_fx(s, { bond: 3 });
		if (roll > p) {
			return wsc_pick(s, [
				"\"I was going to say not tonight,\" says {her}, \"and then I remembered last time.\" She takes the book out of your hands and puts it on the floor.",
				"She is tired, and she says so, and then she gives you a slow look and changes her mind. In the morning she is late, and does not mind at all."
			]);
		}
		if (s.boost > 0) { return "There is something in you tonight that was not there before. {her} feels it, and pulls back to look at you. \"Where did you come from?\" she says. You do not tell her. You turn off the lamp."; }
		return wsc_pick(s, [
			"She meets you halfway across the room. The lamp goes over and nobody picks it up. Afterwards she lies with her head on your chest, listening to whatever is in there.",
			"It is slow and familiar, and then all at once it is not familiar at all. \"Hello,\" she says afterwards, as if you had been away.",
			"You leave a trail of clothes up the stairs like a bad detective story. She laughs until you give her a reason to stop."
		]);
	}
});

wsc_add_action("talk", "her", "Talk with her", "Learn what she wants", {
	cost: 8,
	label0: "Drop in for a chat",
	cond: wsc_her_home,
	run: function(s) {
		s.lastTouch = s.day;
		wsc_fx(s, { bond: 3 + (s.you.care / 40), trust: 3 });
		var order = wsc_wants_order(s);
		var n = array_length(s.her.wants);
		if (n < 2) {
			array_push(s.her.wants, order[n]);
			return struct_get({
				body: "She tells you about a man on a ferry who lifted a stranger's motorbike off a child. She has told you before. Her eyes still go wide at the same part.",
				charm: "She tells you what she missed when she was with the last one: being surprised. \"He was so sensible,\" she says. \"I used to laugh on my own.\"",
				status: "She talks about her mother counting coins on the kitchen table. \"I never want to be frightened of the post,\" she says.",
				care: "\"Do you know what I like?\" she says. \"When somebody remembers. Not flowers. When I say a thing once and somebody remembers it.\""
			}, order[n]) + ((n > 0) ? " That matters to her as well: " : " You think that is the thing she is drawn to most: ") + string_lower(global.wsc_traits[$ order[n]].name) + ".";
		}
		if (s.stage == 0) {
			return wsc_pick(s, [
				"You stay for one cup of tea and leave three hours later.",
				"She shows you the view from her fire escape, which is of another fire escape. You both think it is very funny.",
				"She tells you about her day, and you ask the second question, the one after \"how was it\"."
			]);
		}
		if (!s.her.cycleKnown) {
			s.her.cycleKnown = true;
			return "She shows you the calendar on the inside of the bathroom cupboard, with some days ringed in pencil. \"Those are the days to be careful,\" says {her}. \"Or not careful. One day.\"";
		}
		return wsc_pick(s, [
			"You talk about nothing for two hours. It is the best nothing you have had in weeks.",
			"She tells you about her day, and you ask the second question, the one after \"how was it\".",
			"You argue happily about where you will both live when you are eighty."
		]);
	}
});

wsc_add_action("askout", "her", "Ask her out", "To be more than friends", {
	cost: 6,
	odds: wsc_ask_odds,
	odds_text: "that she says yes",
	cond: function(s) { return wsc_her_home(s) && s.stage == 0; },
	need: function(s) { return (s.bond < WSC_ASK_AT) ? "Interest " + string(floor(s.bond)) + " of " + string(WSC_ASK_AT) : ""; },
	run: wsc_fx_ask_out
});

wsc_add_action("propose", "her", "Ask her to marry you", "She will move in with you", {
	cost: 0,
	free: true,
	cond: function(s) { return wsc_her_home(s) && s.stage == 1; },
	need: function(s) {
		if (s.bond < WSC_WED_AT) { return "Closeness " + string(floor(s.bond)) + " of " + string(WSC_WED_AT); }
		return (s.money < wsc_wedding_cost(s)) ? "You need $" + string(wsc_wedding_cost(s)) : "";
	},
	run: function(s) {
		s.lastTouch = s.day;
		wsc_push(s, "proposal");
		return "";
	}
});

wsc_add_action("children", "her", "Talk about children", "Whether you both want them", {
	cost: 6,
	cond: function(s) { return wsc_her_home(s) && s.stage > 0 && !s.trying && s.her.preg.by == ""; },
	need: function(s) {
		var _at = (s.stage == 2) ? 40 : 62;
		return (s.bond < _at) ? "Closeness " + string(floor(s.bond)) + " of " + string(_at) : "";
	},
	run: function(s) {
		s.lastTouch = s.day;
		wsc_push(s, "children");
		return "";
	}
});

wsc_add_action("join", "with", "Join her", "Time together. A rival there gets less of it", {
	cost: 10,
	cond: wsc_she_is_out,
	run: function(s) {
		var p = s.plan[s.phase];
		s.lastTouch = s.day;
		wsc_fx(s, { bond: 3 + (s.you.charm / 40) });
		if (p.r != "") {
			// He still gets his talk, and nothing more
			var r = p.r;
			p.kind = "talk";
			wsc_add_heat(s, r, -3);
			return "You pull up a chair, or what passes for one. " + global.wsc_rivals[$ r].name + " is there as well, and is very polite about it. {her} talks to both of you. By the end she is mostly talking to you.";
		}
		return wsc_pick(s, [
			"\"Oh, good,\" says {her} when she sees you, and moves her bag off the seat.",
			"You were only passing. She was only about to leave. You are both still there an hour later.",
			"She is trying to choose between two things. You pick the wrong one, and it makes the choice easier for her."
		]);
	}
});

wsc_add_action("cook", "her", "Cook for her", "Bond and care", {
	cost: 12,
	money: 15,
	phases: [2],
	cond: wsc_her_home,
	run: function(s) {
		s.lastTouch = s.day;
		wsc_train(s, "care", 3);
		wsc_fx(s, { bond: 4 + (s.you.care / 30) });
		return wsc_pick(s, [
			"You make the thing with the lemons. She eats standing up, straight from the pan, and that is a compliment.",
			"You have remembered that she hates coriander. She notices. She does not say so, but she does the washing-up."
		]);
	}
});

wsc_add_action("date", "her", "Take her out", "A big night, if you can pay", {
	cost: 16,
	label0: "Take her out, as friends",
	money: 70,
	phases: [2],
	cond: wsc_her_home,
	run: function(s) {
		s.lastTouch = s.day;
		wsc_train(s, "charm", 2);
		wsc_fx(s, { bond: 6 + (s.you.charm / 22) });
		wsc_add_heat(s, wsc_top_rival(s), -3);
		if (s.stage == 0) {
			return wsc_pick(s, [
				"You take her to the place on the pier and she has two desserts. Walking back she bumps your shoulder with hers, twice, on purpose.",
				"You find a bar with a terrible band. {her} dances with a retired postman, and then with you. The postman was better. She stays with you."
			]);
		}
		wsc_past_kiss(s, s.her);
		return wsc_pick(s, [
			"You take her to the place on the pier and she has two desserts. Walking back, she puts her cold hand in your pocket and leaves it there.",
			"You get lost on purpose and find a bar with a terrible band. {her} dances with a retired postman. She keeps looking to see if you are looking."
		]);
	}
});

wsc_add_action("rest", "home", "Rest", "Recover energy", {
	run: function(s) {
		wsc_fx(s, { energy: 34 });
		return wsc_pick(s, [
			"You lie down for ten minutes and wake up in another part of the day.",
			"You do nothing, thoroughly."
		]);
	}
});

wsc_add_action("phone", "her", "Look at her phone", "See who she is close to. She may catch you", {
	cost: 5,
	phases: [0, 2],
	cond: function(s) { return (wsc_her_home(s) && !s.open && s.stage > 0); },
	run: function(s) {
		if (wsc_rnd(s) < (0.2 + (s.suspicion / 220))) {
			wsc_fx(s, { trust: -12, suspicion: 22, bond: -4 });
			return "\"Find anything?\" says {her} from the doorway. She holds her hand out for it. She changes the code while you watch.";
		}
		wsc_fx(s, { suspicion: 6 });
		var r = wsc_top_rival(s);
		var st = wsc_stage(s.rivals[$ r].heat);
		wsc_learn(s, r);
		return (st == 0 ? "There is nothing in it. There are photographs of your own sleeping face, taken from very close. You put it back exactly as it was." : global.wsc_rivals[$ r].name + (st == 1 ? " makes her laugh. That is all it is, forty messages of it." : (st == 2 ? ": \"I can still taste it.\" Sent at 01:12. She has saved it." : " has a thread she has not bothered to hide very well. There is an address, and times, and one line from her: \"I can't stop thinking about it either.\"")));
	}
});

wsc_add_action("confront", "her", "Ask her about someone", "Have it out, or let it in", {
	cost: 6,
	cond: function(s) { return ((wsc_her_home(s) && !s.open && s.stage > 0) && (wsc_confrontable(s) != "")); },
	run: function(s) {
		var r = wsc_confrontable(s);
		s.lastTouch = s.day;
		wsc_push(s, "confront", r);
		return "";
	}
});

wsc_add_action("invite", "her", "Ask her to invite someone over", "You choose who", {
	cost: 0,
	phases: [0, 1],
	free: true,
	cond: function(s) { return (((s.gone == "" && s.open) && !s.plan[2].invited) && wsc_anyone_to_invite(s)); },
	run: function(s) {
		wsc_push(s, "invite");
		return "";
	}
});

wsc_add_action("watch", "her", "Stay in the room", "She knows that you are there", {
	cost: 8,
	phases: [1, 2],
	cond: function(s) { return ((s.open && (s.plan[s.phase].r != "")) && s.plan[s.phase].secret); },
	run: function(s) {
		var p = s.plan[s.phase];
		var r = p.r;
		var k = wsc_outcome(s, p);
		s.watched += 1;
		s.boost = 2;
		s.lastTouch = s.day;
		wsc_learn(s, r);
		wsc_fx(s, { taste: 7, bond: 5, trust: 4 });
		return string_replace_all(wsc_pick(s, [
			"You take the chair by the window. {r} looks at you once, to be sure, and then forgets about you. She does not. Whenever she opens her eyes it is you she is looking for.",
			"She has told {r} that you will be there, and that it is not up for discussion. " + (k == "sex" ? "You see her stop performing and start meaning it. Near the end she reaches a hand out sideways, and you take it." : "They get no further than the sofa. She keeps checking your face, and what she finds there makes her bolder.")
		]), "{r}", global.wsc_rivals[$ r].name);
	}
});

wsc_add_action("waitup", "her", "Wait up for her", "She will tell you about it", {
	cost: 4,
	phases: [2],
	cond: function(s) { return ((s.open && (s.plan[2].r != "")) && s.plan[2].secret); },
	run: function(s) {
		var r = s.plan[2].r;
		wsc_learn(s, r);
		s.boost = 2;
		s.lastTouch = s.day;
		wsc_fx(s, { taste: 5, bond: 6, trust: 3 });
		if (s.stage < 2) { return "You have the key to her flat, so you wait there. She comes in at one and does not turn the light on. \"Do you want to know?\" she says. You do. She tells you about " + global.wsc_rivals[$ r].name + " in the dark, in order, leaving in the parts that people usually leave out."; }
		return "She comes in at one with her shoes in her hand and finds you sitting on the stairs. \"Do you want to know?\" she says. You do. She tells you about " + global.wsc_rivals[$ r].name + " in the dark, in order, leaving in the parts that people usually leave out.";
	}
});

wsc_add_action("yield", "her", "Tell her whose it should be", "Give up your own chance, on purpose", {
	phases: [0, 1, 2],
	free: true,
	cond: function(s) { return ((((wsc_her_home(s) && s.open) && s.taste >= 55) && (s.yielded == "")) && (s.her.preg.by == "")); },
	run: function(s) {
		wsc_push(s, "give_way", wsc_top_rival(s));
		return "";
	}
});

wsc_add_action("close", "her", "Ask her to end the arrangement", "Back to just the two of you", {
	cost: 6,
	cond: function(s) { return (wsc_her_home(s) && s.open); },
	run: function(s) {
		if (wsc_rnd(s) < wsc_clamp((s.bond + s.trust) / 150, 0.1, 0.92)) {
			s.open = false;
			s.terms = "";
			s.yielded = "";
			wsc_add_heat_all(s, -22);
			wsc_fx(s, { bond: 3 });
			return "\"Okay,\" says {her}. She looks relieved, and a little sorry, and she is honest enough to let you see both.";
		}
		wsc_fx(s, { bond: -6 });
		return "\"You opened this,\" she says. \"You don't get to be the only one with a hand on the door.\"";
	}
});

wsc_add_action("shift", "work", "Work a shift", "Money for rent, and for later", {
	cost: 20,
	phases: [0, 1],
	run: function(s) {
		var pay = round(62 + (s.you.status * 0.55));
		s.money += pay;
		wsc_train(s, "status", 0.9);
		return wsc_pick(s, [
			"You put in the hours.",
			"It is dull work, done well.",
			"Somebody senior learns your name."
		]) + " You are paid $" + string(pay) + ".";
	}
});

wsc_add_action("push", "work", "Go for the promotion", "Raises status", {
	cost: 24,
	phases: [0, 1],
	cond: wsc_is_workday,
	run: function(s) {
		var g = wsc_train(s, "status", 5);
		s.money += 25;
		return wsc_pick(s, [
			"You stay in the meeting after the meeting, which is where things are decided.",
			"You volunteer for the ugly project and make it look easy."
		]) + " Status +" + string_format(g, 0, 1) + ".";
	}
});

wsc_add_action("lift", "gym", "Train", "Raises body and fertility", {
	cost: 24,
	run: function(s) {
		var g = wsc_train(s, "body", 5);
		return wsc_pick(s, [
			"You add a plate, and regret it, and do it again.",
			"The mirror is starting to be on your side.",
			"Dorian fixes your stance as he goes past. It helps, damn him."
		]) + " Body +" + string_format(g, 0, 1) + ".";
	}
});

wsc_add_action("spar", "gym", "Challenge Dorian", "", {
	cost: 28,
	odds: function(s) { return wsc_contest(s, "dorian", "body"); },
	cond: function(s) { return wsc_available(s, "dorian"); },
	run: function(s) {
		if (wsc_rnd(s) < wsc_contest(s, "dorian", "body")) {
			wsc_fx(s, { deter: { dorian: 8 } });
			wsc_add_heat(s, "dorian", -13);
			wsc_train(s, "body", 3);
			return "Three rounds. In the third he drops his left, and you have waited two weeks for that. The whole gym sees him sit down. By evening {her} has heard about it from four people.";
		}
		wsc_add_heat(s, "dorian", 4);
		wsc_train(s, "body", 4);
		wsc_give_number(s, "dorian");
		return "He is careful with you, and it shows. You go home with a split lip and his number, in case you feel dizzy.";
	}
});

wsc_add_action("mingle", "bar", "Work the room", "Raises charm", {
	cost: 15,
	money: 12,
	phases: [2],
	run: function(s) {
		var g = wsc_train(s, "charm", 5);
		s.women.noor.bond = wsc_clamp(s.women.noor.bond + 1);
		return wsc_pick(s, [
			"You tell the one about the priest and the outboard motor. It has never gone better.",
			"You practise listening, which turns out to be most of it."
		]) + " Charm +" + string_format(g, 0, 1) + ".";
	}
});

wsc_add_action("noor", "bar", "Sit with Noor", "She likes charm", { cost: 12, money: 8, phases: [2], side: "noor" });

wsc_add_action("tour", "bar", "Pay for Eli's tour", "He leaves town for two weeks", {
	cost: 6,
	money: 260,
	phases: [2],
	cond: function(s) { return wsc_available(s, "eli"); },
	run: function(s) {
		wsc_fx(s, { deter: { eli: 14 } });
		wsc_add_heat(s, "eli", -14);
		return "You go through a friend of a friend. Eli gets eleven dates up the coast and thinks it is his big break. It might even be. He sings {her} a goodbye that you have paid for.";
	}
});

wsc_add_action("ines", "cafe", "Coffee with Ines", "She likes status, and knows things", { cost: 12, money: 8, phases: [1], side: "ines" });

wsc_add_action("gossip", "cafe", "Ask Ines what she knows", "About her, and about the others", {
	cost: 6,
	phases: [1],
	cond: function(s) { return (s.women.ines.bond >= 28 && !s.open && s.gone == ""); },
	run: function(s) {
		if (s.stage == 0 && array_length(s.her.wants) == 0) {
			array_push(s.her.wants, wsc_at(wsc_wants_order(s), 0));
			return "\"You want to know what she likes?\" says Ines. \"" + global.wsc_traits[$ s.her.wants[0]].name + ". She has always gone for " + string_lower(global.wsc_traits[$ s.her.wants[0]].name) + ". You didn't hear it from me.\"";
		}
		var r = wsc_top_rival(s);
		var _x = s.rivals[$ r];
		if (wsc_stage(_x.heat) == 0) { return "\"Honestly? Nothing,\" says Ines. \"She talks about you more than you'd think.\""; }
		if (_x.known >= wsc_stage(_x.heat)) { return "\"You already know what I know,\" says Ines. \"So what are you going to do with it?\""; }
		wsc_learn(s, r);
		return "\"I didn't say this,\" says Ines, and she says it: " + global.wsc_rivals[$ r].name + ". " + wsc_at([
			"",
			"It is only looks, so far.",
			"It has gone further than looks.",
			"It has gone as far as it goes."
		], _x.known);
	}
});

wsc_add_action("jonah", "cafe", "Be honest with Jonah", "", {
	cost: 14,
	phases: [1],
	odds: function(s) { return wsc_contest(s, "jonah", "care") + 0.12; },
	cond: function(s) { return wsc_available(s, "jonah"); },
	run: function(s) {
		if (wsc_rnd(s) < (wsc_contest(s, "jonah", "care") + 0.12)) {
			wsc_fx(s, { deter: { jonah: 12 }, care: 2 });
			wsc_add_heat(s, "jonah", -13);
			return "\"I'm asking you as my friend,\" you say. He looks at the water for a long time. \"That's a low blow,\" says Jonah. Then: \"All right. I'll stay away for a bit.\"";
		}
		wsc_add_heat(s, "jonah", 3);
		return "\"Somebody has to look after her,\" says Jonah, and he goes red, because neither of you had expected him to say it.";
	}
});

wsc_add_action("gift", "market", "Buy her something", "It has to be the right thing", {
	cost: 6,
	money: 45,
	phases: [0, 1],
	cond: function(s) { return s.gone == ""; },
	run: function(s) {
		wsc_fx(s, { bond: 3 + (s.you.care / 18) });
		s.lastTouch = s.day;
		return (s.you.care >= 55 ? "You find the exact edition she lost in the move. She sits down on the stairs to hold it." : "It is a nice scarf. \"It's nice,\" says {her}.");
	}
});

wsc_add_action("suit", "market", "Dress better", "Charm and status, once a week", {
	cost: 6,
	money: 110,
	phases: [0, 1],
	cond: function(s) { return (s.day - s.flags.suit) >= 7; },
	run: function(s) {
		s.flags.suit = s.day;
		wsc_train(s, "charm", 4);
		wsc_train(s, "status", 5);
		return "The tailor on Tar Street says nothing, takes a pin out of his mouth, and moves your shoulder two centimetres. Now you see it.";
	}
});

wsc_add_action("read", "market", "Help at the kitchen on Quay Lane", "Raises care", {
	cost: 18,
	phases: [0, 1],
	run: function(s) {
		var g = wsc_train(s, "care", 5);
		return wsc_pick(s, [
			"You serve ninety lunches and learn eleven names.",
			"An old woman tells you her whole life. You remember to ask her about it the next time."
		]) + " Care +" + string_format(g, 0, 1) + ".";
	}
});

wsc_add_action("clinic", "market", "Fertility clinic", "Supplements, and better odds for ten days", {
	cost: 6,
	money: 90,
	phases: [0, 1],
	cond: function(s) { return s.vitamins <= 0; },
	run: function(s) {
		s.vitamins = 10;
		if (s.stage == 0) { return "The doctor turns the screen round so that you can see them swimming. \"Plenty,\" she says. \"Now you only need somebody who wants to meet them.\""; }
		s.her.cycleKnown = true;
		return "The doctor turns the screen round so that you can see them swimming. \"Plenty,\" she says. \"It's mostly a question of turning up on the right day.\" She draws you a chart to work it out with {her}.";
	}
});

wsc_add_action("test", "market", "Order a paternity test", "Find out for certain", {
	cost: 4,
	money: 150,
	phases: [0, 1],
	cond: function(s) { return (((s.her.preg.by != "") && s.her.preg.known) && !s.her.preg.tested && s.gone == ""); },
	run: function(s) {
		var p = s.her.preg;
		p.tested = true;
		wsc_push(s, "result", "", [
			(p.by == "you" ? "It is one sheet of paper. Probability of paternity: 99.98%. You read your own name until it stops looking like a word." : "It is one sheet of paper. You are excluded. It does not say who, but you can count, and you know: " + global.wsc_rivals[$ p.by].name + ".")
		]);
		return "";
	}
});

wsc_add_action("tess", "nextdoor", "Help Tess in the workshop", "She likes care", { cost: 14, side: "tess" });

wsc_add_action("tip", "work", "Report Victor to his board", "You need to know something first", {
	cost: 10,
	phases: [0, 1],
	cond: function(s) { return ((wsc_is_workday(s) && wsc_available(s, "victor")) && s.rivals.victor.known >= 1 && s.gone == ""); },
	run: function(s) {
		if (wsc_rnd(s) < 0.62) {
			wsc_fx(s, { deter: { victor: 13 } });
			wsc_add_heat(s, "victor", -14);
			return "The rule about directors and their staff is on page forty. Victor is sent to the northern office \"for a period of reflection\".";
		}
		wsc_fx(s, { suspicion: 15, trust: -6 });
		wsc_add_heat(s, "victor", 5);
		return "Nothing happens to Victor. {her} is called into a small room and asked questions. She tells you about it, white with anger, and wonders aloud who could have done it.";
	}
});

wsc_add_action("follow", "out", "Follow her", "See where she really goes", {
	cost: 14,
	cond: function(s) { return (((s.gone == "") && !s.open) && (s.plan[s.phase].place != wsc_nest(s) || (s.plan[s.phase].r != ""))); },
	run: function(s) {
		var p = s.plan[s.phase];
		if (wsc_rnd(s) < (0.1 + (s.suspicion / 190))) {
			if (p.r != "") { wsc_learn(s, p.r); }
			wsc_push(s, "caught");
			return "";
		}
		wsc_fx(s, { suspicion: 7 });
		if (p.r == "") {
				return wsc_pick(s, global.wsc_alone);
		}
		var k = wsc_outcome(s, p);
		if (wsc_meet_at(p) == "hers" && p.place == "his") {
			wsc_push(s, "spy", p.r, [
				"She said: " + string_lower(p.said) + ". She goes back to her own flat, and " + global.wsc_rivals[$ p.r].name + " is waiting at the door. " +
				(k == "sex" ? global.wsc_cam_shots[$ p.r + "_hers"] : "They kiss in the doorway before the light in her hall goes off.")
			]);
			return "";
		}
		wsc_push(s, "spy", p.r, [
			(p.secret ? "She said: " + string_lower(p.said) + ". She goes to " + global.wsc_rivals[$ p.r].his + ". " : "") + wsc_pick(s, global.wsc_spy[$ p.r][$ k])
		]);
		return "";
	}
});

wsc_add_action("winback", "out", "Go and see her", "You could still mend it", {
	cost: 14,
	cond: function(s) { return (s.gone != ""); },
	run: function(s) {
		wsc_fx(s, { bond: 3 + (s.you.care / 25) });
		s.lastTouch = s.day;
		if (s.bond >= 50 && (s.day - s.goneSince) >= 3) {
			wsc_push(s, "back");
			return "";
		}
		return wsc_pick(s, [
			(s.stage == 0) ? "You are still her friend. You talk about the ferry, then about the weather, and then for one minute about whether she is happy." : "She lets you buy the coffee. You talk about the weather, then about the boiler, and then for one minute about something real.",
			"You do not ask her for anything. You ask how she is sleeping. She looks at you oddly. \"Badly,\" she says."
		]);
	}
});

// ----- Friends, and their numbers -----
wsc_add_action("pal_dorian", "gym", "Train with Dorian", "Get to know him", {
	cost: 14,
	cond: function(s) { return wsc_available(s, "dorian"); },
	need: function(s) { return wsc_rival_about(s, "dorian") ? "" : "He is out"; },
	run: function(s) { wsc_train(s, "body", 2); return wsc_pal_time(s, "dorian"); }
});
wsc_add_action("pal_victor", "office", "Have lunch with Victor", "Get to know him", {
	cost: 12,
	money: 15,
	phases: [0, 1],
	cond: function(s) { return wsc_is_workday(s) && wsc_available(s, "victor"); },
	need: function(s) { return wsc_rival_about(s, "victor") ? "" : "He is out"; },
	run: function(s) { wsc_train(s, "status", 2); return wsc_pal_time(s, "victor"); }
});
wsc_add_action("pal_eli", "bar", "Buy Eli a drink", "Get to know him", {
	cost: 12,
	money: 8,
	phases: [2],
	cond: function(s) { return wsc_available(s, "eli"); },
	need: function(s) { return wsc_rival_about(s, "eli") ? "" : "He is out"; },
	run: function(s) { wsc_train(s, "charm", 2); return wsc_pal_time(s, "eli"); }
});
wsc_add_action("pal_jonah", "cafe", "Coffee with Jonah", "Catch up with him", {
	cost: 10,
	money: 5,
	phases: [1],
	cond: function(s) { return wsc_available(s, "jonah"); },
	need: function(s) { return wsc_rival_about(s, "jonah") ? "" : "He is out"; },
	run: function(s) { wsc_train(s, "care", 2); return wsc_pal_time(s, "jonah"); }
});

/// @desc Asking for somebody's number. It is free, and it works once they like you enough.
function wsc_add_number(_who, _place, _phases, _label, _cond, _need, _run) {
	wsc_add_action("num_" + _who, _place, _label, "So that you can text each other", { free: true, phases: _phases, cond: _cond, need: _need, run: _run });
}
wsc_add_number("her", "with", [0, 1, 2], "Ask for her number",
	function(s) { return !wsc_has_number(s, "her") && (wsc_her_home(s) || wsc_she_is_out(s)); },
	function(s) { return wsc_number_need(s, "her"); },
	function(s) {
		wsc_give_number(s, "her");
		return "\"I was wondering when you'd ask,\" says {her}. She types it in herself, and puts a small anchor after her name.";
	});
wsc_add_number("dorian", "gym", [0, 1, 2], "Ask Dorian for his number",
	function(s) { return !wsc_has_number(s, "dorian") && wsc_available(s, "dorian"); },
	function(s) { return wsc_rival_about(s, "dorian") ? wsc_number_need(s, "dorian") : "He is out"; },
	function(s) { wsc_give_number(s, "dorian"); return "Dorian writes it on your hand in marker, in very large figures. \"So you've no excuse,\" he says."; });
wsc_add_number("victor", "office", [0, 1], "Ask Victor for his number",
	function(s) { return wsc_is_workday(s) && !wsc_has_number(s, "victor") && wsc_available(s, "victor"); },
	function(s) { return wsc_rival_about(s, "victor") ? wsc_number_need(s, "victor") : "He is out"; },
	function(s) { wsc_give_number(s, "victor"); return "Victor gives you a card, takes it back, and writes another number on it by hand. \"That one I answer,\" he says."; });
wsc_add_number("eli", "bar", [2], "Ask Eli for his number",
	function(s) { return !wsc_has_number(s, "eli") && wsc_available(s, "eli"); },
	function(s) { return wsc_rival_about(s, "eli") ? wsc_number_need(s, "eli") : "He is out"; },
	function(s) { wsc_give_number(s, "eli"); return "Eli sings it to you, to the tune of something you half know. You are annoyed to find that you will never forget it."; });
wsc_add_number("tess", "nextdoor", [0, 1, 2], "Ask Tess for her number",
	function(s) { return !wsc_has_number(s, "tess"); },
	function(s) { return wsc_number_need(s, "tess"); },
	function(s) { wsc_give_number(s, "tess"); return "\"You live nine metres away,\" says Tess. She gives it to you anyway, in carpenter's pencil on an offcut of oak."; });
wsc_add_number("noor", "bar", [2], "Ask Noor for her number",
	function(s) { return !wsc_has_number(s, "noor"); },
	function(s) { return wsc_number_need(s, "noor"); },
	function(s) { wsc_give_number(s, "noor"); return "Noor writes it on a beer mat and holds on to her side of it for a second. \"Not before noon,\" she says."; });
wsc_add_number("ines", "cafe", [1], "Ask Ines for her number",
	function(s) { return !wsc_has_number(s, "ines"); },
	function(s) { return wsc_number_need(s, "ines"); },
	function(s) { wsc_give_number(s, "ines"); return "\"Is this about {her}?\" says Ines. She gives it to you before you have worked out the answer."; });

wsc_add_action("wait", "out", "Let it pass", "Do nothing. That is allowed", {
	run: function(s) {
		s.idle += 1;
		wsc_fx(s, { energy: 14 });
		return wsc_pick(s, [
			"You watch the boats. Nothing is required of you.",
			"The world goes on competing without you. You have a biscuit.",
			"You sit in the hall for a while with the photographs. They have nothing to add."
		]);
	}
});
