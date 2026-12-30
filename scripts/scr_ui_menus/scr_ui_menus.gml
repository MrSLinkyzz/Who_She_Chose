// The pop-up menus. Each one fits on the screen, and Escape or a click outside closes it.

function ui_draw_menu(u) {
	ui_dim(0.7 * u.menu_in);
	switch (u.menu) {
		case "pause": ui_menu_pause(u); return;
		case "settings": ui_menu_settings(u); return;
		case "ask": ui_menu_ask(u); return;
		case "save":
		case "load": ui_menu_slots(u); return;
		case "upgrades": ui_menu_upgrades(u); return;
		case "phone": ui_menu_phone(u, u.s); return;
	}
	// The people and the journal share one window with tabs
	var s = u.s;
	var _y = 56 + ((1 - u.menu_in) * 40);
	ui_hit(0, 0, UI_W, UI_H, "menu_close");
	ui_hit(113, _y, 1140, 660, "nothing");
	u.over_button = !point_in_rectangle(u.mx, u.my, 113, _y, 1253, _y + 660);
	ui_card(113, _y, 1140, 660);
	var _tabs = ["her", "rivals", "others", "you", "journal", "records"];
	var _icons = ["heart", "swords", "users", "user", "book-open", "file-warning"];
	var _names = [s.her_name, "Rivals", "Others", "You", "Journal", "Records"];
	for (var _i = 0; _i < 6; _i++) {
		var _x = 133 + (_i * 173);
		var _on = u.menu == _tabs[_i];
		var _over = ui_hit(_x, _y + 16, 165, 48, "tab", _tabs[_i]) > 0;
		ui_panel(_x, _y + 16, 165, 48, _on ? COL_HOT : (_over ? COL_OVER : COL_LIFT), 1, 16);
		var _lw = min(ui_width(_names[_i], u.bold), 104);
		ui_icon(_icons[_i], _x + 82 - (_lw / 2) - 6, _y + 40, 22, _on ? COL_DEEP : COL_INK);
		ui_label(_x + 98 - (_lw / 2), _y + 40, _names[_i], u.bold, _on ? COL_DEEP : COL_INK, fa_left, 104);
	}
	ui_button(1185, _y + 16, 48, 44, "", "x", "menu_close", "", "dark");
	switch (u.menu) {
		case "her": ui_menu_her(u, s, _y + 84); break;
		case "rivals": ui_menu_rivals(u, s, _y + 84); break;
		case "others": ui_menu_others(u, s, _y + 84); break;
		case "you": ui_menu_you(u, s, _y + 84); break;
		case "journal": ui_menu_journal(u, _y + 84); break;
		case "records": ui_menu_records(u, s, _y + 84); break;
	}
}

