// Scene outcomes that need more than a list of effects. Each returns the text to show.

function wsc_fx_watch(s, r) {
	var p = s.plan[s.phase];
	var k = wsc_outcome(s, p);
	wsc_learn(s, r);
	s.watched += 1;
	var hot = (k == "sex" ? 11 : (k == "kiss" ? 8 : 4));
	wsc_fx(s, { taste: hot });
	if (k == "sex" || k == "kiss") { s.boost = 2; }
	if (k == "talk") { return "You stay for all of it, and there is not much of it. Two people talk, and one of them goes home. You catch yourself being very slightly disappointed."; }
	if (k == "flirt") { return (s.taste < 25 ? "You watch her be charming for somebody else. It looks different from the outside." : "Nothing has happened, and you can see exactly how it is going to. You would not have missed it."); }
	return (s.taste < 25 ? "You mean to look away, and then it is much later and your hands are cold. You are ashamed, and wide awake. You walk home fast." : (s.taste < 60 ? "You stay until there is nothing more to see. It hurts in the same place it always hurts, and you have stopped pretending that hurting is all it does." : "You know the good spot by now, and the way her shoulders go when she stops thinking. You could draw it. You walk home lit up like a wire."));
}

function wsc_fx_break_up(s, r) {
	var p = s.plan[s.phase];
	var k = wsc_outcome(s, p);
	wsc_learn(s, r);
	p.r = "";
	p.kind = "";
	wsc_fx(s, {
		suspicion: 25,
		trust: -7,
		bond: (s.bond > 55 ? 2 : -4)
	});
	wsc_fx(s, { pal: wsc_one(r, -15) });
	wsc_deter(s, r, (k == "talk" ? 2 : 6));
	wsc_add_heat(s, r, (k == "talk" ? 2 : -9));
	if (s.stage == 0 && k != "talk") {
		wsc_fx(s, { bond: -5 });
		return "You say her name. It is a small sound and it stops everything. " + global.wsc_rivals[$ r].name + " steps back with his hands open. \"What are you doing here?\" says {her}. You do not have an answer that helps. She goes home on her own, and you have spoiled it for everybody.";
	}
	if (k == "talk") { return "You arrive like a policeman at a conversation about parking. " + global.wsc_rivals[$ r].name + " offers you a chair. {her} looks at you as if you had a fever."; }
	return "You say her name. It is a small sound and it stops everything. " + global.wsc_rivals[$ r].name + " steps back with his hands open. {her} comes home with you, a metre apart, and neither of you says a word until the door is shut. Then you say all of them.";
}

function wsc_fx_demand(s, r) {
	var _x = s.rivals[$ r];
	wsc_learn(s, r);
	if (wsc_rnd(s) < wsc_clamp(0.5 + (((s.bond + wsc_your_pull(s)) - _x.heat - 45) / 90), 0.08, 0.92)) {
		wsc_add_heat(s, r, -34);
		wsc_fx(s, { bond: -3 });
		wsc_deter(s, r, 12);
		return "She is silent for so long that you hear the fridge switch off. \"All right,\" she says. \"It's done. But don't ask me to say that it was nothing.\" She rings him from the other room. It takes four minutes.";
	}
	wsc_fx(s, { bond: -11, trust: -6 });
	wsc_add_heat(s, r, 6);
	return "\"You don't get to notice me now,\" {her} says, \"just because somebody else did.\" " + ((s.stage == 2) ? "She sleeps on the sofa." : "She holds the front door open until you go through it.") + " You both know that you have just made it easier for her.";
}

function wsc_fx_forgive(s, r) {
	wsc_learn(s, r);
	wsc_add_heat(s, r, -11);
	wsc_fx(s, { trust: 11, bond: 6, taste: 3 });
	return "You had a speech, and you do not use it. \"I know,\" you say. \"I'm still here.\" She puts both hands over her face. Later, in the dark, she tells you some of it. You ask only one question, and it is not the one she expected.";
}

