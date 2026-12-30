// The rules of the game. Nothing here draws. The whole game state is one plain struct, `s`,
// so it can be saved as JSON. "" means nobody or nothing.

#macro WSC_RENT 210
// Her interest when you can ask her out, and her closeness when you can propose
#macro WSC_ASK_AT 55
#macro WSC_WED_AT 70
// Her interest in a rival when she may start dating him
#macro WSC_HIS_DATE_AT 60

/// @desc What a wedding costs. A longer game gives you longer to save.
function wsc_wedding_cost(s) {
	if (s.days <= 56) { return 1800; }
	return (s.days <= 112) ? 3000 : 4000;
}

/// @desc Two people share the rent once she has moved in.
function wsc_rent(s) { return (s.stage == 2) ? 140 : WSC_RENT; }
/// @desc Where she lives: her own flat, or with you.
function wsc_nest(s) { return (s.stage == 2) ? "home" : "hers"; }
/// @desc A text from a scene or ending. key0 and key1 are versions for friends and for dating.
function wsc_by_stage(s, _from, _key) {
	return _from[$ _key + string(s.stage)] ?? (_from[$ _key] ?? "");
}

// ----- Random numbers, kept in the save so that a run can be repeated -----
/// @desc A number from 0 up to 1.
function wsc_rnd(s) {
	// real(), because a loaded number may be a 64-bit integer, which divides differently
	s.rng = (real(s.rng) * 16807) % 2147483647;
	return (s.rng - 1) / 2147483646;
}
function wsc_pick(s, _array) {
	return _array[floor(wsc_rnd(s) * array_length(_array))];
}
function wsc_between(s, _low, _high) {
	return _low + floor(wsc_rnd(s) * (_high - _low + 1));
}
function wsc_clamp(_value, _low = 0, _high = 100) {
	return max(_low, min(_high, _value));
}
function wsc_at(_array, _index) {
	return _array[_index];
}

// ----- Setting up -----
function wsc_no_child() {
	return { by: "", day: 0, known: false, tested: false, men: [] };
}

/// @desc Starts a game. _o: { you, line, her, days, pressure, seed, inches, born }.
/// born holds what you start with, such as { body: 20, taste: 10 }. It and inches may be left out
function wsc_new_game(_o) {
	var s = {
		v: 1, rng: _o.seed,
		// 0 friends, 1 dating, 2 married and living together. trying: you both want a child
		stage: 0, trying: false,
		name: _o.you, line: _o.line, her_name: _o.her,
		days: _o.days, pressure: _o.pressure,
		day: 1, phase: 0, energy: 100, money: 300,
		inches: clamp(_o[$ "inches"] ?? WSC_SIZE_MIN, WSC_SIZE_MIN, WSC_SIZE_MAX),
		you: { body: 0, charm: 0, status: 0, care: 0 },
		bond: 22, trust: 35, taste: 0, suspicion: 0,
		her: { cycleKnown: false, encounters: [], preg: wsc_no_child(), weights: {}, wants: [], ov: 0 },
		women: {}, rivals: {}, open: false, terms: "", yielded: "", gone: "", goneSince: 0,
		flags: { content: false, suit: -9, ring: false }, seen: {}, effort: 0, idle: 0,
		lastTouch: 1, lastLove: 0, boost: 0, vitamins: 0, watched: 0,
		plan: [], queue: [], hold: false,
		last_id: "", last_text: "", news: [], log: [],
		phone: wsc_new_phone(),
		over: false, ending: { name: "", title: "", text: [], success: false, tally: {} }
	};
	// You start from nothing, apart from what the upgrades give
	var _born = _o[$ "born"] ?? {};
	for (var _i = 0; _i < 4; _i++) {
		var _trait = global.wsc_trait_ids[_i];
		s.you[$ _trait] = wsc_clamp(_born[$ _trait] ?? 0);
	}
	s.taste = wsc_clamp(_born[$ "taste"] ?? 0);

	// What she is drawn to is dealt fresh every game.
	var _left = [];
	array_copy(_left, 0, global.wsc_trait_ids, 0, array_length(global.wsc_trait_ids));
	var _weights = [0.4, 0.28, 0.2, 0.12];
	for (var _i = 0; _i < 4; _i++) {
		var _at = floor(wsc_rnd(s) * array_length(_left));
		s.her.weights[$ _left[_at]] = _weights[_i];
		array_delete(_left, _at, 1);
	}
	s.her.ov = wsc_between(s, 10, 18);

	for (var _i = 0; _i < array_length(global.wsc_side_ids); _i++) {
		s.women[$ global.wsc_side_ids[_i]] = {
			bond: 18, on: false, blessed: false, found: false,
			preg: wsc_no_child(), encounters: [], ov: wsc_between(s, 5, 26)
		};
	}
	for (var _i = 0; _i < array_length(global.wsc_rival_ids); _i++) {
		var _r = global.wsc_rival_ids[_i];
		var _t = global.wsc_rivals[$ _r].traits;
		s.rivals[$ _r] = {
			traits: { body: _t.body, charm: _t.charm, status: _t.status, care: _t.care },
			heat: wsc_between(s, 4, 14), known: 0, deter: 0, pal: global.wsc_rivals[$ _r].pal
		};
	}
	wsc_add_pasts(s);
	// Jonah has been your friend for years
	s.phone.people[$ "jonah"].number = true;
	wsc_make_plan(s);
	wsc_push(s, "opening");
	return s;
}