// ----- Her -----
function ui_menu_her(u, s, _y) {
	ui_panel(133, _y, 340, 556, COL_DEEP, 1, 18);
	ui_face("her", 303, _y + 92, 160);
	ui_label(303, _y + 194, s.her_name + ", " + string(global.wsc_her_age), u.head, COL_INK, fa_center, 310);
	var _line = wsc_at(["A friend, so far", "Dating you", "Married to you"], s.stage);
	if (s.gone == "alone") { _line = "Staying at her sister's"; }
	else if (s.gone != "") { _line = ((s.stage == 0) ? "Seeing " : "Living with ") + global.wsc_rivals[$ s.gone].name; }
	else if (s.open) { _line = "With you, and not only with you"; }
	ui_label(303, _y + 224, _line, u.small, COL_DIM, fa_center);
	var _sy = _y + 252;
	_sy += ui_stat(157, _sy, 292, "heart", (s.stage == 0) ? "Interest in you" : "Closeness", s.bond, COL_ROSE);
	_sy += ui_stat(157, _sy, 292, "hand-heart", "Trust", s.trust, COL_ROSE);
	_sy += ui_stat(157, _sy, 292, "eye", "Wary of you", s.suspicion, COL_GOLD);
	ui_text(157, _sy + 8, "Drawn to", u.bold, COL_INK);
	if (array_length(s.her.wants) == 0) { ui_text(157, _sy + 38, "You are not sure yet. Talk with her to find out.", u.small, COL_DIM, 292); }
	var _icons = { body: "dumbbell", charm: "sparkles", status: "crown", care: "hand-heart" };
	var _cx = 157;
	for (var _i = 0; _i < min(2, array_length(s.her.wants)); _i++) {
		var _t = s.her.wants[_i];
		_cx += ui_chip(_cx, _sy + 40, global.wsc_traits[$ _t].name, _icons[$ _t], (_i == 0) ? COL_HOT : COL_LIFT, (_i == 0) ? COL_DEEP : COL_INK) + 8;
	}

	// Her day
	ui_panel(489, _y, 744, 178, COL_DEEP, 1, 18);
	ui_text(513, _y + 16, (s.gone == "") ? "Where she says she will be today" : "She does not tell you her plans now", u.head, COL_INK);
	var _suns = ["sun", "sunset", "moon"];
	for (var _i = 0; _i < 3; _i++) {
		var _x = 513 + (_i * 236);
		var _now = _i == s.phase;
		ui_panel(_x, _y + 58, 224, 100, _now ? COL_OVER : COL_BG, 1, 14);
		ui_icon(_suns[_i], _x + 28, _y + 84, 24, _now ? COL_HOT : COL_DIM);
		ui_label(_x + 50, _y + 84, global.wsc_phases[_i], u.bold, COL_INK);
		ui_label(_x + 16, _y + 126, (s.gone == "") ? s.plan[_i].said : "Unknown", u.small, (_i < s.phase) ? COL_DIM : COL_INK, fa_left, 194);
	}

	// Her cycle
	ui_panel(489, _y + 194, 744, 208, COL_DEEP, 1, 18);
	ui_text(513, _y + 210, "Her cycle", u.head, COL_INK);
	if (s.her.preg.known) {
		ui_icon("baby", 545, _y + 304, 52, COL_HOT);
		ui_label(590, _y + 304, "She is pregnant.", u.body, COL_INK);
	} else if (s.stage == 0) {
		ui_icon("lock", 545, _y + 304, 48, COL_LINE);
		ui_text(590, _y + 280, "That is her business. She may tell you one day, if you are together.", u.body, COL_DIM, 600);
	} else if (!s.her.cycleKnown) {
		ui_icon("calendar", 545, _y + 304, 52, COL_LINE);
		ui_text(590, _y + 280, "You do not know the days yet. Talk with her more, or ask at the clinic in the market.", u.body, COL_DIM, 600);
	} else {
		ui_label(1209, _y + 228, "Bright days are fertile. The last three are best.", u.small, COL_DIM, fa_right);
		for (var _i = 0; _i < 14; _i++) {
			var _left = s.her.ov - (s.day + _i);
			var _on = _left >= 0 && _left <= 5;
			var _x = 513 + (_i * 50);
			ui_panel(_x, _y + 254, 44, 82, _on ? COL_HOT : COL_LIFT, 1, 10);
			ui_label(_x + 22, _y + 278, string_copy(global.wsc_days[(s.day + _i - 1) % 7], 1, 1), u.small, _on ? COL_PLUM : COL_DIM, fa_center);
			ui_label(_x + 22, _y + 308, string(s.day + _i), u.bold, _on ? COL_DEEP : COL_INK, fa_center);
		}
		var _next = (s.her.ov - 5 > s.day + 13) ? "Her next fertile days start on day " + string(s.her.ov - 5) + "." : "The first square is today.";
		ui_label(513, _y + 368, _next, u.small, COL_INK);
	}

	// The two of you, and what comes next
	ui_panel(489, _y + 418, 744, 138, COL_DEEP, 1, 18);
	ui_text(513, _y + 434, s.open ? "The arrangement" : "The two of you", u.head, COL_INK);
	var _terms = "You are married, and she lives with you now.";
	if (s.stage == 2) { _terms += s.trying ? " You are trying for a child." : " When it feels right, talk about children."; }
	if (s.gone == "" && !s.open && s.stage < 2) {
		// What it takes to get to the next stage
		var _dating = s.stage == 1;
		var _at = _dating ? WSC_WED_AT : WSC_ASK_AT;
		var _ready = s.bond >= _at && (!_dating || s.money >= wsc_wedding_cost(s));
		ui_text(513, _y + 468, _ready ? (_dating ? "You can ask her to marry you, at her flat." : "You can ask her out, at her flat.") : (_dating ? "To marry her you need closeness and savings." : "Raise her interest, then ask her out at her flat."), u.body, COL_INK, 696);
		ui_label(513, _y + 516, (_dating ? "Closeness " : "Interest ") + string(floor(s.bond)) + " of " + string(_at), u.small, COL_DIM);
		ui_meter(513, _y + 530, 330, 12, s.bond * 100 / _at, COL_ROSE);
		if (_dating) {
			ui_label(879, _y + 516, "Savings $" + string(s.money) + " of $" + string(wsc_wedding_cost(s)), u.small, COL_DIM);
			ui_meter(879, _y + 530, 330, 12, s.money * 100 / wsc_wedding_cost(s), COL_GOLD);
		}
		return;
	}
	if (s.open) {
		_terms = "She may see other men, and there are no rules.";
		if (s.terms == "careful") { _terms = "She may see other men, and she is careful with them."; }
		if (s.terms == "window") { _terms = "She may see other men, but her fertile days are yours."; }
		if (s.yielded != "") { _terms += " You have told her that you want it to be " + global.wsc_rivals[$ s.yielded].name + "'s."; }
	}
	if (s.gone != "" && s.stage == 0) { _terms = "She is with somebody else now. You are still her friend, and you can still go and see her in town."; }
	else if (s.gone != "") { _terms = "She has left. If you still want to mend it, go and see her in town."; }
	ui_text(513, _y + 472, _terms, u.body, COL_INK, 696);
}

