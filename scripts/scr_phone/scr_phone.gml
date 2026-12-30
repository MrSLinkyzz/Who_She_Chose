// The smartphone: whose numbers you have, the messages, and what comes from the store.
// What people write is in scr_texts, what the store sells in scr_store, the screens in scr_ui_phone.
//
// s.phone holds { people, hers, cam, latest, orders, owned }.
//   people[$ name]: { number, ignored, chat, unread, sent, ask, ask_day, about, had }
//     chat: [{ me, text, day }]    sent: the day you last started a conversation
//     ask: the text of theirs that is waiting for an answer, or ""    had: the day each text last came
//     about: the rival she was with when she wrote, or ""

//   hers[$ rival]: her own chat with him, { number, chat, unread, had }. In it, "me" is her, and "level"
//     is how far it had gone. It goes on whether or not you have the interceptor to read it with.

// How friendly somebody has to be before you can ask for their number
#macro WSC_NUMBER_AT 30
#macro WSC_CHAT_MAX 40

global.wsc_phone_ids = ["her", "jonah", "dorian", "eli", "victor", "tess", "noor", "ines"];

function wsc_new_phone() {
	var _people = {};
	for (var _i = 0; _i < array_length(global.wsc_phone_ids); _i++) {
		_people[$ global.wsc_phone_ids[_i]] = { number: false, ignored: false, chat: [], unread: 0, sent: 0, ask: "", ask_day: 0, about: "", had: {} };
	}
	return { people: _people, hers: wsc_new_hers(), cam: wsc_new_cam(), latest: "", orders: [], owned: {} };
}
/// @desc Gives a phone to a game from before phones, with the numbers you would have by now.
function wsc_add_phone(s) {
	s.phone = wsc_new_phone();
	for (var _i = 0; _i < array_length(global.wsc_rival_ids); _i++) {
		var _r = global.wsc_rival_ids[_i];
		if (!struct_exists(s.rivals[$ _r], "pal")) { s.rivals[$ _r].pal = global.wsc_rivals[$ _r].pal; }
	}
	s.phone.people[$ "jonah"].number = true;
	if (s.stage > 0) { s.phone.people[$ "her"].number = true; }
	for (var _i = 0; _i < array_length(global.wsc_side_ids); _i++) {
		var _w = global.wsc_side_ids[_i];
		if (s.women[$ _w].on) { s.phone.people[$ _w].number = true; }
	}
}

// ----- People -----
function wsc_is_rival(_who) { return struct_exists(global.wsc_rivals, _who); }
function wsc_person_name(s, _who) {
	if (_who == "her") { return s.her_name; }
	return wsc_is_rival(_who) ? global.wsc_rivals[$ _who].name : global.wsc_side[$ _who].name;
}
/// @desc How much somebody likes you, 0 to 100. Rivals can be friends too.
function wsc_friendly(s, _who) {
	if (_who == "her") { return s.bond; }
	return wsc_is_rival(_who) ? s.rivals[$ _who].pal : s.women[$ _who].bond;
}
function wsc_has_number(s, _who) { return s.phone.people[$ _who].number; }
/// @desc Texts from somebody you ignore still arrive, but the phone does not open by itself.
function wsc_is_ignored(s, _who) { return s.phone.people[$ _who][$ "ignored"] ?? false; }
/// @desc Why you cannot ask for a number yet, or "".
function wsc_number_need(s, _who) {
	if (wsc_friendly(s, _who) >= WSC_NUMBER_AT) { return ""; }
	return ((_who == "her") ? "Interest " : "Friendly ") + string(floor(wsc_friendly(s, _who))) + " of " + string(WSC_NUMBER_AT);
}
/// @desc Puts somebody in your phone. They write first, so that you have theirs too.
function wsc_give_number(s, _who) {
	if (wsc_has_number(s, _who)) { return; }
	s.phone.people[$ _who].number = true;
	wsc_text_in(s, _who, global.wsc_texts[$ _who].hello);
}
/// @desc Is this rival in his usual place, or somewhere with her that he is not telling you about?
function wsc_rival_about(s, r) {
	var _p = s.plan[s.phase];
	return !(_p.r == r && _p.secret);
}
/// @desc Time with a rival, as friends. The better you know him, the slower it goes.
function wsc_pal_time(s, r) {
	wsc_fx(s, { pal: wsc_one(r, 8 * (1.1 - (s.rivals[$ r].pal / 100))) });
	// He cannot be with her while he is with you
	wsc_add_heat(s, r, -1);
	return wsc_pick(s, global.wsc_pal_text[$ r]);
}
/// @desc { name: value }, when the name is only known while playing.
function wsc_one(_name, _value) {
	var _out = {};
	_out[$ _name] = _value;
	return _out;
}

