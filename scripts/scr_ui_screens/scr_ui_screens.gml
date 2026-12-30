// The full screens: main menu, new game, the town, scenes and the ending.

// Where each place is on the town picture: a box to tap, and the point its name hangs from.
global.ui_map = {
	office: { left: 96, top: 146, wide: 112, tall: 238, px: 152, py: 128 },
	work: { left: 364, top: 268, wide: 184, tall: 120, px: 446, py: 254 },
	hers: { left: 218, top: 230, wide: 82, tall: 156, px: 266, py: 212 },
	home: { left: 672, top: 222, wide: 160, tall: 166, px: 749, py: 200 },
	nextdoor: { left: 844, top: 260, wide: 142, tall: 128, px: 918, py: 240 },
	out: { left: 1204, top: 188, wide: 72, tall: 204, px: 1240, py: 168 },
	gym: { left: 144, top: 420, wide: 188, tall: 138, px: 238, py: 436 },
	market: { left: 434, top: 470, wide: 266, tall: 88, px: 567, py: 452 },
	cafe: { left: 764, top: 408, wide: 150, tall: 150, px: 839, py: 420 },
	bar: { left: 990, top: 392, wide: 176, tall: 166, px: 1080, py: 420 }
};
global.ui_map_ids = ["office", "hers", "work", "home", "nextdoor", "out", "gym", "market", "cafe", "bar"];
global.ui_map_icons = {
	office: "briefcase", work: "hammer", home: "house", hers: "key", nextdoor: "door-open", out: "footprints",
	gym: "dumbbell", market: "shopping-basket", cafe: "coffee", bar: "beer"
};
global.ui_action_icons = {
	love: "heart", askout: "heart", propose: "gem", children: "baby", join: "users", talk: "message-circle", cook: "utensils", date: "wine", rest: "bed", phone: "smartphone",
	confront: "messages-square", invite: "mail", watch: "eye", waitup: "moon", yield: "hand-heart", close: "lock",
	shift: "hammer", push: "trending-up", lift: "dumbbell", spar: "swords", mingle: "sparkles", noor: "beer",
	tour: "music", ines: "coffee", gossip: "venetian-mask", jonah: "user", gift: "gift", suit: "shirt",
	read: "utensils", clinic: "stethoscope", test: "test-tube", tess: "hammer", tip: "file-warning",
	follow: "footprints", winback: "heart", wait: "hourglass",
	pal_dorian: "dumbbell", pal_victor: "utensils", pal_eli: "beer", pal_jonah: "coffee",
	num_her: "smartphone", num_dorian: "smartphone", num_victor: "smartphone", num_eli: "smartphone",
	num_tess: "smartphone", num_noor: "smartphone", num_ines: "smartphone"
};
// Scenes that are about somebody other than her
global.ui_scene_faces = {
	nudge: "ines", quiz: "eli", offer_tess: "tess", offer_noor: "noor", offer_ines: "ines", gala: "victor", song: "eli", sofa: "jonah",
	spotter: "dorian", offerjob: "victor", darts: "noor", shelf: "tess", ines_warn: "ines",
	dream: "you", ring: "you", caught: "her", result: "you"
};

/// @desc The town behind everything, fading from one part of the day to the next.
function ui_draw_town(u) {
	if (u.town_in < 1) { draw_sprite_stretched_ext(spr_town, u.town_from, 0, 0, UI_W, UI_H, c_white, 1); }
	draw_sprite_stretched_ext(spr_town, u.town, 0, 0, UI_W, UI_H, c_white, u.town_in);
}