// ----- Rivals -----
function ui_menu_rivals(u, s, _y) {
	for (var _i = 0; _i < 4; _i++) {
		var _k = global.wsc_rival_ids[_i];
		var _r = global.wsc_rivals[$ _k];
		var _now = s.rivals[$ _k];
		var _x = 133 + (_i * 278);
		var _mid = _x + 133;
		ui_panel(_x, _y, 266, 512, COL_DEEP, 1, 18);
		ui_face(_k, _mid, _y + 82, 140);
		ui_label(_mid, _y + 172, _r.name + ", " + string(_r.age), u.head, COL_INK, fa_center);
		ui_label(_mid, _y + 200, _r.job, u.small, COL_DIM, fa_center);
		var _icons = { body: "dumbbell", charm: "sparkles", status: "crown", care: "hand-heart" };
		var _trait = "Best at " + string_lower(global.wsc_traits[$ _r.trait].name);
		var _tw = ui_width(_trait, u.small) + 44;
		ui_chip(_mid - (_tw / 2), _y + 220, _trait, _icons[$ _r.trait], COL_LIFT, COL_INK);
		ui_text(_x + 20, _y + 264, _r.bio, u.small, COL_INK, 228);
		// How far it has gone, as far as you know
		ui_stat(_x + 20, _y + 364, 226, "users", "Friendly with you", _now.pal, COL_HOT);
		for (var _h = 0; _h < 3; _h++) { ui_icon("heart", _mid - 34 + (_h * 34), _y + 430, 26, (_h < _now.known) ? COL_ROSE : COL_LINE); }
		ui_label(_mid, _y + 458, global.wsc_stages[_now.known], u.small, (_now.known > 0) ? COL_ROSE : COL_DIM, fa_center, 240);
		if (_now.deter > 0) { ui_label(_mid, _y + 486, "Out of the way for " + string(_now.deter) + ((_now.deter == 1) ? " day" : " days"), u.small, COL_HOT, fa_center, 240); }
	}
	ui_label(683, _y + 538, "The hearts show what you know, which may not be what is true.", u.small, COL_DIM, fa_center);
}