// ----- Text -----
/// @desc Fills in the {tokens}. _arg is the rival or side character the scene is about.
function wsc_say(s, _text, _arg = "") {
	var _t = string_replace_all(_text, "{her}", s.her_name);
	_t = string_replace_all(_t, "{you}", s.name);
	_t = string_replace_all(_t, "{line}", s.line);
	if (struct_exists(global.wsc_rivals, _arg)) { _t = string_replace_all(_t, "{r}", global.wsc_rivals[$ _arg].name); }
	if (struct_exists(global.wsc_side, _arg)) { _t = string_replace_all(_t, "{w}", global.wsc_side[$ _arg].name); }
	return _t;
}
function wsc_note(s, _text) {
	array_push(s.log, { day: s.day, text: _text });
	if (array_length(s.log) > 120) { array_delete(s.log, 0, 1); }
}
/// @desc Something that happened without you. Shown under the main text for a day.
function wsc_report(s, _text) {
	var _t = wsc_say(s, _text);
	wsc_note(s, _t);
	array_push(s.news, { day: s.day, text: _t });
	if (array_length(s.news) > 8) { array_delete(s.news, 0, 1); }
}
/// @desc Puts a scene in the queue. _lines replaces the scene's own text.
function wsc_push(s, _scene, _arg = "", _lines = []) {
	array_push(s.queue, { scene: _scene, arg: _arg, lines: _lines });
}

// ----- Measures -----
function wsc_attraction(_weights, _traits) {
	var _sum = 0;
	for (var _i = 0; _i < array_length(global.wsc_trait_ids); _i++) {
		var _t = global.wsc_trait_ids[_i];
		_sum += _weights[$ _t] * _traits[$ _t];
	}
	return _sum;
}
function wsc_your_pull(s) { return wsc_attraction(s.her.weights, s.you); }
function wsc_rival_pull(s, r) { return wsc_attraction(s.her.weights, s.rivals[$ r].traits); }
/// @desc 0 nothing, 1 flirting, 2 kissed, 3 lovers
function wsc_stage(_heat) {
	if (_heat >= 65) { return 3; }
	if (_heat >= 50) { return 2; }
	return (_heat >= 25) ? 1 : 0;
}
/// @desc Rival names, hottest first.
function wsc_rivals_by_heat(s) {
	var _out = [];
	for (var _i = 0; _i < array_length(global.wsc_rival_ids); _i++) {
		var _r = global.wsc_rival_ids[_i];
		var _at = 0;
		while (_at < array_length(_out) && s.rivals[$ _out[_at]].heat >= s.rivals[$ _r].heat) { _at++; }
		array_insert(_out, _at, _r);
	}
	return _out;
}
function wsc_top_rival(s) { return wsc_at(wsc_rivals_by_heat(s), 0); }
/// @desc Is she somewhere you could join her? Not at home, and not somewhere she is hiding.
function wsc_she_is_out(s) {
	var _p = s.plan[s.phase];
	return s.gone == "" && !_p.secret && array_contains(["gym", "bar", "cafe", "market"], _p.place);
}
/// @desc What she is drawn to, strongest first.
function wsc_wants_order(s) {
	return wsc_likes_order(s.her.weights);
}
function wsc_likes_order(_weights) {
	var _out = [];
	for (var _i = 0; _i < array_length(global.wsc_trait_ids); _i++) {
		var _t = global.wsc_trait_ids[_i];
		var _at = 0;
		while (_at < array_length(_out) && _weights[$ _out[_at]] >= _weights[$ _t]) { _at++; }
		array_insert(_out, _at, _t);
	}
	return _out;
}
function wsc_available(s, r) { return s.rivals[$ r].deter <= 0; }
function wsc_her_home(s) {
	return s.gone == "" && s.plan[s.phase].place == wsc_nest(s) && s.plan[s.phase].r == "";
}
function wsc_fertile(s, w) {
	var _d = w.ov - s.day;
	return _d >= 0 && _d <= 5;
}
function wsc_weekday(s) { return (s.day - 1) % 7; }
function wsc_is_workday(s) { return wsc_weekday(s) < 5; }
/// @desc The hottest rival who is in town, or the hottest of all if none is.
function wsc_top_present(s) {
	var _order = wsc_rivals_by_heat(s);
	for (var _i = 0; _i < array_length(_order); _i++) {
		if (wsc_available(s, _order[_i])) { return _order[_i]; }
	}
	return _order[0];
}
/// @desc The hottest rival you know about, or "".
function wsc_confrontable(s) {
	var _order = wsc_rivals_by_heat(s);
	for (var _i = 0; _i < array_length(_order); _i++) {
		var _x = s.rivals[$ _order[_i]];
		if (_x.known > 0 && _x.heat >= 25) { return _order[_i]; }
	}
	return "";
}
function wsc_anyone_to_invite(s) {
	for (var _i = 0; _i < array_length(global.wsc_rival_ids); _i++) {
		var _r = global.wsc_rival_ids[_i];
		if (wsc_available(s, _r) && s.rivals[$ _r].heat >= 35) { return true; }
	}
	return false;
}