// ----- Main menu -----
function ui_draw_title(u) {
	ui_dim(0.42);
	var _mid = UI_W / 2;
	var _art = ui_find_art("title");
	if (_art != -1) { ui_draw_art(_art, 233, 150, 900, 350); }
	else {
		var _men = ["dorian", "eli", "jonah", "victor"];
		var _xs = [-390, -225, 225, 390];
		var _sizes = [128, 156, 156, 128];
		for (var _i = 0; _i < 4; _i++) { ui_face(_men[_i], _mid + _xs[_i], 338 + (sin((u.time / 50) + _i) * 5), _sizes[_i]); }
		var _pulse = 122 + (sin(u.time / 40) * 5);
		ui_disc(_mid, 325, _pulse, COL_HOT, 0.22);
		ui_disc(_mid, 325, 110, COL_HOT);
		ui_face("her", _mid, 325, 208);
	}
	ui_text(_mid + 3, 65, "Who She Chose", u.logo, COL_DEEP, 2000, fa_center, 0.7);
	ui_text(_mid, 60, "Who She Chose", u.logo, COL_INK, 2000, fa_center);
	ui_text(_mid, 150, "A game about natural selection", u.body, COL_INK, 2000, fa_center);

	var _x = _mid - 230;
	var _y = 462;
	if (is_struct(u.save)) {
		ui_button(_x, _y, 460, 56, u.save.over ? "See your ending" : "Continue, day " + string(u.save.day), "play", "continue", "", "main");
		ui_button(_x, _y + 70, 460, 56, "New game", "plus", "new");
	} else {
		ui_button(_x, _y, 460, 126, "I am 18 or older. Play", "play", "new", "", "main");
	}
	ui_button(_mid - 324, _y + 140, 152, 56, "Load", "folder-open", "menu", "load");
	ui_button(_mid - 160, _y + 140, 152, 56, "Upgrades", "dna", "menu", "upgrades");
	ui_button(_mid + 8, _y + 140, 152, 56, "Settings", "settings", "menu", "settings");
	ui_button(_mid + 172, _y + 140, 152, 56, "Quit", "log-out", "quit");
	ui_text(_mid, 696, "For adults only. Contains infidelity, voyeurism, cuckolding and pregnancy. Everyone in it is an adult and makes their own choices. Nothing is shown graphically.", u.small, COL_INK, 760, fa_center);
}

// ----- New game -----
function ui_draw_setup(u) {
	ui_dim(0.55);
	ui_card(123, 36, 1120, 690);
	ui_text(163, 56, "A new game", u.big, COL_INK);
	ui_text(1203, 72, "You are the last of your family.", u.body, COL_DIM, 700, fa_right);
	var _fields = ["you", "line", "her"];
	var _labels = ["Your name", "Your family name", "Her name"];
	for (var _i = 0; _i < 3; _i++) {
		var _x = 163 + (_i * 352);
		var _f = _fields[_i];
		var _on = u.field == _f;
		ui_text(_x, 118, _labels[_i], u.small, COL_DIM);
		var _over = ui_hit(_x, 142, 336, 48, "field", _f) > 0;
		ui_panel(_x, 142, 336, 48, _on ? COL_HOT : (_over ? COL_OVER : COL_LINE), 1, 14);
		ui_panel(_x + 2, 144, 332, 44, COL_DEEP, 1, 12);
		var _caret = (_on && floor(current_time / 500) % 2 == 0) ? "|" : "";
		ui_label(_x + 18, 166, u.names[$ _f] + _caret, u.body, COL_INK);
	}
	ui_text(163, 208, "What you were born with", u.head, COL_INK);
	ui_label(480, 224, "Everything starts at 0, plus what you pick here.", u.small, COL_DIM, fa_left, 400);
	ui_button(891, 200, 312, 40, "Unlock with Gene Points", "dna", "menu", "upgrades");
	for (var _i = 0; _i < array_length(global.wsc_upgrade_ids); _i++) {
		ui_pick_row(u, 163 + ((_i % 2) * 528), 246 + (floor(_i / 2) * 50), _i);
	}
	ui_text(163, 408, "How long the game lasts", u.head, COL_INK);
	for (var _i = 0; _i < 3; _i++) {
		var _l = global.wsc_lengths[_i];
		ui_option(163 + (_i * 352), 444, 336, 70, _l, u.days == _l.days, "days", _l.days);
	}
	ui_text(163, 532, "How hard the rivals push", u.head, COL_INK);
	for (var _i = 0; _i < 3; _i++) {
		var _k = global.wsc_pressure_ids[_i];
		ui_option(163 + (_i * 352), 568, 336, 70, global.wsc_pressure[$ _k], u.pressure == _k, "pressure", _k);
	}
	ui_button(163, 656, 200, 50, "Back", "arrow-left", "title");
	ui_button(923, 656, 280, 50, "Start day one", "play", "begin", "", "main");
}
/// @desc One upgrade on the new game form: pick any level that is unlocked. A lock leads to the upgrades.
function ui_pick_row(u, _x, _y, _index) {
	var _name = global.wsc_upgrade_ids[_index];
	var _up = global.wsc_upgrades[$ _name];
	ui_label(_x, _y + 21, _up.name, u.bold, COL_INK, fa_left, 98);
	for (var _i = 0; _i < array_length(_up.steps); _i++) {
		var _cx = _x + 104 + (_i * 68.8);
		var _open = _i <= u.mine.owned[$ _name];
		var _picked = _i == u.picks[$ _name];
		var _over = ui_hit(_cx, _y, 64, 42, _open ? "pick" : "menu", _open ? (_index * 10) + _i : "upgrades") > 0;
		ui_panel(_cx, _y, 64, 42, _picked ? COL_HOT : (_over ? COL_OVER : (_open ? COL_LIFT : COL_DEEP)), 1, 12);
		if (_open) { ui_label(_cx + 32, _y + 21, _up.steps[_i], u.bold, _picked ? COL_DEEP : COL_INK, fa_center); }
		else {
			ui_icon("lock", _cx + 15, _y + 21, 14, COL_DIM);
			ui_label(_cx + 40, _y + 21, _up.steps[_i], u.small, COL_DIM, fa_center);
		}
	}
}
function ui_option(_x, _y, _w, _h, _data, _picked, _kind, _arg) {
	var u = global.ui;
	var _over = ui_hit(_x, _y, _w, _h, _kind, _arg) > 0;
	ui_panel(_x, _y, _w, _h, _picked ? COL_HOT : (_over ? COL_OVER : COL_LIFT), 1, 16);
	var _ink = _picked ? COL_DEEP : COL_INK;
	var _soft = _picked ? COL_PLUM : COL_DIM;
	ui_label(_x + 18, _y + 23, _data.name, u.bold, _ink);
	ui_label(_x + 18, _y + 47, _data.note, u.small, _soft, fa_left, _w - 36);
}