// ----- Messages -----
function wsc_chat_add(s, _who, _me, _text) {
	var _chat = s.phone.people[$ _who].chat;
	array_push(_chat, { me: _me, text: wsc_say(s, _text, _who), day: s.day });
	if (array_length(_chat) > WSC_CHAT_MAX) { array_delete(_chat, 0, 1); }
}
/// @desc A text arrives.
function wsc_text_in(s, _who, _text) {
	wsc_chat_add(s, _who, false, _text);
	s.phone.people[$ _who].unread += 1;
	s.phone.latest = _who;
}
function wsc_unread(s) {
	var _n = 0;
	for (var _i = 0; _i < array_length(global.wsc_phone_ids); _i++) { _n += s.phone.people[$ global.wsc_phone_ids[_i]].unread; }
	return _n;
}
/// @desc Does an entry of scr_texts fit how things are now?
function wsc_text_fits(s, _who, _e) {
	if (s.stage < (_e[$ "from"] ?? 0) || s.stage > (_e[$ "upto"] ?? 2)) { return false; }
	if (_who == "her" && (_e[$ "gone"] ?? false) != (s.gone != "")) { return false; }
	var _cond = _e[$ "cond"];
	if (is_undefined(_cond)) { return true; }
	return _cond(s, _who);
}
/// @desc The entry somebody is waiting to hear about, or undefined.
function wsc_text_asked(s, _who) {
	var _ask = s.phone.people[$ _who].ask;
	if (_ask == "") { return undefined; }
	var _all = global.wsc_texts[$ _who].writes;
	for (var _i = 0; _i < array_length(_all); _i++) {
		if (_all[_i].key == _ask) { return _all[_i]; }
	}
	return undefined;
}
/// @desc What you could write now: { answer, list: [{ index, text }], note }. note says why the list is empty.
function wsc_text_options(s, _who) {
	var _out = { answer: false, list: [], note: "" };
	var _p = s.phone.people[$ _who];
	var _asked = wsc_text_asked(s, _who);
	if (!is_undefined(_asked)) {
		_out.answer = true;
		for (var _i = 0; _i < array_length(_asked.answers); _i++) {
			array_push(_out.list, { index: _i, text: wsc_say(s, _asked.answers[_i].text, _who) });
		}
		return _out;
	}
	if (_p.sent == s.day) {
		_out.note = "That is enough for today. Write again tomorrow.";
		return _out;
	}
	// Three at a time, and different ones each day
	var _all = global.wsc_texts[$ _who].says;
	var _n = array_length(_all);
	for (var _i = 0; _i < _n && array_length(_out.list) < 3; _i++) {
		var _at = (_i + s.day) % _n;
		if (wsc_text_fits(s, _who, _all[_at])) { array_push(_out.list, { index: _at, text: wsc_say(s, _all[_at].text, _who) }); }
	}
	return _out;
}
/// @desc Sends one of wsc_text_options. Returns whether it was on offer. The reply is there at once.
function wsc_text_send(s, _who, _index) {
	if (s.over || !wsc_has_number(s, _who)) { return false; }
	var _options = wsc_text_options(s, _who);
	var _ok = false;
	for (var _i = 0; _i < array_length(_options.list); _i++) { if (_options.list[_i].index == _index) { _ok = true; } }
	if (!_ok) { return false; }

	var _p = s.phone.people[$ _who];
	var _e = _options.answer ? wsc_text_asked(s, _who).answers[_index] : global.wsc_texts[$ _who].says[_index];
	if (_options.answer) { _p.ask = ""; }
	else { _p.sent = s.day; }
	wsc_chat_add(s, _who, true, _e.text);
	// Picked first, so that every message moves the dice on
	var _reply = wsc_pick(s, _e.reply);
	var _run = _e[$ "run"];
	if (!is_undefined(_run)) {
		var _said = _run(s, _who);
		if (_said != "") { _reply = _said; }
	}
	var _fx = _e[$ "fx"];
	if (!is_undefined(_fx)) { wsc_fx(s, _fx); }
	if (_who == "her" && s.gone == "") { s.lastTouch = s.day; }
	wsc_chat_add(s, _who, false, _reply);
	return true;
}