// ----- Effects -----
function wsc_add_heat(s, r, _amount) {
	var _x = s.rivals[$ r];
	_x.heat = wsc_clamp(_x.heat + _amount);
	// Outside an open arrangement she only ever gets serious about two men.
	if (!s.open) {
		var _order = wsc_rivals_by_heat(s);
		if (r != _order[0] && r != _order[1]) { _x.heat = min(_x.heat, 49); }
	}
}
function wsc_add_heat_all(s, _amount) {
	for (var _i = 0; _i < array_length(global.wsc_rival_ids); _i++) {
		wsc_add_heat(s, global.wsc_rival_ids[_i], _amount);
	}
}
/// @desc You find out how far it has gone with this rival.
function wsc_learn(s, r) {
	var _x = s.rivals[$ r];
	_x.known = max(_x.known, wsc_stage(_x.heat));
}
/// @desc Keeps a rival away for a number of days.
function wsc_deter(s, r, _days) {
	s.rivals[$ r].deter = max(s.rivals[$ r].deter, _days);
}
/// @desc Applies a set of effects. See the top of scr_scenes for the keys.
function wsc_fx(s, _f) {
	var _keys = struct_get_names(_f);
	for (var _i = 0; _i < array_length(_keys); _i++) {
		var _k = _keys[_i];
		var _v = _f[$ _k];
		switch (_k) {
			case "trust": case "taste": case "suspicion": case "energy":
				s[$ _k] = wsc_clamp(s[$ _k] + _v);
				break;
			case "bond":
				// Closeness is easy to lose and gets harder to add to.
				var _scale = (_v > 0) ? wsc_clamp(1.25 - (s.bond / 90), 0.15, 1) : 1;
				// Winning her is slower than keeping her
				if (_v > 0 && s.stage < 2) { _scale *= 0.62; }
				s.bond = wsc_clamp(s.bond + (_v * _scale));
				break;
			case "money":
				s.money = max(0, s.money + _v);
				break;
			case "body": case "charm": case "status": case "care":
				s.you[$ _k] = wsc_clamp(s.you[$ _k] + _v);
				break;
			case "heat": case "side": case "deter": case "pal":
				var _who = struct_get_names(_v);
				for (var _j = 0; _j < array_length(_who); _j++) {
					var _n = _v[$ _who[_j]];
					if (_k == "heat") { wsc_add_heat(s, _who[_j], _n); }
					else if (_k == "pal") { s.rivals[$ _who[_j]].pal = wsc_clamp(s.rivals[$ _who[_j]].pal + _n); }
					else if (_k == "deter") { wsc_deter(s, _who[_j], _n); }
					else { s.women[$ _who[_j]].bond = wsc_clamp(s.women[$ _who[_j]].bond + _n); }
				}
				break;
		}
	}
}
/// @desc Raises one of your traits. The higher it is, the slower it goes. Returns the gain.
function wsc_train(s, _trait, _amount) {
	var _gain = _amount * (1 - (s.you[$ _trait] / 112));
	s.you[$ _trait] = wsc_clamp(s.you[$ _trait] + _gain);
	return _gain;
}
function wsc_odds(s, _check) {
	return wsc_clamp(0.5 + ((s.you[$ _check.trait] - _check.dc) / 60), 0.08, 0.94);
}
function wsc_contest(s, r, _trait) {
	return wsc_clamp(0.5 + ((s.you[$ _trait] - s.rivals[$ r].traits[$ _trait]) / 70), 0.1, 0.9);
}

// ----- Conception -----
// Nobody conceives on the night itself. Each encounter is stored, and on ovulation day the
// last five days compete: timing, fertility and how much she wants him all count.
function wsc_virility(s) {
	var _v = 0.5 + (s.you.body / 330) + (s.energy / 600);
	if (s.vitamins > 0) { _v += 0.12; }
	if (s.boost > 0) { _v += 0.18; }
	if (s.lastLove > 0 && s.day - s.lastLove == 1) { _v -= 0.08; }
	return wsc_clamp(_v, 0.2, 1.15);
}
function wsc_resolve_cycle(s, w, _is_her) {
	if (s.day < w.ov) { return; }
	if (w.preg.by == "") {
		var _recency = [0.65, 1, 0.85, 0.55, 0.3, 0.12];
		var _pool = [];
		var _none = 1;
		var _total = 0;
		var _men = [];
		for (var _i = 0; _i < array_length(w.encounters); _i++) {
			var _e = w.encounters[_i];
			var _ago = w.ov - _e.day;
			if (_ago < 0 || _ago > 5) { continue; }
			var _bias = 0.4;
			if (_is_her) {
				var _pull = 0;
				if (_e.by == "you") { _pull = wsc_your_pull(s) + (s.bond / 6); }
				else { _pull = wsc_rival_pull(s, _e.by) + (s.rivals[$ _e.by].heat / 8); }
				_bias = 0.85 + (_pull / 260);
			}
			var _p = 0.38 * _recency[_ago] * _e.v * _bias;
			array_push(_pool, { by: _e.by, p: _p });
			_none *= 1 - wsc_clamp(_p, 0, 0.9);
			_total += _p;
			if (!array_contains(_men, _e.by)) { array_push(_men, _e.by); }
		}
		if (array_length(_pool) > 0 && wsc_rnd(s) > _none) {
			var _roll = wsc_rnd(s) * _total;
			var _by = _pool[array_length(_pool) - 1].by;
			for (var _i = 0; _i < array_length(_pool); _i++) {
				_roll -= _pool[_i].p;
				if (_roll <= 0) { _by = _pool[_i].by; break; }
			}
			w.preg = { by: _by, day: s.day, known: false, tested: false, men: _men };
		}
	}
	w.ov += 27 + wsc_between(s, 0, 2);
	w.encounters = [];
}