// ----- Side characters -----
function ui_menu_others(u, s, _y) {
	for (var _i = 0; _i < 3; _i++) {
		var _k = global.wsc_side_ids[_i];
		var _d = global.wsc_side[$ _k];
		var _now = s.women[$ _k];
		var _x = 133 + (_i * 372);
		var _mid = _x + 178;
		ui_panel(_x, _y, 356, 512, COL_DEEP, 1, 18);
		ui_face(_k, _mid, _y + 86, 148);
		ui_label(_mid, _y + 180, _d.name + ", " + string(_d.age), u.head, COL_INK, fa_center);
		ui_label(_mid, _y + 208, wsc_say(s, _d.job), u.small, COL_DIM, fa_center, 316);
		ui_text(_x + 24, _y + 236, wsc_say(s, _d.bio), u.small, COL_INK, 310);
		ui_stat(_x + 24, _y + 342, 308, "heart", "Closeness", _now.bond, COL_ROSE);
		ui_label(_x + 24, _y + 406, "Likes " + string_lower(global.wsc_traits[$ wsc_at(wsc_likes_order(_d.weights), 0)].name) + ". Find her " + ((_d.place == "nextdoor") ? "next door" : "at " + string_replace(global.wsc_places[$ _d.place], "The ", "the ")) + ".", u.small, COL_DIM, fa_left, 316);
		var _line = "Friends, so far";
		var _mine = _now.preg.known && _now.preg.by == "you";
		if (_now.preg.known) { _line = _mine ? "Pregnant, and it is yours" : "Pregnant, by " + global.wsc_rivals[$ _now.preg.by].name; }
		else if (_now.on) { _line = (_now.bond >= _d.try_at) ? "Lovers. It could happen" : "Lovers. She is being careful"; }
		ui_panel(_x + 24, _y + 440, 308, 46, _mine ? COL_HOT : COL_LIFT, 1, 14);
		ui_label(_mid, _y + 463, _line, u.bold, _mine ? COL_DEEP : COL_INK, fa_center, 290);
	}
	ui_label(683, _y + 538, "Other ways a line can go on.", u.small, COL_DIM, fa_center);
}

// ----- Records: what the gadgets from the store show -----
function ui_menu_records(u, s, _y) {
	for (var _i = 0; _i < array_length(global.wsc_girl_ids); _i++) {
		var _k = global.wsc_girl_ids[_i];
		var w = wsc_girl(s, _k);
		var _x = 133 + (_i * 278);
		var _mid = _x + 133;
		ui_panel(_x, _y, 266, 556, COL_DEEP, 1, 18);
		ui_face(_k, _x + 56, _y + 54, 80);
		ui_label(_x + 110, _y + 54, wsc_person_name(s, _k), u.head, COL_INK, fa_left, 144);

		// The history reader
		ui_panel(_x + 12, _y + 106, 242, 282, COL_BG, 1, 14);
		ui_label(_x + 28, _y + 128, "Sexual history", u.bold, COL_INK);
		if (wsc_has_reader(s, _k)) {
			for (var _j = 0; _j < array_length(global.wsc_past_rows); _j++) {
				var _row = global.wsc_past_rows[_j];
				ui_label(_x + 28, _y + 160 + (_j * 27), _row.name, u.small, COL_DIM);
				ui_label(_x + 238, _y + 160 + (_j * 27), string(w.past[$ _row.key]), u.bold, COL_INK, fa_right);
			}
			var _virgin = w.past.first == "";
			ui_label(_x + 28, _y + 330, "Virgin", u.small, COL_DIM);
			ui_label(_x + 238, _y + 330, _virgin ? "Yes" : "No", u.bold, _virgin ? COL_HOT : COL_ROSE, fa_right);
			ui_label(_x + 28, _y + 360, wsc_past_first(w.past), u.small, COL_INK, fa_left, 214);
		}
		else { ui_record_locked(u, _mid, _y + 230, "history reader"); }

		// The baby scanner
		ui_panel(_x + 12, _y + 398, 242, 146, COL_BG, 1, 14);
		ui_label(_x + 28, _y + 420, "Pregnancy", u.bold, COL_INK);
		if (!wsc_has_scanner(s, _k)) { ui_record_locked(u, _mid, _y + 462, "baby scanner"); }
		else if (w.preg.by == "") { ui_label(_x + 28, _y + 456, "Not pregnant", u.body, COL_DIM); }
		else {
			ui_label(_x + 28, _y + 454, "Pregnant", u.body, COL_HOT);
			ui_icon("baby", _x + 226, _y + 452, 26, COL_HOT);
			ui_label(_x + 28, _y + 486, (w.preg.by == "you") ? "You are the father" : "The father is " + wsc_past_name(w.preg.by), u.small, COL_INK, fa_left, 214);
			ui_label(_x + 28, _y + 514, wsc_scan_age(s, w.preg), u.small, COL_INK, fa_left, 214);
		}
	}
}
function ui_record_locked(u, _mid, _y, _gadget) {
	ui_icon("lock", _mid, _y, 34, COL_LINE);
	ui_text(_mid, _y + 28, "Buy her " + _gadget + " at Limpopo", u.small, COL_DIM, 200, fa_center);
}

