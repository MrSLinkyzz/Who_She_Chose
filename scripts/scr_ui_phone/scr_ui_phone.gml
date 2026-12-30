// The smartphone: its home screen, the messages, the store and the spycam. The rules are in scr_phone.
// To add an app, add it to global.ui_apps and draw it in ui_menu_phone.

#macro COL_SEA make_colour_rgb(38, 166, 154)
#macro COL_SEA_LOW make_colour_rgb(16, 78, 78)
// How long somebody types for, in steps
#macro UI_TALK_WAIT 100

global.ui_apps = [
	{ key: "texts", name: "Messages", icon: "message-circle" },
	{ key: "store", name: "Limpopo", icon: "shopping-basket" },
	// Only once the spycam from the store has come
	{ key: "spycam", name: "Spycam", icon: "cctv" }
];

function ui_new_phone() {
	return {
		app: "home", who: "her", back: 0, category: "all", page: 0, note: "",
		// which list Messages shows: your own chats, or hers with the rivals
		hers: false,
		// the spycam recording that is open
		clip: 0,
		// whose new text the phone is about to open, and whether it opened without being asked
		ringing: "", by_itself: false,
		// a text that is being typed: by whom, for how much longer, and whether you have heard about it already
		typing: "", wait: 0, told: false
	};
}
/// @desc The texts of the chat that is open, yours or hers.
function ui_phone_lines(s, p) { return (p.app == "hers") ? s.phone.hers[$ p.who].chat : s.phone.people[$ p.who].chat; }
/// @desc What a click on the phone does. Returns false if the click was not for the phone.
function ui_phone_clicked(u, _kind, _arg) {
	var p = u.phone;
	if (_kind == "app" || _kind == "chat" || _kind == "phone_back") { p.by_itself = false; }
	switch (_kind) {
		case "app":
			p.app = _arg;
			p.page = 0;
			p.note = "";
			return true;
		case "chat":
			p.app = "chat";
			p.who = _arg;
			p.back = 0;
			if (u.s.phone.people[$ _arg].unread > 0) {
				u.s.phone.people[$ _arg].unread = 0;
				wsc_save(u.s);
			}
			return true;
		case "texts_tab": p.hers = (_arg == "hers"); return true;
		case "hers":
			// One of her chats, through the interceptor. You can only read it
			p.app = "hers";
			p.who = _arg;
			p.back = 0;
			var _was = ui_snapshot(u.s);
			wsc_hers_read(u.s, _arg);
			ui_float_changes(u, _was, ui_snapshot(u.s));
			wsc_save(u.s);
			return true;
		case "fast_texts":
			// One setting for every chat, kept with full screen and volume
			u.settings.fast_texts = !u.settings.fast_texts;
			ui_save_settings();
			return true;
		case "ignore":
			u.s.phone.people[$ _arg].ignored = !wsc_is_ignored(u.s, _arg);
			wsc_save(u.s);
			return true;
		case "clip":
			p.app = "clip";
			p.clip = real(_arg);
			var _prior = ui_snapshot(u.s);
			wsc_cam_watch(u.s, p.clip);
			ui_float_changes(u, _prior, ui_snapshot(u.s));
			wsc_save(u.s);
			return true;
		case "phone_back":
			if (p.app == "clip") { p.app = "spycam"; return true; }
			p.app = (p.app == "chat" || p.app == "hers") ? "texts" : "home";
			return true;
		case "chat_older": p.back = min(p.back + 1, max(0, array_length(ui_phone_lines(u.s, p)) - 1)); return true;
		case "chat_newer": p.back = max(0, p.back - 1); return true;
		case "send":
			ui_phone_land(u);
			var _before = ui_snapshot(u.s);
			if (!wsc_text_send(u.s, p.who, _arg)) { return true; }
			ui_float_changes(u, _before, ui_snapshot(u.s));
			p.back = 0;
			ui_phone_type(p, p.who, UI_TALK_WAIT, false);
			wsc_save(u.s);
			return true;
		case "shop_category": p.category = _arg; p.page = 0; p.note = ""; return true;
		case "shop_more": p.page += 1; return true;
		case "shop_back": p.page = max(0, p.page - 1); return true;
		case "shop_buy":
			p.note = wsc_buy(u.s, _arg) ? "Your parcel is on its way." : "That could not be bought.";
			wsc_save(u.s);
			return true;
	}
	return false;
}
// Nobody answers at once. The reply is in the chat already, and is hidden until it lands.
function ui_phone_type(p, _who, _wait, _told) {
	p.typing = _who;
	p.wait = _wait;
	p.told = _told;
}
function ui_phone_typing(p, _who) { return p.wait > 0 && p.typing == _who; }
/// @desc Once a step, whether or not the phone is open.
function ui_phone_wait(u) {
	if (u.phone.wait <= 0) { return; }
	var _speed = u.settings.fast_texts ? 2 : 1;
	if (u.phone.wait > _speed) { u.phone.wait -= _speed; }
	else { ui_phone_land(u); }
}
/// @desc The text that was being typed arrives, with the sound for where you are looking.
function ui_phone_land(u) {
	var p = u.phone;
	if (p.wait <= 0) { return; }
	p.wait = 0;
	if (p.told) { return; }
	if (u.menu == "phone" && p.app == "chat" && p.who == p.typing) { audio_play_sound(snd_message, 1, false); return; }
	// You had looked away, so it counts as a new text
	u.s.phone.people[$ p.typing].unread += 1;
	u.s.phone.latest = p.typing;
	wsc_save(u.s);
	if (!wsc_is_ignored(u.s, p.typing)) { audio_play_sound(snd_phone_alert, 1, false); }
}
/// @desc Once a step, while the phone is open.
function ui_phone_step(u) {
	var p = u.phone;
	if (p.app != "chat" && p.app != "hers") { return; }
	if (mouse_wheel_up()) { ui_phone_clicked(u, "chat_older", ""); }
	if (mouse_wheel_down()) { ui_phone_clicked(u, "chat_newer", ""); }
	if (p.app == "hers" || ui_phone_typing(p, p.who)) { return; }
	var _list = wsc_text_options(u.s, p.who).list;
	for (var _n = 1; _n <= array_length(_list); _n++) {
		if (keyboard_check_pressed(ord(string(_n)))) { ui_clicked("send", _list[_n - 1].index); return; }
	}
}
/// @desc How many texts each person has sent that you have not read, to compare after a move.
function ui_phone_count(s) {
	var _out = {};
	for (var _i = 0; _i < array_length(global.wsc_phone_ids); _i++) {
		_out[$ global.wsc_phone_ids[_i]] = s.phone.people[$ global.wsc_phone_ids[_i]].unread;
	}
	return _out;
}
/// @desc After a move: remembers whose text to open, the last to write if there were several.
function ui_phone_ring(u, _before) {
	var s = u.s;
	var _alert = false;
	for (var _i = 0; _i < array_length(global.wsc_phone_ids); _i++) {
		var _k = global.wsc_phone_ids[_i];
		if (s.phone.people[$ _k].unread <= _before[$ _k] || wsc_is_ignored(s, _k)) { continue; }
		_alert = true;
		if (u.phone.ringing == "" || _k == s.phone.latest) { u.phone.ringing = _k; }
	}
	// One sound, however many wrote
	if (_alert && !s.over) { audio_play_sound(snd_phone_alert, 1, false); }
	// It waits until a scene is over
	if (u.phone.ringing == "" || u.menu != "" || is_struct(u.scene) || s.over) { return; }
	var _who = u.phone.ringing;
	u.phone.ringing = "";
	ui_phone_land(u);
	ui_open_menu(u, "phone");
	ui_phone_clicked(u, "chat", _who);
	u.phone.by_itself = true;
	ui_phone_type(u.phone, _who, UI_TALK_WAIT, true);
}
/// @desc A small round number, such as how many texts are unread.
function ui_badge(_x, _y, _n) {
	if (_n <= 0) { return; }
	ui_disc(_x, _y, 12, COL_ROSE);
	ui_label(_x, _y, string(min(_n, 9)), global.ui.small, COL_DEEP, fa_center);
}