// ----- Her day -----
function wsc_make_plan(s) {
	var _base = global.wsc_week[wsc_weekday(s)];
	var _plan = [];
	for (var _i = 0; _i < 3; _i++) {
		var _place = _base[_i];
		var _r = "";
		if (struct_exists(global.wsc_meet, _place)) {
			var _m = global.wsc_meet[$ _place];
			if (wsc_available(s, _m[0]) && wsc_rnd(s) < _m[1]) { _r = _m[0]; }
		}
		if (_place == "home") { _place = wsc_nest(s); }
		_plan[_i] = { place: _place, said: global.wsc_places[$ _place], r: _r, secret: false, invited: false, kind: "" };
	}
	s.plan = _plan;

	if (s.gone != "") {
		var _host = "";
		if (s.gone != "alone" && wsc_available(s, s.gone)) { _host = s.gone; }
		for (var _i = 0; _i < 3; _i++) {
			if (_plan[_i].place == wsc_nest(s)) {
				_plan[_i] = { place: "his", said: "", r: _host, secret: true, invited: false, kind: "" };
			}
		}
		return;
	}
	// Once it has gone as far as a kiss, some evenings are not where she says they are.
	var _order = wsc_rivals_by_heat(s);
	for (var _i = 0; _i < array_length(_order); _i++) {
		var _r = _order[_i];
		var _heat = s.rivals[$ _r].heat;
		if (_heat < 50 || !wsc_available(s, _r)) { continue; }
		var _fertile = wsc_fertile(s, s.her);
		var _p = ((_heat - 36) / 135) - (s.bond / 700);
		if (s.open) { _p += 0.12; }
		if (_fertile) { _p += 0.08; }
		if (s.open && s.terms == "window" && _fertile && s.her.preg.by == "") {
			if (wsc_rnd(s) < 0.4 + (s.trust / 170)) { _p = 0; }
		}
		if (wsc_rnd(s) < _p) {
			var _slot = 2;
			if (wsc_weekday(s) > 4 && wsc_rnd(s) < 0.35) { _slot = 1; }
			var _said = "";
			if (s.open) { _said = "With " + global.wsc_rivals[$ _r].name; }
			else { _said = wsc_pick(s, (s.stage == 0) ? global.wsc_vague : global.wsc_lies); }
			_plan[_slot] = { place: "his", said: _said, r: _r, secret: true, invited: false, kind: "" };
			// Now and then he comes to her flat. The map still shows what she told you
			if (s.stage < 2 && !s.open && wsc_rnd(s) < WSC_AT_HERS) { _plan[_slot].at_hers = true; }
			break;
		}
	}
}
function wsc_come_home(s) {
	if (s.gone != "" && s.gone != "alone") { wsc_add_heat(s, s.gone, -25); }
	s.gone = "";
	s.goneSince = 0;
	wsc_make_plan(s);
	s.plan[s.phase] = { place: wsc_nest(s), said: global.wsc_places[$ wsc_nest(s)], r: "", secret: false, invited: false, kind: "" };
}

/// @desc What happens between them in this part of the day: talk, flirt, kiss or sex.
function wsc_outcome(s, _p) {
	if (_p.kind != "") { return _p.kind; }
	var _heat = s.rivals[$ _p.r].heat;
	var _stage = wsc_stage(_heat);
	if (_stage == 3 && _p.secret) {
		_p.kind = (wsc_rnd(s) < 0.35 + ((_heat - 65) / 60)) ? "sex" : "kiss";
	} else {
		_p.kind = wsc_at(["talk", "flirt", "kiss", "kiss"], _stage);
	}
	return _p.kind;
}
function wsc_meet_rival(s, _p) {
	var r = _p.r;
	var _x = s.rivals[$ r];
	var _kind = wsc_outcome(s, _p);
	var _gap = wsc_rival_pull(s, r) - (wsc_your_pull(s) + ((s.bond - 40) * 0.22));
	var _gain = wsc_clamp(3 + (_gap / 8), 0.2, 5.6) * 0.8 * global.wsc_pressure[$ s.pressure].k;
	if (s.her.preg.known) { _gain *= 0.5; }
	wsc_add_heat(s, r, _gain);
	if (_kind == "kiss") { wsc_past_fool(s, s.her, (_x.heat >= 58) ? 0.3 : 0); }
	if (_kind != "sex") { return; }

	var _bare = 0;
	if (s.yielded == r || s.terms == "none") { _bare = 0.9; }
	else if (s.terms == "careful") { _bare = wsc_clamp(0.4 - (s.trust / 250) + ((_x.heat - 80) / 100), 0.03, 0.5); }
	// She wants a child once you are trying, or once she has settled with him
	else if (s.trying || (s.gone == r && s.day - s.goneSince > 14)) { _bare = wsc_clamp(0.25 + ((_x.heat - 65) / 45), 0.2, 0.9); }
	else { _bare = wsc_clamp(0.06 + ((_x.heat - 65) / 160), 0.05, 0.3); }
	// There is nothing left to be careful about
	if (s.her.preg.known) { _bare = 0.9; }
	var _inside = wsc_rnd(s) < _bare;
	wsc_past_sex(s, s.her, r, _inside);
	wsc_cam_record(s, _p);
	if (_inside && s.her.preg.by == "") {
		array_push(s.her.encounters, { by: r, day: s.day, v: 0.72 + (_x.traits.body / 500) });
	}
}