// ----- You -----
function ui_menu_you(u, s, _y) {
	ui_panel(133, _y, 340, 556, COL_DEEP, 1, 18);
	ui_face("you", 303, _y + 102, 176);
	ui_label(303, _y + 212, s.name + " " + s.line + ", " + string(global.wsc_you_age), u.head, COL_INK, fa_center, 310);
	ui_label(303, _y + 239, "The last of them, so far", u.small, COL_DIM, fa_center);
	ui_label(303, _y + 260, "Penis size " + string(s.inches) + " inches", u.small, COL_DIM, fa_center);
	var _v = wsc_virility(s);
	var _words = (_v < 0.5) ? "Poor" : ((_v < 0.7) ? "Fair" : ((_v < 0.9) ? "Good" : "Very good"));
	ui_text(157, _y + 282, "Fertility today", u.bold, COL_INK);
	ui_label(449, _y + 293, _words, u.bold, COL_HOT, fa_right);
	ui_meter(157, _y + 314, 292, 14, _v * 100, COL_HOT);
	var _line = "Body, rest and supplements raise it.";
	if (s.vitamins > 0) { _line = "Supplements for " + string(s.vitamins) + ((s.vitamins == 1) ? " more day." : " more days."); }
	if (s.boost > 0) { _line += " What you saw is still in your blood, and it helps."; }
	ui_text(157, _y + 342, _line, u.small, COL_DIM, 292);
	ui_stat(157, _y + 430, 292, "eye", "Watching", s.taste, COL_ROSE);
	ui_text(157, _y + 478, "Your taste for being the one who sees. It opens choices other men do not get.", u.small, COL_DIM, 292);

	ui_panel(489, _y, 744, 306, COL_DEEP, 1, 18);
	ui_text(513, _y + 16, "What you have to offer", u.head, COL_INK);
	var _icons = ["dumbbell", "sparkles", "crown", "hand-heart"];
	var _where = ["Train at Kade's Gym", "Work the room at the Lantern", "Go for the promotion at work", "Help at the kitchen in the market"];
	for (var _i = 0; _i < 4; _i++) {
		var _t = global.wsc_trait_ids[_i];
		var _x = 513 + ((_i % 2) * 354);
		var _ty = _y + 58 + (floor(_i / 2) * 118);
		ui_panel(_x, _ty, 342, 108, COL_BG, 1, 14);
		ui_stat(_x + 16, _ty + 14, 310, _icons[_i], global.wsc_traits[$ _t].name, s.you[$ _t], COL_HOT);
		ui_label(_x + 54, _ty + 62, global.wsc_traits[$ _t].note, u.small, COL_INK, fa_left, 276);
		ui_label(_x + 54, _ty + 86, _where[_i], u.small, COL_DIM, fa_left, 276);
	}
	ui_panel(489, _y + 322, 744, 234, COL_DEEP, 1, 18);
	ui_text(513, _y + 338, "The next generation", u.head, COL_INK);
	ui_draw_children(s, 513, _y + 376, 696, false);
}