// ----- The phone itself -----
function ui_menu_phone(u, s) {
	var p = u.phone;
	var _x = 431;
	var _y = 14 + ((1 - u.menu_in) * 60);
	ui_hit(0, 0, UI_W, UI_H, "menu_close");
	ui_hit(_x, _y, 504, 740, "nothing");
	u.over_button = !point_in_rectangle(u.mx, u.my, _x, _y, _x + 504, _y + 740);
	ui_nine(spr_shadow, 64, _x - 26, _y - 18, 556, 792, 60, c_white, 0.8);
	// The screen: 472 by 708, exactly 2:3, so a 2:3 picture fills it. 24 at the top is for the time
	_x += 16;
	_y += 16;
	ui_panel(_x, _y, 472, 708, (p.app == "home") ? COL_PLUM : COL_BG, 1, 12);
	ui_label(_x + 28, _y + 18, wsc_at(["08:30", "13:15", "19:40"], s.phase), u.small, COL_INK);
	ui_label(_x + 444, _y + 18, "Day " + string(s.day), u.small, COL_INK, fa_right);
	switch (p.app) {
		case "home": ui_phone_home(u, s, _x, _y); break;
		case "texts": ui_phone_texts(u, s, _x, _y); break;
		case "chat":
		case "hers": ui_phone_chat(u, s, _x, _y); break;
		case "store": ui_phone_store(u, s, _x, _y); break;
		case "spycam": ui_phone_spycam(u, s, _x, _y); break;
		case "clip": ui_phone_clip(u, s, _x, _y); break;
	}
	// The frame is drawn over the screen, so its rounded edge hides the corners of a picture
	ui_nine(spr_phone, 96, _x - 16, _y - 16, 504, 740, 48, c_white, 1);
	// The bar at the bottom goes home, and closes the phone from there
	var _bar = ui_hit(_x + 146, _y + 686, 180, 22, (p.app == "home") ? "menu_close" : "app", "home") > 0;
	ui_panel(_x + 166, _y + 694, 140, 5, _bar ? COL_HOT : COL_INK, 1, 2);
	ui_draw_floats(u);
}
function ui_phone_home(u, s, _x, _y) {
	ui_label(_x + 236, _y + 124, wsc_at(["08:30", "13:15", "19:40"], s.phase), u.logo, COL_INK, fa_center);
	ui_label(_x + 236, _y + 180, global.wsc_days[wsc_weekday(s)] + " " + string_lower(global.wsc_phases[s.phase]), u.body, COL_INK, fa_center);
	// The newest text you have not read
	var _new = wsc_unread(s);
	if (_new > 0) {
		var _who = ui_phone_newest(s);
		var _chat = s.phone.people[$ _who].chat;
		var _over = ui_hit(_x + 24, _y + 222, 424, 76, "chat", _who) > 0;
		ui_panel(_x + 24, _y + 222, 424, 76, _over ? COL_OVER : COL_BG, 0.9, 20);
		ui_face(_who, _x + 64, _y + 260, 52);
		ui_label(_x + 100, _y + 246, wsc_person_name(s, _who), u.bold, COL_HOT, fa_left, 330);
		ui_label(_x + 100, _y + 272, _chat[array_length(_chat) - 1].text, u.small, COL_INK, fa_left, 334);
	}
	for (var _i = 0; _i < array_length(global.ui_apps); _i++) {
		var _a = global.ui_apps[_i];
		if (_a.key == "spycam" && !wsc_has_cam(s)) { continue; }
		var _ax = _x + 37 + ((_i % 4) * 109);
		var _ay = _y + 334 + (floor(_i / 4) * 112);
		var _over = ui_hit(_ax, _ay, 72, 98, "app", _a.key) > 0;
		ui_panel(_ax, _ay + (_over ? -3 : 0), 72, 72, (_a.key == "store") ? COL_SEA : ((_a.key == "spycam") ? COL_ROSE : COL_HOT), 1, 20);
		ui_icon(_a.icon, _ax + 36, _ay + 36 + (_over ? -3 : 0), 38, (_a.key == "store") ? COL_INK : COL_DEEP);
		ui_label(_ax + 36, _ay + 88, _a.name, u.small, COL_INK, fa_center, 105);
		if (_a.key == "texts") { ui_badge(_ax + 68, _ay + 4, _new + wsc_unread_hers(s)); }
		if (_a.key == "spycam") { ui_badge(_ax + 68, _ay + 4, wsc_cam_unseen(s)); }
	}
}
/// @desc Whose text to show first: the latest to write, if you have not read it.
function ui_phone_newest(s) {
	if (s.phone.people[$ s.phone.latest].unread > 0) { return s.phone.latest; }
	for (var _i = 0; _i < array_length(global.wsc_phone_ids); _i++) {
		if (s.phone.people[$ global.wsc_phone_ids[_i]].unread > 0) { return global.wsc_phone_ids[_i]; }
	}
	return s.phone.latest;
}
/// @desc The top of an app: a way back, and its name.
function ui_phone_top(u, _x, _y, _title) {
	ui_button(_x + 16, _y + 40, 44, 40, "", "arrow-left", "phone_back", "", "dark");
	ui_label(_x + 76, _y + 61, _title, u.head, COL_INK, fa_left, 300);
}