// ----- As time passes -----
/// @desc Called in every new part of the day: parcels first, and then somebody may write.
function wsc_phone_tick(s) {
	if (s.phase == 0) { wsc_deliver(s); }
	var _who_can = [];
	var _numbers = 0;
	for (var _i = 0; _i < array_length(global.wsc_phone_ids); _i++) {
		var _who = global.wsc_phone_ids[_i];
		var _p = s.phone.people[$ _who];
		if (!_p.number) { continue; }
		_numbers += 1;
		// Nobody waits for ever
		if (_p.ask != "" && s.day - _p.ask_day >= 3) { _p.ask = ""; }
		if (_p.ask != "" || array_length(wsc_texts_due(s, _who)) == 0) { continue; }
		// She writes more than the others do
		repeat ((_who == "her") ? 3 : 1) { array_push(_who_can, _who); }
	}
	if (array_length(_who_can) == 0 || wsc_rnd(s) > min(0.36, 0.1 + (_numbers * 0.05))) { return; }
	var _from = wsc_pick(s, _who_can);
	var _e = wsc_pick(s, wsc_texts_due(s, _from));
	var _one = s.phone.people[$ _from];
	_one.had[$ _e.key] = s.day;
	_one.about = s.plan[s.phase].r;
	if (array_length(_e.answers) > 0) {
		_one.ask = _e.key;
		_one.ask_day = s.day;
	}
	wsc_text_in(s, _from, _e.text);
	var _on = _e[$ "on"];
	if (!is_undefined(_on)) { _on(s, _from); }
}
/// @desc What somebody might write now. New things first, and old ones again after three weeks.
function wsc_texts_due(s, _who) {
	var _new = [];
	var _old = [];
	var _all = global.wsc_texts[$ _who].writes;
	var _had = s.phone.people[$ _who].had;
	for (var _i = 0; _i < array_length(_all); _i++) {
		var _e = _all[_i];
		if (!wsc_text_fits(s, _who, _e)) { continue; }
		if (!struct_exists(_had, _e.key)) { array_push(_new, _e); }
		else if (!(_e[$ "once"] ?? false) && s.day - _had[$ _e.key] >= 21) { array_push(_old, _e); }
	}
	return (array_length(_new) > 0) ? _new : _old;
}

// ----- Her own texts -----
// Her interest in a rival when he asks for her number
#macro WSC_HIS_NUMBER_AT 25