// ----- Journal, as an open book: two columns a page -----
/// @desc Lays the journal out into pages, newest first.
function ui_make_journal(u) {
	var _pages = [];
	var _now = [];
	var _col = 0;
	var _y = 0;
	var _day = -1;
	var _log = u.s.log;
	for (var _i = array_length(_log) - 1; _i >= 0; _i--) {
		var _l = _log[_i];
		var _h = ui_height(_l.text, u.small, 490) + 10;
		var _head = _l.day != _day;
		if (_y + _h + (_head ? 32 : 0) > 450) {
			_y = 0;
			_col += 1;
			_head = true;
			if (_col == 2) {
				_col = 0;
				array_push(_pages, _now);
				_now = [];
			}
		}
		if (_head) {
			array_push(_now, { col: _col, at: _y, text: "Day " + string(_l.day), head: true });
			_y += 32;
			_day = _l.day;
		}
		array_push(_now, { col: _col, at: _y, text: _l.text, head: false });
		_y += _h;
	}
	if (array_length(_now) > 0) { array_push(_pages, _now); }
	u.journal = _pages;
	u.journal_page = 0;
}
function ui_menu_journal(u, _y) {
	ui_panel(133, _y, 544, 490, COL_DEEP, 1, 18);
	ui_panel(689, _y, 544, 490, COL_DEEP, 1, 18);
	var _n = array_length(u.journal);
	if (_n == 0) { ui_text(159, _y + 20, "Nothing has happened yet.", u.body, COL_DIM); return; }
	var _page = u.journal[u.journal_page];
	for (var _i = 0; _i < array_length(_page); _i++) {
		var _e = _page[_i];
		ui_text(159 + (_e.col * 556), _y + 20 + _e.at, _e.text, _e.head ? u.bold : u.small, _e.head ? COL_HOT : COL_INK, 490);
	}
	if (u.journal_page > 0) { ui_button(133, _y + 502, 180, 48, "Newer", "arrow-left", "newer"); }
	if (u.journal_page < _n - 1) { ui_button(1053, _y + 502, 180, 48, "Older", "chevron-right", "older"); }
	ui_label(683, _y + 528, "Page " + string(u.journal_page + 1) + " of " + string(_n), u.small, COL_DIM, fa_center);
}

// ----- Pause, settings and questions -----
function ui_menu_pause(u) {
	ui_card(493, 128, 380, 510);
	ui_text(683, 154, "Paused", u.big, COL_INK, 400, fa_center);
	ui_button(533, 226, 300, 56, "Resume", "play", "menu_close", "", "main");
	ui_button(533, 296, 300, 56, "Save", "save", "menu", "save");
	ui_button(533, 366, 300, 56, "Load", "folder-open", "menu", "load");
	ui_button(533, 436, 300, 56, "Settings", "settings", "menu", "settings");
	ui_button(533, 506, 300, 56, "Main menu", "house", "title");
	ui_label(683, 600, "Your latest move is always kept too.", u.small, COL_DIM, fa_center);
}
function ui_menu_settings(u) {
	ui_card(383, 158, 600, 432);
	ui_text(423, 184, "Settings", u.big, COL_INK);
	// Full screen
	var _on = u.settings.fullscreen;
	var _over = ui_hit(423, 252, 520, 84, "fullscreen") > 0;
	ui_panel(423, 252, 520, 84, _over ? COL_LIFT : COL_DEEP, 1, 16);
	ui_icon("maximize", 457, 294, 28, COL_INK);
	ui_label(488, 281, "Full screen", u.bold, COL_INK);
	ui_label(488, 307, "F11 does the same at any time", u.small, COL_DIM);
	ui_panel(849, 276, 70, 36, _on ? COL_HOT : COL_LINE, 1, 18);
	ui_disc(_on ? 901 : 867, 294, 14, _on ? COL_DEEP : COL_INK);
	// Master volume
	ui_panel(423, 350, 520, 112, COL_DEEP, 1, 16);
	ui_icon("volume-2", 457, 380, 28, COL_INK);
	ui_label(488, 380, "Master volume", u.bold, COL_INK);
	ui_label(919, 380, string(round(u.settings.volume * 100)) + "%", u.bold, COL_INK, fa_right);
	var _tx = 457;
	var _tw = 452;
	var _near = point_in_rectangle(u.mx, u.my, _tx - 16, 408, _tx + _tw + 16, 448);
	if (_near) { u.over_button = true; }
	if (_near && mouse_check_button_pressed(mb_left)) { u.dragging = true; }
	if (u.dragging) {
		u.over_button = true;
		ui_set_volume((u.mx - _tx) / _tw);
		if (!mouse_check_button(mb_left)) { u.dragging = false; ui_save_settings(); }
	}
	var _knob = _tw * u.settings.volume;
	ui_panel(_tx - 6, 422, _tw + 12, 12, COL_LINE, 1, 6);
	ui_panel(_tx - 6, 422, _knob + 12, 12, COL_HOT, 1, 6);
	ui_disc(_tx + _knob, 428, (_near || u.dragging) ? 17 : 15, COL_INK);
	ui_button(583, 494, 200, 54, "Done", "check", "menu_close", "", "main");
}
/// @desc A question with two answers. See ui_ask.
function ui_menu_ask(u) {
	ui_card(433, 236, 500, 270);
	ui_text(683, 266, u.ask.title, u.big, COL_INK, 480, fa_center);
	ui_text(683, 326, u.ask.text, u.body, COL_DIM, 430, fa_center);
	ui_button(463, 426, 212, 54, u.ask.no, "arrow-left", "menu_close");
	ui_button(691, 426, 212, 54, u.ask.yes, "check", "yes", "", "main");
}