// ----- Side characters -----
/// @desc Closeness first, and then whatever she has offered.
function wsc_side_time(s, _name) {
	var w = s.women[$ _name];
	var _d = global.wsc_side[$ _name];
	var _pull = wsc_attraction(_d.weights, s.you);
	if (!w.on) {
		w.bond = wsc_clamp(w.bond + wsc_clamp(1.6 + ((_pull - 40) / 9), 0.6, 4));
		if (w.bond >= _d.intimate_at && _pull >= 44) {
			wsc_push(s, "offer_" + _name);
			return "";
		}
		var _t = wsc_pick(s, global.wsc_side_text[$ _name].time);
		if (w.bond >= 40 && _pull < 44) { _t += " She likes you. You have a feeling that she is waiting to be impressed."; }
		return _t;
	}
	var _bare = w.bond >= _d.try_at;
	if (_bare && w.preg.by == "") { array_push(w.encounters, { by: "you", day: s.day, v: wsc_virility(s) }); }
	wsc_past_sex(s, w, "you", _bare || w.preg.known);
	w.bond = wsc_clamp(w.bond + 3);
	s.lastLove = s.day;
	if (s.stage > 0 && !s.open && !w.blessed && !w.found && s.gone == "" && wsc_rnd(s) < _d.risk) {
		w.found = true;
		wsc_push(s, "found_out", _name);
	}
	if (w.preg.known) { return global.wsc_side_text[$ _name].pregnant; }
	return _bare ? global.wsc_side_text[$ _name].trying : global.wsc_side_text[$ _name].careful;
}

// ----- Actions -----
/// @desc The actions on offer now: [{ name, place, label, hint, cost, money, why }]. why is "" if you can.
function wsc_actions(s) {
	var _out = [];
	if (s.over || array_length(s.queue) > 0) { return _out; }
	for (var _i = 0; _i < array_length(global.wsc_action_ids); _i++) {
		var _a = global.wsc_action_list[$ global.wsc_action_ids[_i]];
		if (!array_contains(_a.phases, s.phase)) { continue; }
		if (!_a.cond(s)) { continue; }
		var _label = wsc_by_stage(s, _a, "label");
		// With her at home means her flat, until she moves in
		var _place = _a.place;
		if (_place == "her") { _place = wsc_nest(s); }
		if (_place == "with") { _place = s.plan[s.phase].place; }
		var _hint = _a.hint;
		if (_a.name == "love" && s.her.preg.known) { _hint = "Be close to her"; }
		else if (_a.name == "love" && !s.trying) { _hint = "You are being careful, for now"; }
		var _why = "";
		if (_a.side != "" && s.women[$ _a.side].on) {
			_label = "Spend the " + string_lower(global.wsc_phases[s.phase]) + " with " + global.wsc_side[$ _a.side].name;
		}
		if (_a.name == "watch" && s.plan[s.phase].place != wsc_nest(s)) { _label = "Go with her, and watch"; }
		if (_a.has_odds) { _hint = string(round(wsc_clamp(_a.odds(s), 0, 1) * 100)) + "% chance " + _a.odds_text; }
		_why = _a.need(s);
		if (_why != "") { _hint = _a.hint; }
		else if (s.energy < _a.cost) { _why = "Too tired"; }
		else if (s.money < _a.money) { _why = "You need $" + string(_a.money); }
		array_push(_out, { name: _a.name, place: _place, label: _label, hint: _hint, cost: _a.cost, money: _a.money, why: _why });
	}
	return _out;
}
/// @desc Does one action. Returns false if it is not on offer.
function wsc_act(s, _name) {
	var _list = wsc_actions(s);
	var _ok = false;
	for (var _i = 0; _i < array_length(_list); _i++) {
		if (_list[_i].name == _name && _list[_i].why == "") { _ok = true; }
	}
	if (!_ok) { return false; }

	var _a = global.wsc_action_list[$ _name];
	s.energy -= _a.cost;
	s.money -= _a.money;
	s.last_id = "";
	s.last_text = "";
	if (_name != "wait" && _name != "rest" && _name != "shift") { s.effort += 1; }
	var _text = (_a.side != "") ? wsc_side_time(s, _a.side) : _a.run(s);
	if (_text != "") {
		s.last_id = "act_" + _name;
		s.last_text = wsc_say(s, _text);
		wsc_note(s, s.last_text);
	}
	if (!_a.free) { s.hold = true; }
	wsc_settle(s);
	return true;
}
function wsc_skip_day(s) {
	var _day = s.day;
	repeat (3) {
		if (s.day == _day && array_length(s.queue) == 0 && !s.over) { wsc_act(s, "wait"); }
	}
}