// ----- The town -----
function ui_draw_game(u) {
	var s = u.s;
	var _list = wsc_actions(s);
	if (u.town_in < 1 || u.town == 2) { ui_dim(0.08); }
	ui_draw_map(u, s, _list);
	ui_draw_hud(u, s);
	if (!is_struct(u.scene)) {
		ui_draw_message(u, s);
		ui_draw_dock(u, s);
	}
	if (u.sheet != "") { ui_draw_sheet(u, s, _list); }
	else { u.sheet_box.left = UI_W; }
	if (is_struct(u.scene)) {
		u.tier = 1;
		ui_draw_scene(u, s);
	}
	ui_draw_banner(u);
	ui_draw_floats(u);
}
function ui_count_at(_list, _place) {
	var _n = 0;
	for (var _i = 0; _i < array_length(_list); _i++) { if (_list[_i].place == _place) { _n++; } }
	return _n;
}
function ui_draw_map(u, s, _list) {
	for (var _i = 0; _i < array_length(global.ui_map_ids); _i++) {
		var _k = global.ui_map_ids[_i];
		var _m = global.ui_map[$ _k];
		if (_k == "hers" && s.stage == 2) { continue; }
		var _n = ui_count_at(_list, _k);
		var _picked = u.sheet == _k;
		var _name = global.wsc_places[$ _k];
		var _w = ui_width(_name, u.bold) + 54;
		var _over = false;
		if (_n > 0) {
			_over = ui_hit(_m.left, _m.top, _m.wide, _m.tall, "sheet", _k) > 0;
			if (ui_hit(_m.px - (_w / 2), _m.py - 18, _w, 36, "sheet", _k) > 0) { _over = true; }
		}
		var _y = _m.py - (_over ? 4 : 0);
		var _face = (_picked || _over) ? COL_HOT : COL_DEEP;
		var _ink = (_picked || _over) ? COL_DEEP : COL_INK;
		var _alpha = (_n > 0) ? 0.95 : 0.5;
		ui_panel(_m.px - (_w / 2), _y - 18, _w, 36, _face, _alpha, 18);
		ui_icon(global.ui_map_icons[$ _k], _m.px - (_w / 2) + 23, _y, 20, _ink, (_n > 0) ? 1 : 0.6);
		ui_label(_m.px - (_w / 2) + 40, _y, _name, u.bold, _ink, fa_left, 400, (_n > 0) ? 1 : 0.6);
		// The best thing to do tonight gets a mark
		if (_k == wsc_nest(s) && !_picked && ui_can_love(s, _list)) { ui_disc(_m.px + (_w / 2) - 4, _y - 16, 7, COL_ROSE); }
	}
	// The people you would expect to find there
	var _side = ui_company(s);
	var _spots = { office: 188, gym: 172, bar: 1016, cafe: 780, nextdoor: 866, home: 800, hers: 290 };
	var _floor = { office: 366, gym: 536, bar: 536, cafe: 536, nextdoor: 370, home: 366, hers: 366 };
	var _used = { office: 0, gym: 0, bar: 0, cafe: 0, nextdoor: 0, home: 0, hers: 0 };
	for (var _i = 0; _i < array_length(_side); _i++) {
		var _p = _side[_i];
		var _fx = _spots[$ _p.place] + (_used[$ _p.place] * 44);
		_used[$ _p.place] += 1;
		var _hot = ui_hit(_fx - 21, _floor[$ _p.place] - 21, 42, 42, "menu", _p.menu) > 0;
		ui_face(_p.name, _fx, _floor[$ _p.place], _hot ? 52 : 44);
	}
	// And her, where she says she is
	var _at = ui_her_place(s);
	if (_at != "") {
		var _m = global.ui_map[$ _at];
		var _hx = _m.px + ((_at == "cafe" || _at == "bar") ? 50 : 0);
		var _hy = ((_at == "office") ? 250 : (_m.top + _m.tall - 46)) + (sin(u.time / 25) * 3);
		var _hot = ui_hit(_hx - 34, _hy - 34, 68, 68, "menu", "her") > 0;
		ui_disc(_hx, _hy, _hot ? 40 : 36, COL_HOT);
		ui_face("her", _hx, _hy, _hot ? 74 : 66);
	}
}
function ui_can_love(s, _list) {
	for (var _i = 0; _i < array_length(_list); _i++) { if (array_contains(["love", "askout", "propose"], _list[_i].name) && _list[_i].why == "") { return true; } }
	return false;
}
/// @desc Who else is about, as far as you know: [{ name, place, menu }]
function ui_company(s) {
	var _out = [];
	var _now = s.plan[s.phase];
	for (var _i = 0; _i < 4; _i++) {
		var _k = global.wsc_rival_ids[_i];
		if (!wsc_available(s, _k)) { continue; }
		var _here = _now.r == _k && _now.place == wsc_nest(s);
		array_push(_out, { name: _k, place: _here ? _now.place : global.wsc_rivals[$ _k].place, menu: "rivals" });
	}
	for (var _i = 0; _i < 3; _i++) {
		var _k = global.wsc_side_ids[_i];
		array_push(_out, { name: _k, place: global.wsc_side[$ _k].place, menu: "others" });
	}
	return _out;
}
/// @desc The place on the map where you believe she is, or "".
function ui_her_place(s) {
	if (s.gone != "") { return ""; }
	var _p = s.plan[s.phase];
	if (_p.place == wsc_nest(s)) { return _p.place; }
	if (_p.secret && !s.open) { return (_p.said == "Working late") ? "office" : "out"; }
	if (_p.secret) { return (global.wsc_rivals[$ _p.r].place == "office") ? "out" : global.wsc_rivals[$ _p.r].place; }
	return struct_exists(global.ui_map, _p.place) ? _p.place : "out";
}
function ui_where_is_she(s) {
	if (s.gone == "alone") { return "At her sister's"; }
	if (s.gone != "") { return ((s.stage == 0) ? "Seeing " : "Living with ") + global.wsc_rivals[$ s.gone].name; }
	var _p = s.plan[s.phase];
	if (wsc_her_home(s)) { return (s.stage == 2) ? "At home" : "At her flat"; }
	if (_p.place == wsc_nest(s)) { return ((s.stage == 2) ? "At home, with " : "At her flat, with ") + global.wsc_rivals[$ _p.r].name; }
	if (_p.secret && !s.open) { return "\"" + _p.said + "\""; }
	if (_p.secret) { return "With " + global.wsc_rivals[$ _p.r].name; }
	return "At " + string_replace(_p.said, "The ", "the ");
}