function wsc_fx_confess(s, r) {
	wsc_learn(s, r);
	if ((s.trust + s.taste + (s.bond / 2)) >= 88) {
		wsc_push(s, "terms");
		return "So you tell her. You tell her where you stood, what you saw, and what it did to you. {her} listens with her head on one side. \"All this time,\" she says, \"I thought you hadn't noticed. And you were noticing more than anybody.\"";
	}
	wsc_fx(s, { taste: 5, trust: 4, bond: -3 });
	return "\"You want to what?\" says {her}. It is not disgust, exactly. She needs to trust you more before she can hear this, and she goes to bed with the light on.";
}

function wsc_fx_ask_whose(s) {
	var p = s.her.preg;
	var sure = array_length(p.men) == 1;
	if (s.trust >= 55 || s.open) {
		if (sure) {
			p.tested = true;
			wsc_fx(s, { trust: 5 });
			return (p.by == "you" ? "\"Yours,\" she says at once. \"I can count. There wasn't anybody else, not then.\" Three hundred years let out a breath." : "\"" + global.wsc_rivals[$ p.by].name + "'s,\" she says. She does not look away while she says it, and you will always give her that.");
		}
		wsc_fx(s, { trust: 4 });
		return "\"I don't know,\" says {her}. \"That's the truth. It could be one of " + wsc_at(["nought", "one", "two", "three", "four", "five"], array_length(p.men)) + ".\" There is a clinic on Harbour Street, if you want a certain answer.";
	}
	wsc_fx(s, { bond: -6 });
	return "\"Yours,\" says {her}, a little too fast. There is a clinic on Harbour Street, if you want a certain answer.";
}

function wsc_fx_tell_result(s) {
	if (s.her.preg.by == "you") {
		wsc_fx(s, { bond: 9, trust: 6 });
		return "{her} reads it twice. Then she puts it under the magnet on the fridge, as if it were a school prize.";
	}
	wsc_fx(s, { bond: (s.taste >= 40 ? 6 : -4), trust: 14 });
	return "\"I think I knew,\" she says. She waits for you to shout. You do not, and the waiting goes on for a long time, and turns into something else.";
}

function wsc_fx_leave(s, _for = "") {
	var r = (_for != "") ? _for : wsc_top_rival(s);
	s.gone = ((s.rivals[$ r].heat >= 50 || s.stage == 0) ? r : "alone");
	s.goneSince = s.day;
	s.open = false;
	s.terms = "";
	s.yielded = "";
	wsc_learn(s, r);
	wsc_make_plan(s);
}

// ----- Asking her out, and marrying her -----
/// @desc The chance that she says yes to being more than friends.
function wsc_ask_odds(s) {
	var _top = s.rivals[$ wsc_top_rival(s)].heat;
	return wsc_clamp(0.55 + ((s.bond - WSC_ASK_AT) / 40) + ((wsc_your_pull(s) - 44) / 90) - (_top / 400), 0.15, 0.96);
}
function wsc_fx_ask_out(s) {
	s.lastTouch = s.day;
	if (wsc_rnd(s) < wsc_ask_odds(s)) {
		s.stage = 1;
		wsc_past_kiss(s, s.her);
		wsc_add_heat_all(s, -10);
		wsc_fx(s, { bond: 8, trust: 6 });
		return wsc_pick(s, [
			"\"Finally,\" says {her}. She has her coat on before you have finished the sentence. You get as far as the harbour wall, and she kisses you there, with the ferry going out behind her.",
			"You had a speech. You get two words into it. \"Yes,\" says {her}. \"I was starting to think I'd have to do it myself.\" Then she kisses you, and you forget the rest of the speech for good."
		]) + " You are together.";
	}
	wsc_fx(s, { bond: -4, trust: 3 });
	return "{her} takes your hand, and you know from how kindly she does it. \"Not yet,\" she says. \"I'm not saying no. I'm saying I'm not sure.\" She does not let go straight away.";
}
/// @desc The wedding. She moves in with you.
function wsc_fx_marry(s) {
	s.stage = 2;
	wsc_past_kiss(s, s.her);
	s.lastTouch = s.day;
	wsc_add_heat_all(s, -18);
	wsc_come_home(s);
	if (!s.trying && s.her.preg.by == "") { wsc_push(s, "children"); }
}