// ----- Scenes -----
/// @desc The scene waiting for an answer: { name, arg, title, text, choices:[{ index, label, hint }] }
function wsc_scene(s) {
	var _q = s.queue[0];
	var _d = global.wsc_scenes[$ _q.scene];
	var _lines = _d[$ "text" + string(s.stage)] ?? (_d[$ "text"] ?? []);
	if (array_length(_q.lines) > 0) { _lines = _q.lines; }
	var _out = { name: _q.scene, arg: _q.arg, title: wsc_say(s, wsc_by_stage(s, _d, "title"), _q.arg), text: [], choices: [] };
	for (var _i = 0; _i < array_length(_lines); _i++) {
		array_push(_out.text, wsc_say(s, _lines[_i], _q.arg));
	}
	for (var _i = 0; _i < array_length(_d.choices); _i++) {
		var _c = _d.choices[_i];
		if (!wsc_choice_open(s, _c, _q.arg)) { continue; }
		var _hint = _c[$ "hint"] ?? "";
		var _check = _c[$ "check"];
		if (!is_undefined(_check)) {
			_hint = global.wsc_traits[$ _check.trait].name + ", " + string(round(wsc_odds(s, _check) * 100)) + "%";
		}
		array_push(_out.choices, { index: _i, label: wsc_say(s, wsc_by_stage(s, _c, "label"), _q.arg), hint: _hint });
	}
	return _out;
}
function wsc_choice_open(s, _choice, _arg) {
	if (s.stage < (_choice[$ "from"] ?? 0) || s.stage > (_choice[$ "upto"] ?? 2)) { return false; }
	var _cond = _choice[$ "cond"];
	if (is_undefined(_cond)) { return true; }
	return _cond(s, _arg, _choice);
}
/// @desc Answers the waiting scene with one of its choices.
function wsc_choose(s, _index) {
	if (array_length(s.queue) == 0) { return false; }
	var _q = s.queue[0];
	var _c = global.wsc_scenes[$ _q.scene].choices[_index];
	if (!wsc_choice_open(s, _c, _q.arg)) { return false; }
	array_delete(s.queue, 0, 1);

	var _o = _c;
	var _check = _c[$ "check"];
	if (!is_undefined(_check)) { _o = (wsc_rnd(s) < wsc_odds(s, _check)) ? _c.ok : _c.fail; }
	var _fx = _o[$ "fx"];
	if (!is_undefined(_fx)) { wsc_fx(s, _fx); }
	var _text = wsc_by_stage(s, _o, "text");
	var _run = _o[$ "run"];
	if (!is_undefined(_run)) {
		var _said = _run(s, _q.arg, _c);
		if (is_string(_said)) { _text = _said; }
	}
	s.last_id = "scene_" + _q.scene;
	s.last_text = wsc_say(s, _text, _q.arg);
	wsc_note(s, s.last_text);
	if (_q.scene != "opening") { s.effort += 0.5; }
	wsc_settle(s);
	return true;
}
function wsc_settle(s) {
	if (array_length(s.queue) == 0 && s.hold) {
		s.hold = false;
		wsc_end_phase(s);
	}
}