function wsc_new_hers() {
	var _out = {};
	for (var _i = 0; _i < array_length(global.wsc_rival_ids); _i++) {
		_out[$ global.wsc_rival_ids[_i]] = { number: false, chat: [], unread: 0, had: {} };
	}
	return _out;
}
function wsc_can_intercept(s) { return wsc_owned(s, "interceptor") > 0; }
/// @desc How bold they are with each other: a place in "levels", 0 to 4.
function wsc_hers_level(s, r) {
	return wsc_stage(s.rivals[$ r].heat) + ((s.rivals[$ r].heat >= 82) ? 1 : 0);
}
/// @desc He asks for her number, once she likes him enough. Called when they meet.
function wsc_hers_ask(s, r) {
	var _c = s.phone.hers[$ r];
	if (_c.number || s.rivals[$ r].heat < WSC_HIS_NUMBER_AT) { return; }
	_c.number = true;
	wsc_hers_add(s, r, global.wsc_her_texts[$ r].hello, 0);
}
/// @desc Adds an exchange to their chat. A text that starts with ">" is hers.
function wsc_hers_add(s, r, _lines, _level) {
	var _c = s.phone.hers[$ r];
	var _p = s.plan[2];
	for (var _i = 0; _i < array_length(_lines); _i++) {
		var _me = string_copy(_lines[_i], 1, 1) == ">";
		var _text = _me ? string_copy(_lines[_i], 2, string_length(_lines[_i]) - 1) : _lines[_i];
		_text = wsc_say(s, string_replace_all(_text, "{said}", _p.said), r);
		array_push(_c.chat, { me: _me, text: _text, day: s.day, level: _level });
		_c.unread += 1;
	}
	while (array_length(_c.chat) > WSC_CHAT_MAX) { array_delete(_c.chat, 0, 1); }
	_c.unread = min(_c.unread, array_length(_c.chat));
}
/// @desc Picks an exchange from a list that has not been used for three weeks. Returns whether there was one.
function wsc_hers_from(s, r, _name, _list, _level) {
	var _had = s.phone.hers[$ r].had;
	var _free = [];
	for (var _i = 0; _i < array_length(_list); _i++) {
		var _key = _name + string(_i);
		if (!struct_exists(_had, _key) || s.day - _had[$ _key] >= 21) { array_push(_free, _i); }
	}
	if (array_length(_free) == 0) { return false; }
	var _n = wsc_pick(s, _free);
	_had[$ _name + string(_n)] = s.day;
	wsc_hers_add(s, r, _list[_n], _level);
	return true;
}
/// @desc In every new part of the day, she and the men may write to each other.
function wsc_hers_tick(s) {
	for (var _i = 0; _i < array_length(global.wsc_rival_ids); _i++) {
		var r = global.wsc_rival_ids[_i];
		if (!s.phone.hers[$ r].number) { continue; }
		var _t = global.wsc_her_texts[$ r];
		var _level = wsc_hers_level(s, r);
		var _now = s.plan[s.phase];
		var _later = s.plan[2];
		if (s.phase == 0 && s.gone == "" && _later.secret && _later.r == r) {
			// They are meeting tonight, and this is where it says so
			var _own = (s.stage > 0 && !s.open) ? [["What did you tell {you}?", ">\"{said}.\" He didn't even look up."]] : [];
			var _hers_tonight = wsc_meet_at(_later) == "hers";
			var _lines = _hers_tonight ? global.wsc_her_texts_hers : _t.tonight;
			for (var _j = 0; _j < array_length(_lines); _j++) { array_push(_own, _lines[_j]); }
			wsc_hers_from(s, r, _hers_tonight ? "tonight_hers" : "tonight", _own, max(2, _level));
			continue;
		}
		// Nobody writes while they are in the same room
		if (_now.r == r || wsc_rnd(s) > 0.05 + (s.rivals[$ r].heat / 420)) { continue; }
		var _dice = wsc_rnd(s);
		if (s.gone == r && _dice < 0.4 && wsc_hers_from(s, r, "couple", _t.couple, 3)) { continue; }
		if (_level >= 2 && s.gone == "" && _dice < 0.25) {
			if (s.open && wsc_hers_from(s, r, "open", global.wsc_her_texts_open, _level)) { continue; }
			if (!s.open && s.stage > 0 && wsc_hers_from(s, r, "behind", global.wsc_her_texts_behind, _level)) { continue; }
		}
		if (_level >= 3 && s.her.preg.by == "" && wsc_fertile(s, s.her) && _dice > 0.6 && wsc_hers_from(s, r, "fertile", global.wsc_her_texts_fertile, _level)) { continue; }
		wsc_hers_from(s, r, "level" + string(_level) + "_", _t.levels[_level], _level);
	}
}
/// @desc You read one of her chats, and find out what it gives away.
function wsc_hers_read(s, r) {
	var _c = s.phone.hers[$ r];
	var _most = 0;
	for (var _i = 0; _i < array_length(_c.chat); _i++) { _most = max(_most, _c.chat[_i].level); }
	s.rivals[$ r].known = max(s.rivals[$ r].known, min(3, _most));
	// The first look at something new does something to you
	if (_c.unread > 0 && _most >= 2) { wsc_fx(s, { taste: 2 }); }
	_c.unread = 0;
}
function wsc_unread_hers(s) {
	if (!wsc_can_intercept(s)) { return 0; }
	var _n = 0;
	for (var _i = 0; _i < array_length(global.wsc_rival_ids); _i++) { _n += s.phone.hers[$ global.wsc_rival_ids[_i]].unread; }
	return _n;
}