function ui_draw_hud(u, s) {
	// The day
	ui_panel(14, 12, 366, 54, COL_DEEP, 0.92, 16);
	var _w = ui_label(32, 39, "Day " + string(s.day), u.head, COL_INK);
	ui_label(42 + _w, 41, "of " + string(s.days) + ", " + global.wsc_days[wsc_weekday(s)], u.small, COL_DIM);
	var _icons = ["sun", "sunset", "moon"];
	for (var _i = 0; _i < 3; _i++) {
		var _x = 288 + (_i * 34);
		var _on = _i == s.phase;
		if (_on) { ui_disc(_x, 39, 16, COL_HOT); }
		ui_icon(_icons[_i], _x, 39, 20, _on ? COL_DEEP : COL_DIM, (_i < s.phase) ? 0.4 : 1);
	}
	// Her
	var _over = ui_hit(392, 12, 330, 54, "menu", "her") > 0;
	ui_panel(392, 12, 330, 54, _over ? COL_OVER : COL_DEEP, 0.92, 16);
	ui_face("her", 422, 39, 46);
	ui_label(454, 28, s.her_name, u.bold, COL_INK, fa_left, 160);
	ui_label(454, 50, ui_where_is_she(s), u.small, COL_DIM, fa_left, 256);
	ui_icon("heart", 672, 28, 16, COL_ROSE);
	ui_label(710, 28, string(round(s.bond)), u.small, COL_INK, fa_right);
	// Energy and money
	ui_panel(734, 12, 246, 54, COL_DEEP, 0.92, 16);
	ui_icon("zap", 758, 39, 24, COL_HOT);
	ui_label(778, 28, "Energy", u.small, COL_DIM);
	ui_label(964, 28, string(round(s.energy)), u.small, COL_INK, fa_right);
	ui_meter(778, 42, 186, 12, s.energy, (s.energy < 25) ? COL_ROSE : COL_HOT);
	ui_panel(992, 12, 296, 54, COL_DEEP, 0.92, 16);
	ui_icon("coins", 1016, 39, 24, COL_GOLD);
	_w = ui_label(1038, 39, "$" + string(s.money), u.bold, COL_INK);
	ui_label(1274, 40, "rent $" + string(wsc_rent(s)) + " Sunday", u.small, (s.money < wsc_rent(s)) ? COL_ROSE : COL_DIM, fa_right);
	ui_button(1300, 12, 52, 48, "", "pause", "menu", "pause");
}
/// @desc What just happened, one page at a time.
function ui_draw_message(u, s) {
	var _art = (u.show_art && s.last_id != "" && u.sheet == "") ? ui_find_art(s.last_id) : -1;
	if (_art != -1) {
		ui_card(383, 84, 600, 496, COL_DEEP);
		ui_draw_art(_art, 395, 96, 576, 472);
		ui_hit(383, 84, 600, 496, "next");
	}
	var _more = u.typed < string_length(u.page_text) || u.page < array_length(u.pages) - 1 || _art != -1;
	if (_more) { ui_hit(16, 600, 826, 150, "next"); }
	ui_card(18, 602, 822, 148, COL_BG, 0.97);
	ui_text(44, 622, string_copy(u.page_text, 1, floor(u.typed)), u.story, COL_INK, 900);
	ui_draw_more(u, 812, 728, _more);
}
function ui_draw_more(u, _x, _y, _more) {
	if (array_length(u.pages) > 1) { ui_label(_x - 20, _y, string(u.page + 1) + " of " + string(array_length(u.pages)), u.small, COL_DIM, fa_right); }
	if (_more) { ui_icon("chevron-right", _x + (sin(u.time / 10) * 3), _y, 24, COL_HOT); }
}
function ui_draw_dock(u, s) {
	var _tabs = ["phone", "her", "rivals", "others", "you", "journal"];
	var _icons = ["smartphone", "heart", "swords", "users", "user", "book-open"];
	var _names = ["Phone", s.her_name, "Rivals", "Others", "You", "Journal"];
	for (var _i = 0; _i < 6; _i++) {
		var _x = 860 + (_i * 82.4);
		var _state = ui_hit(_x, 600, 76, 84, "menu", _tabs[_i]);
		var _drop = (_state == 2) ? 4 : 0;
		ui_panel(_x, 605, 76, 84, COL_DEEP, 1, 16);
		ui_panel(_x, 600 + _drop, 76, 84, (_state > 0) ? COL_OVER : COL_LIFT, 1, 16);
		ui_icon(_icons[_i], _x + 38, 632 + _drop, 32, (_state > 0) ? COL_HOT : COL_INK);
		ui_label(_x + 38, 666 + _drop, _names[_i], u.small, COL_INK, fa_center, 70);
		if (_i == 0) { ui_badge(_x + 66, 608 + _drop, wsc_unread(s) + wsc_unread_hers(s) + wsc_cam_unseen(s)); }
	}
	ui_button(860, 702, 488, 46, "Let the rest of the day go by", "fast-forward", "skip", "", "dark");
}
/// @desc What you can do at one place.
function ui_draw_sheet(u, s, _list) {
	var _n = ui_count_at(_list, u.sheet);
	if (_n == 0) { u.sheet = ""; return; }
	var _cols = (_n > 6) ? 2 : 1;
	var _rows = ceil(_n / _cols);
	var _cw = 420;
	var _w = (_cols * (_cw + 12)) + 28;
	var _h = 78 + (_rows * 70);
	var _x = UI_W - ((_w + 12) * u.sheet_in);
	var _y = 80;
	u.sheet_box = { left: _x - 10, top: _y - 6, bottom: _y + _h + 10 };
	u.in_sheet = true;
	ui_card(_x, _y, _w, _h);
	ui_icon(global.ui_map_icons[$ u.sheet], _x + 38, _y + 35, 30, COL_HOT);
	ui_label(_x + 64, _y + 35, global.wsc_places[$ u.sheet], u.head, COL_INK);
	ui_button(_x + _w - 58, _y + 12, 42, 40, "", "x", "sheet", "", "dark");
	var _i = 0;
	for (var _a = 0; _a < array_length(_list); _a++) {
		if (_list[_a].place != u.sheet) { continue; }
		ui_draw_action(_x + 20 + ((_i % _cols) * (_cw + 12)), _y + 68 + (floor(_i / _cols) * 70), _cw, _list[_a]);
		_i++;
	}
	u.in_sheet = false;
}
function ui_draw_action(_x, _y, _w, _a) {
	var u = global.ui;
	var _can = _a.why == "";
	var _main = _can && array_contains(["love", "askout", "propose"], _a.name);
	var _state = _can ? ui_hit(_x, _y, _w, 60, "act", _a.name) : 0;
	var _drop = (_state == 2) ? 3 : 0;
	var _face = _main ? ((_state > 0) ? COL_INK : COL_HOT) : ((_state > 0) ? COL_OVER : COL_LIFT);
	var _ink = _main ? COL_DEEP : (_can ? COL_INK : COL_DIM);
	var _soft = _main ? COL_PLUM : COL_DIM;
	if (_can) { ui_panel(_x, _y + 4, _w, 60, _main ? COL_HOT_LOW : COL_DEEP, 1, 14); }
	ui_panel(_x, _y + _drop, _w, 60, _face, _can ? 1 : 0.4, 14);
	ui_disc(_x + 32, _y + 30 + _drop, 21, _main ? COL_DEEP : COL_BG);
	ui_icon(global.ui_action_icons[$ _a.name], _x + 32, _y + 30 + _drop, 22, _main ? COL_HOT : (_can ? COL_ROSE : COL_DIM));
	// Costs on the right, then as much of the label as fits
	var _right = _x + _w - 14;
	if (!_can) { _right -= ui_label(_right, _y + 20, _a.why, u.small, COL_ROSE, fa_right) + 10; }
	else {
		if (_a.cost > 0) {
			_right -= ui_label(_right, _y + 20 + _drop, string(_a.cost), u.small, _soft, fa_right) + 11;
			ui_icon("zap", _right, _y + 20 + _drop, 15, _soft);
			_right -= 16;
		}
		if (_a.money > 0) { _right -= ui_label(_right, _y + 20 + _drop, "$" + string(_a.money), u.small, _soft, fa_right) + 10; }
	}
	ui_label(_x + 64, _y + 20 + _drop, _a.label, u.bold, _ink, fa_left, _right - _x - 70);
	ui_label(_x + 64, _y + 42 + _drop, _a.hint, u.small, _soft, fa_left, _w - 78);
}
/// @desc "Tuesday evening", for a moment, when time passes.
function ui_draw_banner(u) {
	if (u.banner <= 0 || is_struct(u.scene)) { return; }
	var _a = min(1, u.banner / 20, (max(80, u.banner + 12) - u.banner) / 12);
	var _w = ui_width(u.banner_text, u.big) + 90;
	ui_panel((UI_W - _w) / 2, 292, _w, 78, COL_DEEP, 0.92 * _a, 39);
	ui_label(UI_W / 2, 331, u.banner_text, u.big, COL_INK, fa_center, 2000, _a);
}
function ui_draw_floats(u) {
	if (u.float_time <= 0) { return; }
	var _a = min(1, u.float_time / 30);
	var _x = 20;
	var _y = is_struct(u.scene) ? 84 : (558 - ((170 - u.float_time) * 0.06));
	for (var _i = 0; _i < array_length(u.floats); _i++) {
		var _f = u.floats[_i];
		_x += ui_chip(_x, _y, _f.text, _f.icon, _f.good ? COL_HOT : COL_ROSE, COL_DEEP, _a) + 8;
	}
}