// ----- Time -----
function wsc_end_phase(s) {
	var _p = s.plan[s.phase];
	if (_p.r != "") {
		wsc_meet_rival(s, _p);
		wsc_hers_ask(s, _p.r);
		wsc_maybe_dates(s, _p.r);
	}
	if (s.phase < 2) { s.phase += 1; }
	else { wsc_night(s); }
	if (!s.over) {
		wsc_phone_tick(s);
		wsc_hers_tick(s);
	}
}
/// @desc Each time she meets a man she likes enough, she may decide that it is a real thing.
function wsc_maybe_dates(s, r) {
	var _heat = s.rivals[$ r].heat;
	if (_heat < WSC_HIS_DATE_AT || s.gone != "" || s.stage == 2 || s.open || s.day >= s.days || array_length(s.queue) > 0) { return; }
	var _p = 0.05 + ((_heat - WSC_HIS_DATE_AT) / 300);
	if (s.stage == 0) {
		if (wsc_rnd(s) < _p) { wsc_push(s, "official", r); }
	}
	// She would have to leave you for him, so she has to want him more
	else if (_heat > s.bond && wsc_rnd(s) < _p / 2) { wsc_push(s, "forhim", r); }
}
function wsc_night(s) {
	wsc_resolve_cycle(s, s.her, true);
	wsc_night_side(s);

	// Wear and tear
	for (var _i = 0; _i < array_length(global.wsc_rival_ids); _i++) {
		var _x = s.rivals[$ global.wsc_rival_ids[_i]];
		var _strong = global.wsc_rivals[$ global.wsc_rival_ids[_i]].trait;
		if (_x.deter > 0) { _x.deter -= 1; _x.heat = wsc_clamp(_x.heat - 0.6); }
		else { _x.heat = wsc_clamp(_x.heat - 0.15); }
		_x.traits[$ _strong] = wsc_clamp(_x.traits[$ _strong] + 0.06);
	}
	s.bond = wsc_clamp(s.bond - ((s.day - s.lastTouch >= 4) ? 1 : 0.5));
	s.suspicion = wsc_clamp(s.suspicion - 3);
	if (s.boost > 0) { s.boost -= 1; }
	if (s.vitamins > 0) { s.vitamins -= 1; }

	// News first. On the last night it is left for the ending to tell.
	var _preg = s.her.preg;
	if (_preg.by != "" && !_preg.known && s.day >= _preg.day + 14 && s.day < s.days) {
		_preg.known = true;
		if (s.gone == "" && s.stage == 0) {
			_preg.tested = true;
			wsc_report(s, "{her} tells you over coffee, turning the cup round and round. She is pregnant, and it is " + global.wsc_rivals[$ _preg.by].name + "'s.");
		}
		else if (s.gone != "") { wsc_report(s, "{her} rings you. She wants you to hear it from her: she is pregnant."); }
		else { wsc_push(s, "positive"); }
	}
	// She may have had enough
	if (s.gone == "" && array_length(s.queue) == 0) {
		var _heat = s.rivals[$ wsc_top_rival(s)].heat;
		if (s.stage > 0 && s.bond < 14 && wsc_rnd(s) < 0.07) { wsc_push(s, "leaves"); }
		else if (s.stage > 0 && _heat >= 82 && s.bond < 34 && !s.open && wsc_rnd(s) < 0.04) { wsc_push(s, "leaves"); }
	}
	if (wsc_weekday(s) == 6) { wsc_pay_rent(s); }
	if (s.gone == "" && !s.open && array_length(s.queue) == 0) { wsc_maybe_clue(s); }

	if (s.day >= s.days) { wsc_finish(s); return; }
	s.day += 1;
	s.phase = 0;
	s.energy = wsc_clamp(s.energy + 42);
	wsc_make_plan(s);
	if (array_length(s.queue) == 0 && s.gone == "") { wsc_maybe_event(s); }
}
/// @desc The other women are being courted too, whether or not you are looking.
function wsc_night_side(s) {
	for (var _i = 0; _i < array_length(global.wsc_side_ids); _i++) {
		var _name = global.wsc_side_ids[_i];
		var _d = global.wsc_side[$ _name];
		var w = s.women[$ _name];
		if (s.day == w.ov && w.preg.by == "" && wsc_rnd(s) < 0.1 * global.wsc_pressure[$ s.pressure].k * (1 - (w.bond / 110))) {
			var _best = "";
			var _second = "";
			for (var _j = 0; _j < array_length(global.wsc_rival_ids); _j++) {
				var _r = global.wsc_rival_ids[_j];
				var _pull = wsc_attraction(_d.weights, s.rivals[$ _r].traits);
				if (_best == "" || _pull > wsc_attraction(_d.weights, s.rivals[$ _best].traits)) { _second = _best; _best = _r; }
				else if (_second == "" || _pull > wsc_attraction(_d.weights, s.rivals[$ _second].traits)) { _second = _r; }
			}
			var _who = (wsc_rnd(s) < 0.65) ? _best : _second;
			array_push(w.encounters, { by: _who, day: s.day - 1, v: 2.6 });
			wsc_past_sex(s, w, _who, true);
		}
		wsc_resolve_cycle(s, w, false);
		if (w.preg.by != "" && !w.preg.known && s.day >= w.preg.day + 14) {
			w.preg.known = true;
			if (w.preg.by == "you") { wsc_report(s, _d.name + " is pregnant. She tells you quietly, and only you. It is yours."); }
			else { wsc_report(s, _d.name + " is pregnant. Nobody has to tell you whose it is. " + global.wsc_rivals[$ w.preg.by].name + " has bought the whole Lantern a drink."); }
		}
	}
}
function wsc_pay_rent(s) {
	var _rent = wsc_rent(s);
	if (s.money >= _rent) {
		s.money -= _rent;
		wsc_report(s, "Rent paid: $" + string(_rent) + ".");
		return;
	}
	s.money = 0;
	wsc_fx(s, { bond: (s.stage == 2) ? -8 : -2, status: -4 });
	wsc_report(s, (s.gone == "" && s.stage == 2) ? "You are short on the rent. {her} makes up the difference and says nothing, which is loud." : "You are short on the rent. The landlord makes a note of it, slowly, so that you can watch.");
}
function wsc_maybe_clue(s) {
	var _c = [];
	for (var _i = 0; _i < array_length(global.wsc_rival_ids); _i++) {
		var _r = global.wsc_rival_ids[_i];
		if (s.rivals[$ _r].known < wsc_stage(s.rivals[$ _r].heat)) { array_push(_c, _r); }
	}
	if (array_length(_c) > 0 && wsc_rnd(s) < 0.12) {
		var _who = wsc_pick(s, _c);
		s.rivals[$ _who].known += 1;
		wsc_report(s, wsc_pick(s, (s.stage == 2) ? global.wsc_clues[$ _who] : global.wsc_clues_apart[$ _who]));
	}
}
/// @desc Fixed dates first, then something random on some nights.
function wsc_maybe_event(s) {
	var _dated = "";
	var _pool = [];
	for (var _i = 0; _i < array_length(global.wsc_scene_ids); _i++) {
		var _name = global.wsc_scene_ids[_i];
		if (struct_exists(s.seen, _name)) { continue; }
		var _d = global.wsc_scenes[$ _name];
		if (s.stage < (_d[$ "from"] ?? 0) || s.stage > (_d[$ "upto"] ?? 2)) { continue; }
		var _on = _d[$ "day"] ?? -1;
		var _from_end = _d[$ "from_end"] ?? -1;
		if (_from_end >= 0) { _on = s.days - _from_end; }
		var _when = _d[$ "when_ok"];
		if (!is_undefined(_when)) {
			if (!_when(s)) { continue; }
		}
		// A dated scene waits up to four days if something else was in the way
		if (_on >= 0 && s.day >= _on && s.day <= _on + 4 && _dated == "") { _dated = _name; }
		if (_d[$ "is_random"] ?? false) { array_push(_pool, _name); }
	}
	var _pick = _dated;
	if (_pick == "" && array_length(_pool) > 0 && wsc_rnd(s) < 0.2) { _pick = wsc_pick(s, _pool); }
	if (_pick != "") {
		s.seen[$ _pick] = true;
		wsc_push(s, _pick);
	}
}