// ----- The store -----
function wsc_store_item(_id) {
	for (var _i = 0; _i < array_length(global.wsc_store_items); _i++) {
		if (global.wsc_store_items[_i].key == _id) { return global.wsc_store_items[_i]; }
	}
	return undefined;
}
/// @desc Everything on sale now, in one category or in "all".
function wsc_store_list(s, _category) {
	var _out = [];
	for (var _i = 0; _i < array_length(global.wsc_store_items); _i++) {
		var _item = global.wsc_store_items[_i];
		if (_category != "all" && _item.category != _category) { continue; }
		if (_item.cond(s)) { array_push(_out, _item); }
	}
	return _out;
}
function wsc_owned(s, _id) { return s.phone.owned[$ _id] ?? 0; }
function wsc_is_ordered(s, _id) {
	for (var _i = 0; _i < array_length(s.phone.orders); _i++) { if (s.phone.orders[_i].key == _id) { return true; } }
	return false;
}
/// @desc What an item is called. Some are named after her, and you choose her name.
function wsc_item_name(s, _item) { return wsc_say(s, _item.name); }
/// @desc Why something cannot be bought, or "".
function wsc_store_why(s, _item) {
	if (wsc_is_ordered(s, _item.key)) { return "On its way"; }
	if (_item.once && wsc_owned(s, _item.key) > 0) { return "Yours"; }
	return (s.money < _item.price) ? "Too dear" : "";
}
/// @desc Pays for an item. It arrives in the morning. Returns whether it worked.
function wsc_buy(s, _id) {
	var _item = wsc_store_item(_id);
	if (s.over || is_undefined(_item) || !_item.cond(s) || wsc_store_why(s, _item) != "") { return false; }
	s.money -= _item.price;
	array_push(s.phone.orders, { key: _id, day: s.day + _item.days });
	wsc_note(s, "You order from Limpopo: " + wsc_item_name(s, _item) + ", $" + string(_item.price) + ".");
	return true;
}
function wsc_deliver(s) {
	var _left = [];
	var _here = [];
	for (var _i = 0; _i < array_length(s.phone.orders); _i++) {
		if (s.phone.orders[_i].day <= s.day) { array_push(_here, s.phone.orders[_i]); }
		else { array_push(_left, s.phone.orders[_i]); }
	}
	s.phone.orders = _left;
	for (var _i = 0; _i < array_length(_here); _i++) {
		var _item = wsc_store_item(_here[_i].key);
		// Gone from the game since it was ordered
		if (is_undefined(_item)) { continue; }
		s.phone.owned[$ _item.key] = wsc_owned(s, _item.key) + 1;
		var _text = _item.run(s, _item);
		wsc_report(s, (_text != "") ? _text : "A Limpopo parcel is on the step: " + wsc_item_name(s, _item) + ".");
	}
}