// ----- Scenes -----
function ui_scene_face(s, _scene) {
	if (_scene.arg != "" && array_contains(global.ui_faces, _scene.arg)) { return _scene.arg; }
	return struct_exists(global.ui_scene_faces, _scene.name) ? global.ui_scene_faces[$ _scene.name] : "her";
}
/// @desc Art for a scene, preferring a version for one person: art_scene_spy_eli, then art_scene_spy.
function ui_scene_art(_scene) {
	var _art = (_scene.arg != "") ? ui_find_art("scene_" + _scene.name + "_" + _scene.arg) : -1;
	return (_art != -1) ? _art : ui_find_art("scene_" + _scene.name);
}
function ui_draw_scene(u, s) {
	var _c = u.scene;
	ui_dim(0.6);
	ui_hit(0, 0, UI_W, UI_H, "next");
	var _art = ui_scene_art(_c);
	if (_art != -1) { ui_draw_art(_art, 233, 84, 900, 440); }
	else {
		var _bob = sin(u.time / 45) * 4;
		ui_disc(306, 352 + _bob, 172, COL_HOT);
		ui_face(ui_scene_face(s, _c), 306, 352 + _bob, 326);
	}
	ui_card(113, 566, 1140, 176, COL_BG);
	var _tw = ui_width(_c.title, u.head) + 48;
	ui_panel(137, 542, _tw, 44, COL_HOT, 1, 16);
	ui_label(161, 565, _c.title, u.head, COL_DEEP);
	ui_text(139, 600, string_copy(u.page_text, 1, floor(u.typed)), u.story, COL_INK, 1300);
	var _ready = ui_choices_ready(u);
	ui_draw_more(u, 1222, 722, !_ready);
	ui_button(1300, 12, 52, 48, "", "pause", "menu", "pause");
	if (!_ready) { return; }
	var _n = array_length(_c.choices);
	var _x = (_art != -1) ? 333 : 560;
	var _w = (_art != -1) ? 700 : 693;
	for (var _i = 0; _i < _n; _i++) {
		var _o = _c.choices[_i];
		var _y = 530 - ((_n - _i) * 66);
		var _state = ui_hit(_x, _y, _w, 56, "choice", _o.index);
		var _drop = (_state == 2) ? 4 : 0;
		ui_panel(_x, _y + 5, _w, 56, COL_DEEP, 1, 16);
		ui_panel(_x, _y + _drop, _w, 56, (_state > 0) ? COL_HOT : COL_INK, 1, 16);
		ui_disc(_x + 32, _y + 28 + _drop, 16, COL_PLUM);
		ui_label(_x + 32, _y + 28 + _drop, string(_i + 1), u.bold, COL_INK, fa_center);
		var _hw = 0;
		if (_o.hint != "") {
			// A long hint takes two lines
			_hw = min(300, ui_width(_o.hint, u.small)) + 16;
			ui_text(_x + _w - 20, _y + 29 + _drop - (ui_height(_o.hint, u.small, 302) / 2), _o.hint, u.small, COL_PLUM, 302, fa_right);
		}
		ui_label(_x + 62, _y + 28 + _drop, _o.label, u.bold, COL_DEEP, fa_left, _w - 84 - _hw);
	}
}