// ----- Permanent upgrades -----
function ui_menu_upgrades(u) {
	ui_hit(0, 0, UI_W, UI_H, "menu_close");
	ui_hit(123, 36, 1120, 696, "nothing");
	u.over_button = !point_in_rectangle(u.mx, u.my, 123, 36, 1243, 732);
	ui_card(123, 36, 1120, 696);
	ui_text(163, 56, "Upgrades", u.big, COL_INK);
	ui_text(163, 106, "Permanent. Pick any level you have unlocked when you start a new game.", u.body, COL_DIM);
	ui_button(1155, 56, 48, 44, "", "x", "menu_close", "", "dark");
	// The purse
	var _points = string(u.mine.points) + ((u.mine.points == 1) ? " Gene Point" : " Gene Points");
	var _pw = ui_width(_points, u.bold) + 62;
	ui_panel(1139 - _pw, 56, _pw, 44, COL_DEEP, 1, 16);
	ui_icon("dna", 1139 - _pw + 26, 78, 22, COL_GOLD);
	ui_label(1139 - _pw + 46, 78, _points, u.bold, COL_GOLD);
	for (var _i = 0; _i < array_length(global.wsc_upgrade_ids); _i++) {
		ui_draw_upgrade(u, 163, 142 + (_i * 91), global.wsc_upgrade_ids[_i]);
	}
	ui_label(683, 702, (u.shop_note != "") ? u.shop_note : "There is no way to earn Gene Points yet.", u.body, (u.shop_note != "") ? COL_HOT : COL_DIM, fa_center, 960);
}
/// @desc One upgrade: what it does, how far it has got, and the next level to buy.
function ui_draw_upgrade(u, _x, _y, _name) {
	var _up = global.wsc_upgrades[$ _name];
	var _level = u.mine.owned[$ _name];
	var _cost = wsc_upgrade_cost(u.mine, _name);
	ui_panel(_x, _y, 1040, 85, COL_DEEP, 1, 18);
	ui_label(_x + 24, _y + 22, _up.name, u.head, COL_INK, fa_left, 220);
	ui_text(_x + 24, _y + 38, _up.note, u.small, COL_DIM, 214);
	// Every level in a row
	for (var _i = 0; _i < array_length(_up.steps); _i++) {
		var _sx = _x + 252 + (_i * 97);
		var _have = _i <= _level;
		ui_panel(_sx, _y + 10, 90, 65, _have ? COL_HOT : COL_BG, 1, 14);
		ui_label(_sx + 45, _y + 30, _up.steps[_i], u.bold, _have ? COL_DEEP : COL_INK, fa_center);
		if (_i == 0) { ui_label(_sx + 45, _y + 55, "Free", u.small, COL_PLUM, fa_center); }
		else if (_have) { ui_icon("check", _sx + 45, _y + 55, 18, COL_PLUM); }
		else {
			ui_icon("dna", _sx + 32, _y + 55, 20, COL_GOLD);
			ui_label(_sx + 55, _y + 55, string(_up.costs[_i - 1]), u.small, COL_DIM, fa_center);
		}
	}
	// The next level
	if (_cost < 0) { ui_label(_x + 931, _y + 42, "All unlocked", u.bold, COL_HOT, fa_center); return; }
	var _can = u.mine.points >= _cost;
	if (_can) { ui_button(_x + 848, _y + 9, 168, 44, "Unlock", "key", "buy", _name, "main"); }
	else {
		ui_panel(_x + 848, _y + 9, 168, 44, COL_LIFT, 0.5, 16);
		ui_label(_x + 932, _y + 31, "Unlock", u.bold, COL_DIM, fa_center);
	}
	ui_label(_x + 932, _y + 68, "Costs " + string(_cost), u.small, _can ? COL_GOLD : COL_ROSE, fa_center);
}