// ----- Messages -----
function ui_phone_texts(u, s, _x, _y) {
	ui_phone_top(u, _x, _y, "Messages");
	if (wsc_can_intercept(s)) {
		ui_button(_x + 274, _y + 40, 88, 40, "Yours", "", "texts_tab", "yours", u.phone.hers ? "dark" : "main");
		ui_button(_x + 370, _y + 40, 88, 40, "Hers", "", "texts_tab", "hers", u.phone.hers ? "main" : "dark");
		ui_badge(_x + 364, _y + 44, wsc_unread(s));
		ui_badge(_x + 456, _y + 44, wsc_unread_hers(s));
		if (u.phone.hers) { ui_phone_hers(s, _x, _y); return; }
	}
	// The people whose numbers you have, and then the ones you have still to ask
	var _row = 0;
	for (var _pass = 0; _pass < 2; _pass++) {
		for (var _i = 0; _i < array_length(global.wsc_phone_ids); _i++) {
			var _k = global.wsc_phone_ids[_i];
			var _p = s.phone.people[$ _k];
			if (_p.number != (_pass == 0)) { continue; }
			var _ry = _y + 98 + (_row * 72);
			_row += 1;
			var _name = wsc_person_name(s, _k);
			if (!_p.number) {
				var _need = wsc_number_need(s, _k);
				ui_panel(_x + 14, _ry, 444, 66, COL_DEEP, 0.5, 16);
				ui_face(_k, _x + 50, _ry + 33, 48, 0.45);
				ui_label(_x + 86, _ry + 22, _name, u.bold, COL_DIM, fa_left, 200);
				ui_label(_x + 86, _ry + 46, (_need == "") ? "Friendly enough to ask in person" : "Get to know them first", u.small, COL_DIM, fa_left, 320);
				if (_need == "") { ui_icon("smartphone", _x + 432, _ry + 33, 22, COL_HOT); }
				else { ui_label(_x + 444, _ry + 22, string(floor(wsc_friendly(s, _k))) + " of " + string(WSC_NUMBER_AT), u.small, COL_DIM, fa_right); }
				continue;
			}
			var _over = ui_hit(_x + 14, _ry, 444, 66, "chat", _k) > 0;
			var _quiet = wsc_is_ignored(s, _k);
			var _last = "Say something";
			ui_panel(_x + 14, _ry, 444, 66, _over ? COL_OVER : COL_LIFT, 1, 16);
			ui_face(_k, _x + 50, _ry + 33, 52, _quiet ? 0.6 : 1);
			ui_label(_x + 86, _ry + 22, _name, u.bold, COL_INK, fa_left, 176);
			if (array_length(_p.chat) > 0) {
				// A reply that is still being typed does not show yet
				var _m = _p.chat[max(0, array_length(_p.chat) - (ui_phone_typing(u.phone, _k) ? 2 : 1))];
				_last = (_m.me ? "You: " : "") + _m.text;
				if (ui_phone_typing(u.phone, _k)) { _last = _name + " is typing..."; }
				ui_label(_x + 352, _ry + 22, (_m.day == s.day) ? "Today" : "Day " + string(_m.day), u.small, COL_DIM, fa_right);
			}
			ui_label(_x + 86, _ry + 46, _last, u.small, (_p.unread > 0) ? COL_HOT : COL_DIM, fa_left, 266);
			ui_badge(_x + 72, _ry + 14, _p.unread);
			// Ignored people can still write, but the phone does not open for them
			var _on = ui_hit(_x + 364, _ry + 13, 84, 40, "ignore", _k) > 0;
			ui_panel(_x + 364, _ry + 13, 84, 40, _on ? COL_PLUM : (_quiet ? COL_ROSE : COL_DEEP), 1, 14);
			ui_label(_x + 406, _ry + 33, _quiet ? "Ignored" : "Ignore", u.small, (_quiet && !_on) ? COL_DEEP : COL_INK, fa_center, 80);
		}
	}
}
/// @desc Her chats with the rivals. The interceptor from the store shows them.
function ui_phone_hers(s, _x, _y) {
	var u = global.ui;
	for (var _i = 0; _i < array_length(global.wsc_rival_ids); _i++) {
		var _k = global.wsc_rival_ids[_i];
		var _c = s.phone.hers[$ _k];
		var _ry = _y + 98 + (_i * 84);
		var _on = _c.number;
		var _over = _on && ui_hit(_x + 14, _ry, 444, 78, "hers", _k) > 0;
		ui_panel(_x + 14, _ry, 444, 78, _over ? COL_OVER : (_on ? COL_LIFT : COL_DEEP), _on ? 1 : 0.5, 16);
		ui_face(_k, _x + 82, _ry + 39, 50, _on ? 1 : 0.45);
		ui_face("her", _x + 48, _ry + 39, 50, _on ? 1 : 0.45);
		ui_label(_x + 118, _ry + 26, s.her_name + " & " + global.wsc_rivals[$ _k].name, u.bold, _on ? COL_INK : COL_DIM, fa_left, 200);
		var _last = "They don't text each other";
		if (_on) {
			var _m = _c.chat[array_length(_c.chat) - 1];
			_last = (_m.me ? s.her_name + ": " : "") + _m.text;
			ui_label(_x + 444, _ry + 26, (_m.day == s.day) ? "Today" : "Day " + string(_m.day), u.small, COL_DIM, fa_right);
		}
		ui_label(_x + 118, _ry + 53, _last, u.small, (_c.unread > 0) ? COL_HOT : COL_DIM, fa_left, 326);
		ui_badge(_x + 106, _ry + 16, _c.unread);
	}
	ui_text(_x + 236, _y + 98 + (array_length(global.wsc_rival_ids) * 84) + 16, "They can't tell that you are reading.", u.small, COL_DIM, 400, fa_center);
}
function ui_phone_chat(u, s, _x, _y) {
	var p = u.phone;
	var _hers = p.app == "hers";
	var _chat = ui_phone_lines(s, p);
	ui_phone_top(u, _x, _y, "");
	if (_hers) {
		ui_face(p.who, _x + 122, _y + 60, 46);
		ui_face("her", _x + 92, _y + 60, 46);
		ui_label(_x + 154, _y + 61, s.her_name + " & " + global.wsc_rivals[$ p.who].name, u.bold, COL_INK, fa_left, 210);
	}
	else {
		ui_face(p.who, _x + 98, _y + 60, 48);
		ui_label(_x + 132, _y + 61, wsc_person_name(s, p.who), u.head, COL_INK, fa_left, 80);
		ui_button(_x + 364, _y + 40, 94, 40, "2x", "fast-forward", "fast_texts", "", u.settings.fast_texts ? "main" : "dark");
	}

	// What you can write, from the bottom up
	var _bottom = _y + 680;
	var _typing = !_hers && ui_phone_typing(p, p.who);
	if (_hers) {
		_bottom -= 40;
		ui_label(_x + 236, _bottom + 20, s.her_name + "'s texts are on the right. You can only read.", u.small, COL_DIM, fa_center, 440);
	}
	else if (!_typing) {
		var _o = wsc_text_options(s, p.who);
		if (array_length(_o.list) == 0) {
			_bottom -= 40;
			ui_label(_x + 236, _bottom + 20, _o.note, u.small, COL_DIM, fa_center, 440);
		}
		for (var _i = array_length(_o.list) - 1; _i >= 0; _i--) {
			var _text = _o.list[_i].text;
			var _h = ui_height(_text, u.body, 386) + 20;
			_bottom -= _h + 6;
			var _over = ui_hit(_x + 14, _bottom, 444, _h, "send", _o.list[_i].index) > 0;
			ui_panel(_x + 14, _bottom, 444, _h, COL_HOT, 1, 16);
			ui_panel(_x + 16, _bottom + 2, 440, _h - 4, _over ? COL_OVER : COL_BG, 1, 14);
			ui_label(_x + 32, _bottom + (_h / 2), string(_i + 1), u.small, COL_HOT, fa_center);
			ui_text(_x + 50, _bottom + 10, _text, u.body, COL_INK, 386);
		}
		_bottom -= 8;
	}
	ui_panel(_x, _y + 92, 472, _bottom - _y - 92, COL_DEEP, 1, 4);

	// The conversation, newest at the bottom, as much as fits
	var _top = _y + 98;
	var _at = _bottom - 10;
	var _from = array_length(_chat) - 1 - p.back;
	if (_typing) {
		// The answer is on its way
		_from = array_length(_chat) - 2;
		_at -= 38;
		ui_panel(_x + 14, _at, 66, 34, COL_LIFT, 1, 17);
		for (var _d = 0; _d < 3; _d++) { ui_disc(_x + 32 + (_d * 15), _at + 17 + (sin((u.time / (u.settings.fast_texts ? 3 : 6)) - _d) * 3), 4, COL_INK); }
		ui_label(_x + 90, _at + 17, wsc_person_name(s, p.who) + " is typing...", u.small, COL_DIM, fa_left, 300);
	}
	// Room for the button that goes back down
	if (p.back > 0) { _at -= 48; }
	var _i = _from;
	while (_i >= 0) {
		var _m = _chat[_i];
		var _w = min(340, ui_width(_m.text, u.body)) + 2;
		var _h = ui_height(_m.text, u.body, _w) + 18;
		var _day = _i == 0 || _chat[max(0, _i - 1)].day != _m.day;
		if (_at - _h - (_day ? 28 : 0) < _top) { break; }
		_at -= _h;
		var _bx = _m.me ? (_x + 458 - _w - 28) : (_x + 14);
		ui_panel(_bx, _at, _w + 28, _h, _m.me ? COL_HOT : COL_LIFT, 1, 18);
		ui_text(_bx + 14, _at + 9, _m.text, u.body, _m.me ? COL_DEEP : COL_INK, _w);
		_at -= 6;
		if (_day) {
			_at -= 22;
			ui_label(_x + 236, _at + 10, (_m.day == s.day) ? "Today" : "Day " + string(_m.day), u.small, COL_DIM, fa_center);
		}
		_i--;
	}
	if (_i >= 0 && !_typing) { ui_button(_x + (_hers ? 374 : 274), _y + 40, 84, 40, "Older", "", "chat_older"); }
	if (p.back > 0) { ui_button(_x + 186, _bottom - 50, 100, 38, "Newer", "", "chat_newer"); }
}