// ----- The end -----
function ui_draw_ending(u) {
	var s = u.s;
	var _e = s.ending;
	ui_dim(0.55);
	ui_card(83, 34, 1200, 694);
	var _y = 62;
	_y += ui_text(123, _y, "After " + string(s.days) + " days", u.body, COL_DIM) + 2;
	_y += ui_text(123, _y, _e.title, u.big, COL_INK, 600) + 14;
	var _art = ui_find_art("ending_" + _e.name);
	if (_art != -1) { ui_draw_art(_art, 123, _y, 580, 210); _y += 224; }
	// The largest text that leaves room for the buttons
	var _all = "";
	for (var _i = 0; _i < array_length(_e.text); _i++) { _all += _e.text[_i] + "\n\n"; }
	var _font = u.story;
	if (_y + ui_height(_all, _font, 580) > 660) { _font = u.body; }
	if (_y + ui_height(_all, _font, 580) > 660) { _font = u.small; }
	for (var _i = 0; _i < array_length(_e.text); _i++) { _y += ui_text(123, _y, _e.text[_i], _font, COL_INK, 580) + 14; }
	// Who is left in the house, if there is room to show them
	if (_art == -1 && _y < 470) {
		var _who = (s.gone == "" && s.stage > 0) ? ["you", "her"] : ["you"];
		for (var _i = 0; _i < array_length(_who); _i++) { ui_face(_who[_i], 193 + (_i * 112), 552, 136); }
	}

	// Everyone's tally, most children first
	ui_panel(743, 62, 508, 638, COL_DEEP, 1, 18);
	ui_text(771, 80, "The count", u.head, COL_INK);
	var _ty = 118;
	for (var _n = 4; _n >= 0; _n--) {
		for (var _i = -1; _i < 4; _i++) {
			var _k = (_i < 0) ? "you" : global.wsc_rival_ids[_i];
			if (_e.tally[$ _k] != _n) { continue; }
			ui_panel(763, _ty, 468, 54, (_i < 0) ? COL_LIFT : COL_BG, 1, 14);
			ui_face(_k, 795, _ty + 27, 46);
			ui_label(830, _ty + 27, (_i < 0) ? s.name : global.wsc_rivals[$ _k].name, u.bold, COL_INK, fa_left, 160);
			for (var _j = 0; _j < _n; _j++) { ui_icon("baby", 1010 + (_j * 30), _ty + 27, 26, (_i < 0) ? COL_HOT : COL_ROSE); }
			ui_label(1215, _ty + 27, (_n == 0) ? "no children" : ((_n == 1) ? "one child" : string(_n) + " children"), u.small, COL_DIM, fa_right);
			_ty += 60;
		}
	}
	ui_text(771, 432, "The next generation", u.head, COL_INK);
	ui_draw_children(s, 763, 468, 468, true);
	var _wants = wsc_wants_order(s);
	ui_text(771, 640, "She was drawn to " + string_lower(global.wsc_traits[$ _wants[0]].name) + ", then " + string_lower(global.wsc_traits[$ _wants[1]].name) + ". Next time she may not be.", u.small, COL_DIM, 450);
	ui_button(123, 644, 270, 52, "Play again", "play", "setup", "", "main");
	ui_button(409, 644, 270, 52, "Main menu", "house", "title");
}
/// @desc The four women and their children. _all shows the truth, for the ending.
function ui_draw_children(s, _x, _y, _w, _all) {
	var u = global.ui;
	var _step = _w / 4;
	for (var _i = 0; _i < 4; _i++) {
		var _is_her = _i == 0;
		var _key = _is_her ? "her" : global.wsc_side_ids[_i - 1];
		var _woman = _is_her ? s.her : s.women[$ _key];
		var _cx = _x + (_step * (_i + 0.5));
		var _p = _woman.preg;
		var _child = _p.by != "" && (_all || _p.known);
		var _sure = _child && (_all || !_is_her || _p.tested);
		var _mine = _sure && _p.by == "you";
		ui_face(_key, _cx, _y + 32, 62);
		ui_label(_cx, _y + 78, _is_her ? s.her_name : global.wsc_side[$ _key].name, u.small, COL_INK, fa_center, _step - 6);
		var _whose = "No child";
		if (_mine) { _whose = "Yours"; }
		else if (_sure) { _whose = global.wsc_rivals[$ _p.by].name + "'s"; }
		else if (_child) { _whose = "Whose?"; }
		ui_disc(_cx, _y + 113, 20, _child ? (_mine ? COL_HOT : COL_ROSE) : COL_LIFT);
		ui_icon("baby", _cx, _y + 113, 24, _child ? COL_DEEP : COL_LINE);
		ui_label(_cx, _y + 146, _whose, u.small, _mine ? COL_HOT : COL_DIM, fa_center);
	}
}