// ----- Save and load -----
function ui_menu_slots(u) {
	var _saving = u.menu == "save";
	ui_hit(0, 0, UI_W, UI_H, "menu_close");
	ui_hit(163, 76, 1040, 616, "nothing");
	u.over_button = !point_in_rectangle(u.mx, u.my, 163, 76, 1203, 692);
	ui_card(163, 76, 1040, 616);
	ui_text(203, 100, _saving ? "Save game" : "Load game", u.big, COL_INK);
	ui_button(1135, 96, 48, 44, "", "x", "menu_close", "", "dark");
	for (var _i = 0; _i < WSC_SLOTS; _i++) {
		ui_draw_slot(u, 203 + ((_i % 2) * 488), 168 + (floor(_i / 2) * 150), _i + 1, _saving);
	}
	var _note = _saving ? "Choose a slot. Continue on the main menu always has your latest move." : "Choose a game to go back to.";
	ui_label(683, 652, (u.slot_note != "") ? u.slot_note : _note, u.body, (u.slot_note != "") ? COL_HOT : COL_DIM, fa_center, 960);
}
function ui_draw_slot(u, _x, _y, _slot, _saving) {
	var _d = u.slots[_slot - 1];
	var _used = is_struct(_d);
	var _over = (_saving || _used) && ui_hit(_x, _y, 472, 134, _saving ? "slot_save" : "slot_load", _slot) > 0;
	ui_panel(_x, _y, 472, 134, _over ? COL_OVER : (_used ? COL_LIFT : COL_DEEP), 1, 18);
	if (!_used) {
		ui_icon(_saving ? "plus" : "save", _x + 66, _y + 67, 34, _saving ? COL_HOT : COL_LINE);
		ui_label(_x + 128, _y + 67, "Slot " + string(_slot) + ", empty", u.body, COL_DIM);
		return;
	}
	var g = _d.game;
	ui_face("her", _x + 66, _y + 67, 96);
	ui_label(_x + 128, _y + 30, g.name + " and " + g.her_name, u.bold, COL_INK, fa_left, 270);
	var _line = g.over ? "Finished: " + g.ending.title : "Day " + string(g.day) + " of " + string(g.days) + ", " + string_lower(global.wsc_phases[g.phase]);
	ui_label(_x + 128, _y + 56, _line, u.body, COL_INK, fa_left, 320);
	ui_icon("heart", _x + 137, _y + 82, 17, COL_ROSE);
	var _w = ui_label(_x + 152, _y + 82, string(round(g.bond)), u.small, COL_INK);
	ui_icon("coins", _x + 176 + _w, _y + 82, 17, COL_GOLD);
	ui_label(_x + 191 + _w, _y + 82, "$" + string(g.money), u.small, COL_INK);
	ui_label(_x + 128, _y + 108, "Slot " + string(_slot) + ", saved " + _d.saved, u.small, COL_DIM);
	ui_button(_x + 416, _y + 12, 42, 40, "", "trash-2", "slot_delete", _slot, "dark");
}