// ----- Endings -----
function wsc_finish(s) {
	var _p = s.her.preg;
	var _tally = { you: 0 };
	for (var _i = 0; _i < array_length(global.wsc_rival_ids); _i++) { _tally[$ global.wsc_rival_ids[_i]] = 0; }
	if (_p.by != "") { _tally[$ _p.by] += 1; }
	var _mother = "";
	for (var _i = 0; _i < array_length(global.wsc_side_ids); _i++) {
		var _by = s.women[$ global.wsc_side_ids[_i]].preg.by;
		if (_by == "") { continue; }
		_tally[$ _by] += 1;
		if (_by == "you" && _mother == "") { _mother = global.wsc_side_ids[_i]; }
	}
	var _his = (_p.by != "" && _p.by != "you") ? _p.by : "";

	var _end = "tried";
	if (_tally.you >= 2) { _end = "dynasty"; }
	else if (_p.by == "you") {
		if (s.gone != "") { _end = "elsewhere"; }
		else if (s.open || (s.watched >= 4 && s.taste >= 50)) { _end = "watched_won"; }
		else { _end = "chose_you"; }
	}
	else if (_mother != "") { _end = "branch"; }
	else if (_his != "") {
		if (s.gone != "" || s.stage == 0) { _end = "replaced"; }
		else if (s.yielded != "") { _end = "gift"; }
		else if (s.open || _p.tested || s.taste >= 50) { _end = "accepted"; }
		else { _end = "cuckoo"; }
	}
	else if (s.flags.content) { _end = "content"; }
	else if (s.gone != "") { _end = "alone"; }
	else if (s.effort < s.days * 0.45) { _end = "passive"; }
	else if (s.stage == 0) { _end = "friend"; }

	var _text = [wsc_by_stage(s, global.wsc_endings[$ _end], "text")];
	if (_p.by != "" && !_p.known) { array_push(_text, "The test came three weeks later. It had already been decided by then."); }
	if (_end == "dynasty") {
		if (_his != "") { array_push(_text, "{her}'s child is {r}'s. You are godfather, which was somebody's idea of tact."); }
		else if (_p.by == "you") { array_push(_text, (s.gone != "") ? "{her} raises hers without you." : ((s.stage == 2) ? "{her} is raising hers with you." : "{her} is raising hers with you, between her flat and yours.")); }
	}
	if (_end == "branch") {
		array_push(_text, global.wsc_side_text[$ _mother].ending);
		if (_his != "") { array_push(_text, "{her}'s child is {r}'s."); }
		else { array_push(_text, (s.gone != "") ? "{her} sends a card. She means it." : ((s.stage == 0) ? "{her} was the first person you told. She cried, and said they were good tears." : "You and {her} have a lot to talk about, and you have started.")); }
	}
	if (s.watched > 0 && _end != "watched_won" && _end != "gift") {
		array_push(_text, (s.taste >= 50) ? "Some nights you still walk past his window, and slow down." : "You never told anyone what you saw through that window, or how long you stayed.");
	}
	for (var _i = 0; _i < array_length(_text); _i++) { _text[_i] = wsc_say(s, _text[_i], _his); }
	s.ending = { name: _end, title: wsc_by_stage(s, global.wsc_endings[$ _end], "title"), text: _text, success: _tally.you > 0, tally: _tally };
	s.over = true;
	s.queue = [];
	s.hold = false;
}

// ----- Saving -----
// The game being played is kept in WSC_SAVE_FILE after every move. Slots are the player's own saves.
#macro WSC_SAVE_FILE "who_she_chose.json"
#macro WSC_SLOTS 6

/// @desc Writes a game to a file. Returns whether it worked.
function wsc_write(_file, _data) {
	var _f = file_text_open_write(_file);
	if (_f < 0) { return false; }
	file_text_write_string(_f, json_stringify(_data));
	file_text_close(_f);
	return true;
}
/// @desc What is in a file, or undefined if there is nothing that can be read.
function wsc_read(_file) {
	if (!file_exists(_file)) { return undefined; }
	var _f = file_text_open_read(_file);
	if (_f < 0) { return undefined; }
	var _t = file_text_read_string(_f);
	file_text_close(_f);
	try {
		return json_parse(_t);
	} catch (_error) {
		show_debug_message("Save could not be read: " + string(_error));
	}
	return undefined;
}
function wsc_is_game(_s) {
	if (!is_struct(_s) || !struct_exists(_s, "v") || _s.v != 1) { return false; }
	// Games from before dating and marriage: she already lived with you, and wanted a child
	if (!struct_exists(_s, "stage")) {
		_s.stage = 2;
		_s.trying = true;
	}
	// Games from before sizes
	if (!struct_exists(_s, "inches")) { _s.inches = WSC_SIZE_MIN; }
	if (!struct_exists(_s, "phone")) { wsc_add_phone(_s); }
	// Games from before she had texts of her own
	if (!struct_exists(_s.phone, "hers")) { _s.phone.hers = wsc_new_hers(); }
	if (!struct_exists(_s.phone, "cam")) { _s.phone.cam = wsc_new_cam(); }
	wsc_add_pasts(_s);
	return true;
}
function wsc_save(s) { return wsc_write(WSC_SAVE_FILE, s); }
/// @desc The game being played, or undefined.
function wsc_load() {
	var _s = wsc_read(WSC_SAVE_FILE);
	return wsc_is_game(_s) ? _s : undefined;
}
function wsc_slot_file(_slot) { return "who_she_chose_slot_" + string(_slot) + ".json"; }
/// @desc Saves to a slot, 1 to WSC_SLOTS, with the date to show in the menu. Returns whether it worked.
function wsc_save_slot(s, _slot) {
	var _months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
	var _minute = ((current_minute < 10) ? "0" : "") + string(current_minute);
	var _when = string(current_day) + " " + _months[current_month - 1] + ", " + string(current_hour) + ":" + _minute;
	return wsc_write(wsc_slot_file(_slot), { saved: _when, game: s });
}
/// @desc What a slot holds, { saved, game }, or undefined if it is empty.
function wsc_load_slot(_slot) {
	var _d = wsc_read(wsc_slot_file(_slot));
	if (is_struct(_d) && struct_exists(_d, "game") && struct_exists(_d, "saved") && wsc_is_game(_d.game)) { return _d; }
	return undefined;
}
function wsc_delete_slot(_slot) {
	if (file_exists(wsc_slot_file(_slot))) { file_delete(wsc_slot_file(_slot)); }
}