// ----- Limpopo -----
function ui_phone_store(u, s, _x, _y) {
	var p = u.phone;
	ui_panel(_x, _y, 472, 134, COL_SEA_LOW, 1, 12);
	ui_panel(_x, _y + 60, 472, 74, COL_SEA_LOW, 1, 2);
	ui_label(_x + 28, _y + 18, wsc_at(["08:30", "13:15", "19:40"], s.phase), u.small, COL_INK);
	ui_label(_x + 444, _y + 18, "$" + string(s.money), u.bold, COL_GOLD, fa_right);
	ui_phone_top(u, _x, _y, "Limpopo");
	ui_label(_x + 444, _y + 64, "Everything, eventually", u.small, COL_INK, fa_right);
	for (var _i = 0; _i < array_length(global.wsc_store_categories); _i++) {
		var _c = global.wsc_store_categories[_i];
		var _w = 444 / 6;
		var _on = p.category == _c.key;
		var _cx = _x + 14 + (_i * _w);
		var _over = ui_hit(_cx, _y + 92, _w - 4, 32, "shop_category", _c.key) > 0;
		ui_panel(_cx, _y + 92, _w - 4, 32, (_on || _over) ? COL_SEA : COL_SEA_LOW, 1, 12);
		ui_label(_cx + (_w / 2) - 2, _y + 108, _c.name, u.small, COL_INK, fa_center, _w - 4);
	}
	var _list = wsc_store_list(s, p.category);
	var _orders = array_length(s.phone.orders);
	if (array_length(_list) == 0) {
		ui_disc(_x + 236, _y + 330, 62, COL_SEA_LOW);
		ui_icon("shopping-basket", _x + 236, _y + 330, 58, COL_SEA);
		ui_label(_x + 236, _y + 424, "Nothing here yet", u.head, COL_INK, fa_center);
		ui_text(_x + 236, _y + 450, "The shelves are being filled. Look in again soon.", u.body, COL_DIM, 300, fa_center);
	}
	// Six to a page
	var _pages = max(1, ceil(array_length(_list) / 6));
	var _page = min(p.page, _pages - 1);
	for (var _i = 0; _i < 6; _i++) {
		var _n = (_page * 6) + _i;
		if (_n >= array_length(_list)) { break; }
		var _item = _list[_n];
		var _iy = _y + 146 + (_i * 80);
		var _why = wsc_store_why(s, _item);
		ui_panel(_x + 14, _iy, 444, 74, COL_LIFT, 1, 16);
		ui_panel(_x + 22, _iy + 9, 56, 56, COL_SEA_LOW, 1, 14);
		ui_icon(_item.icon, _x + 50, _iy + 37, 30, COL_INK);
		ui_label(_x + 90, _iy + 25, wsc_item_name(s, _item), u.bold, COL_INK, fa_left, 266);
		ui_label(_x + 90, _iy + 50, _item.note, u.small, COL_DIM, fa_left, 266);
		if (_why == "") { ui_button(_x + 366, _iy + 14, 82, 42, "$" + string(_item.price), "", "shop_buy", _item.key, "main"); }
		else {
			ui_label(_x + 407, _iy + 25, "$" + string(_item.price), u.bold, COL_DIM, fa_center);
			ui_label(_x + 407, _iy + 50, _why, u.small, COL_ROSE, fa_center, 84);
		}
	}
	if (_page > 0) { ui_button(_x + 14, _y + 632, 84, 38, "Back", "", "shop_back"); }
	if (_page < _pages - 1) { ui_button(_x + 374, _y + 632, 84, 38, "More", "", "shop_more"); }
	var _note = (p.note != "") ? p.note : ((_orders > 0) ? string(_orders) + ((_orders == 1) ? " parcel" : " parcels") + " on the way" : "");
	ui_label(_x + 236, _y + 652, _note, u.small, COL_INK, fa_center, (_pages > 1) ? 264 : 440);
}

// ----- Spycam -----
function ui_cam_shot(_clip, _x, _y, _w, _h) {
	draw_sprite_stretched_ext(spr_spycam, array_get_index(global.wsc_cam_ids, _clip.shot), _x, _y, _w, _h, c_white, 1);
}
function ui_cam_when(s, _clip) {
	return ((_clip.day == s.day) ? "Today" : "Day " + string(_clip.day)) + ", " + string_lower(global.wsc_phases[_clip.phase]);
}
/// @desc The recordings, newest first, six to a page.
function ui_phone_spycam(u, s, _x, _y) {
	var p = u.phone;
	var _clips = s.phone.cam.clips;
	ui_phone_top(u, _x, _y, "Spycam");
	ui_disc(_x + 390, _y + 61, 5, COL_ROSE, 0.5 + (sin(u.time / 12) * 0.5));
	ui_label(_x + 402, _y + 61, "On", u.small, COL_ROSE);
	if (array_length(_clips) == 0) {
		ui_disc(_x + 236, _y + 300, 62, COL_LIFT);
		ui_icon("cctv", _x + 236, _y + 300, 58, COL_ROSE);
		ui_label(_x + 236, _y + 394, "Nothing recorded yet", u.head, COL_INK, fa_center);
		ui_text(_x + 236, _y + 420, "The cameras are watching " + s.her_name + "'s place and each rival's. A recording will appear here when she sleeps with one of them.", u.body, COL_DIM, 320, fa_center);
		return;
	}
	var _pages = ceil(array_length(_clips) / 6);
	var _page = min(p.page, _pages - 1);
	for (var _i = 0; _i < 6; _i++) {
		var _n = array_length(_clips) - 1 - ((_page * 6) + _i);
		if (_n < 0) { break; }
		var _c = _clips[_n];
		var _ry = _y + 98 + (_i * 88);
		var _over = ui_hit(_x + 14, _ry, 444, 82, "clip", string(_n)) > 0;
		ui_panel(_x + 14, _ry, 444, 82, _over ? COL_OVER : COL_LIFT, 1, 16);
		ui_cam_shot(_c, _x + 22, _ry + 8, 88, 66);
		ui_face(_c.r, _x + 104, _ry + 64, 28);
		ui_label(_x + 126, _ry + 22, s.her_name + " & " + global.wsc_rivals[$ _c.r].name, u.bold, COL_INK, fa_left, 290);
		ui_label(_x + 126, _ry + 44, wsc_cam_place(s, _c), u.small, COL_INK, fa_left, 320);
		ui_label(_x + 126, _ry + 64, ui_cam_when(s, _c), u.small, _c.watched ? COL_DIM : COL_HOT, fa_left, 320);
		if (!_c.watched) { ui_disc(_x + 440, _ry + 22, 6, COL_ROSE); }
	}
	if (_page > 0) { ui_button(_x + 14, _y + 632, 84, 38, "Back", "", "shop_back"); }
	if (_page < _pages - 1) { ui_button(_x + 374, _y + 632, 84, 38, "More", "", "shop_more"); }
	ui_label(_x + 236, _y + 652, string(array_length(_clips)) + ((array_length(_clips) == 1) ? " recording" : " recordings"), u.small, COL_DIM, fa_center);
}
/// @desc One recording, as large as the phone allows.
function ui_phone_clip(u, s, _x, _y) {
	var _clips = s.phone.cam.clips;
	var _n = u.phone.clip;
	var _c = _clips[_n];
	ui_phone_top(u, _x, _y, "");
	ui_face(_c.r, _x + 122, _y + 60, 46);
	ui_face("her", _x + 92, _y + 60, 46);
	ui_label(_x + 154, _y + 61, s.her_name + " & " + global.wsc_rivals[$ _c.r].name, u.bold, COL_INK, fa_left, 300);
	var _top = _y + 96;
	ui_panel(_x, _top, 472, 354, c_black, 1, 2);
	ui_cam_shot(_c, _x, _top, 472, 354);
	// What a camera writes over its picture
	ui_panel(_x + 10, _top + 10, 74, 26, c_black, 0.55, 8);
	ui_disc(_x + 24, _top + 23, 5, COL_ROSE, 0.5 + (sin(u.time / 12) * 0.5));
	ui_label(_x + 36, _top + 23, "REC", u.small, COL_INK);
	var _when = ui_cam_when(s, _c);
	var _ww = ui_width(_when, u.small) + 20;
	ui_panel(_x + 462 - _ww, _top + 318, _ww, 26, c_black, 0.55, 8);
	ui_label(_x + 452, _top + 331, _when, u.small, COL_INK, fa_right);
	ui_label(_x + 20, _top + 381, wsc_cam_place(s, _c), u.bold, COL_HOT, fa_left, 432);
	ui_text(_x + 20, _top + 401, wsc_cam_text(s, _c), u.body, COL_INK, 432);
	if (_n > 0) { ui_button(_x + 14, _y + 632, 120, 38, "Older", "", "clip", string(_n - 1)); }
	if (_n < array_length(_clips) - 1) { ui_button(_x + 338, _y + 632, 120, 38, "Newer", "", "clip", string(_n + 1)); }
	ui_label(_x + 236, _y + 652, string(_n + 1) + " of " + string(array_length(_clips)), u.small, COL_DIM, fa_center);
}
