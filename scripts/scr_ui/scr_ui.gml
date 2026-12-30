// Runs the interface: start-up, settings, input and what each button does.
// scr_ui_kit has the building blocks, scr_ui_screens the main screens, scr_ui_menus the pop-up menus.
// Everything is laid out on a 1366 x 768 screen, and GameMaker scales it to the window.

// Pictures are found by name, so tell the compiler to keep every sprite tagged "art".
gml_pragma("MarkTagAsUsed", "art");

#macro UI_W 1366
#macro UI_H 768

/// @desc Loads fonts and shows the main menu. Called once by obj_game.
function ui_start() {
	randomize();
	global.ui = {
		// where we are: a screen, a place menu on the map, and a pop-up menu over everything
		screen: "title", sheet: "", menu: "", menu_back: [],
		ask: { title: "", text: "", no: "", yes: "", kind: "", arg: "" }, slots: [], slot_note: "",
		save: undefined, s: undefined, scene: undefined,
		logo: font_add("YoungSerif.ttf", 108, false, false, 32, 255),
		big: font_add("YoungSerif.ttf", 66, false, false, 32, 255),
		head: font_add("YoungSerif.ttf", 36, false, false, 32, 255),
		body: font_add("Figtree.ttf", 28, false, false, 32, 255),
		story: font_add("Figtree.ttf", 32, false, false, 32, 255),
		bold: font_add("Figtree-Bold.ttf", 27, false, false, 32, 255),
		small: font_add("Figtree.ttf", 24, false, false, 32, 255),
		// mouse
		mx: 0, my: 0, press: "", click_kind: "", click_arg: "", over_button: false,
		tier: 0, top: 0, in_sheet: false, sheet_box: { left: 0, top: 0, bottom: 0 },
		// text being read out: one page at a time
		pages: [], show_art: false, page: 0, page_text: "", typed: 0,
		// movement
		time: 0, sheet_in: 0, menu_in: 0, town: 2, town_from: 2, town_in: 1, banner: 0, banner_text: "",
		floats: [], float_time: 0,
		// new game form
		field: "", names: { you: "Adam", line: "Vale", her: "Mara" },
		days: 112, pressure: "standard", picks: {},
		// permanent upgrades, shared by every game
		mine: wsc_load_upgrades(), shop_note: "",
		phone: ui_new_phone(),
		journal: [], journal_page: 0,
		settings: ui_load_settings(), dragging: false
	};
	global.ui.save = wsc_load();
	// Start from the best of everything that is unlocked
	global.ui.picks = wsc_allowed_picks(global.ui.mine, global.ui.mine.owned);
	audio_master_gain(global.ui.settings.volume);
	if (global.ui.settings.fullscreen) { window_set_fullscreen(true); }
	gpu_set_texfilter(true);
	display_set_gui_size(UI_W, UI_H);
}

// ----- Settings, kept apart from the saved game -----
#macro UI_SETTINGS_FILE "who_she_chose_settings.json"

function ui_load_settings() {
	var _out = { fullscreen: false, volume: 1, fast_texts: false };
	if (!file_exists(UI_SETTINGS_FILE)) { return _out; }
	var _f = file_text_open_read(UI_SETTINGS_FILE);
	if (_f < 0) { return _out; }
	var _t = file_text_read_string(_f);
	file_text_close(_f);
	try {
		var _data = json_parse(_t);
		_out.fullscreen = bool(_data.fullscreen);
		_out.volume = clamp(_data.volume, 0, 1);
		_out.fast_texts = bool(_data[$ "fast_texts"] ?? false);
	} catch (_error) {
		show_debug_message("Settings could not be read: " + string(_error));
	}
	return _out;
}
function ui_save_settings() {
	var _f = file_text_open_write(UI_SETTINGS_FILE);
	if (_f < 0) { return; }
	file_text_write_string(_f, json_stringify(global.ui.settings));
	file_text_close(_f);
}
function ui_set_fullscreen(_on) {
	window_set_fullscreen(_on);
	global.ui.settings.fullscreen = _on;
	ui_save_settings();
}
/// @desc Sets the master volume, 0 to 1. Every sound in the game goes through it.
function ui_set_volume(_volume) {
	// Whole percents, so that the slider and the number always agree
	global.ui.settings.volume = clamp(round(_volume * 100) / 100, 0, 1);
	audio_master_gain(global.ui.settings.volume);
}

// ----- Input, once a step -----
function ui_step() {
	var u = global.ui;
	ui_move(u);
	if (keyboard_check_pressed(vk_f11)) { ui_set_fullscreen(!u.settings.fullscreen); }
	if (keyboard_check_pressed(vk_escape)) { ui_escape(u); return; }

	if (u.menu == "phone") { ui_phone_step(u); }
	if (u.menu == "settings") {
		var _turn = 0;
		if (keyboard_check_pressed(vk_right)) { _turn = 0.05; }
		if (keyboard_check_pressed(vk_left)) { _turn = -0.05; }
		if (_turn != 0) { ui_set_volume(u.settings.volume + _turn); ui_save_settings(); }
	}
	if (u.screen == "setup" && u.field != "") {
		// Typing a name. Some keyboards put the tab itself in the text
		keyboard_string = string_replace_all(keyboard_string, "\t", "");
		if (string_length(keyboard_string) > 12) { keyboard_string = string_copy(keyboard_string, 1, 12); }
		u.names[$ u.field] = keyboard_string;
		if (keyboard_check_pressed(vk_enter)) { u.field = ""; }
		else if (keyboard_check_pressed(vk_tab)) {
			// Tab goes to the next box and Shift + Tab to the one before
			var _boxes = ["you", "line", "her"];
			var _turn_to = array_get_index(_boxes, u.field) + (keyboard_check(vk_shift) ? 2 : 1);
			ui_clicked("field", _boxes[_turn_to % 3]);
		}
	}
	else if (u.screen == "game" && u.menu == "") {
		if (keyboard_check_pressed(vk_space) || keyboard_check_pressed(vk_enter)) { ui_clicked("next", ""); }
		// Number keys answer a scene once its choices are showing
		if (ui_choices_ready(u)) {
			for (var _n = 1; _n <= min(9, array_length(u.scene.choices)); _n++) {
				if (keyboard_check_pressed(ord(string(_n)))) { ui_clicked("choice", u.scene.choices[_n - 1].index); return; }
			}
		}
	}
	if (u.click_kind != "") {
		var _kind = u.click_kind;
		u.click_kind = "";
		ui_clicked(_kind, u.click_arg);
	}
}
/// @desc Everything that moves by itself.
function ui_move(u) {
	u.time += 1;
	u.sheet_in = lerp(u.sheet_in, (u.sheet != "") ? 1 : 0, 0.25);
	u.menu_in = lerp(u.menu_in, (u.menu != "") ? 1 : 0, 0.3);
	u.town_in = min(1, u.town_in + 0.03);
	ui_phone_wait(u);
	// What happened waits behind the phone
	if (u.menu != "phone") {
		u.typed = min(string_length(u.page_text), u.typed + 2.5);
		if (u.banner > 0) { u.banner -= 1; }
	}
	if (u.float_time > 0) { u.float_time -= 1; }
	// The main menu goes slowly through the day
	if (u.screen == "title" && u.time % 540 == 0) { ui_set_town(u, (u.town + 1) % 3); }
}
function ui_set_town(u, _phase) {
	if (u.town == _phase) { return; }
	u.town_from = u.town;
	u.town = _phase;
	u.town_in = 0;
}
/// @desc Escape goes back one step.
function ui_escape(u) {
	if (u.menu == "phone" && u.phone.app != "home" && !u.phone.by_itself) { ui_clicked("phone_back", ""); }
	else if (u.menu != "") { ui_clicked("menu_close", ""); }
	else if (u.screen == "setup" || u.screen == "ending") { ui_clicked("title", ""); }
	else if (u.sheet != "") { ui_clicked("sheet", ""); }
	else if (u.screen == "game") { ui_clicked("menu", "pause"); }
}
function ui_clicked(_kind, _arg) {
	var u = global.ui;
	if (ui_phone_clicked(u, _kind, _arg)) { return; }
	switch (_kind) {
		// playing
		case "act": ui_play("act", _arg); break;
		case "choice": ui_play("choice", _arg); break;
		case "skip": ui_play("skip", ""); break;
		case "next": ui_next_page(u); break;
		case "sheet": u.sheet = _arg; if (_arg != "") { u.sheet_in = 0; } break;
		// pop-up menus
		case "menu":
			u.field = "";
			ui_open_menu(u, _arg);
			if (_arg == "upgrades") { u.shop_note = ""; }
			if (_arg == "save" || _arg == "load") { ui_read_slots(u); }
			if (_arg == "journal") { ui_make_journal(u); }
			if (_arg == "phone") { u.phone.app = "home"; }
			break;
		case "tab":
			u.menu = _arg;
			if (_arg == "journal") { ui_make_journal(u); }
			break;
		case "menu_close":
			u.menu = (array_length(u.menu_back) > 0) ? array_pop(u.menu_back) : "";
			u.dragging = false;
			break;
		case "older": u.journal_page = min(u.journal_page + 1, max(0, array_length(u.journal) - 1)); break;
		case "newer": u.journal_page = max(u.journal_page - 1, 0); break;
		case "fullscreen": ui_set_fullscreen(!u.settings.fullscreen); break;
		// between screens
		case "title":
			if (is_struct(u.s)) { u.save = u.s; }
			ui_go("title");
			break;
		case "continue":
			u.s = u.save;
			ui_go(u.s.over ? "ending" : "game");
			ui_read(u, false);
			break;
		case "new":
			if (is_struct(u.save) && !u.save.over) {
				ui_ask(u, "Start over?", "Your current game will be replaced once you start day one. Save it to a slot first if you want to keep it.", "Go back", "Start over", "setup", "");
			}
			else { ui_go("setup"); }
			break;
		case "setup": ui_go("setup"); break;
		// saving and loading
		case "yes":
			ui_clicked("menu_close", "");
			ui_clicked(u.ask.kind, u.ask.arg);
			break;
		case "slot_save":
			if (is_struct(u.slots[_arg - 1])) { ui_ask(u, "Replace this save?", "Slot " + string(_arg) + " already holds a game. Saving here replaces it.", "Go back", "Replace", "slot_save_now", _arg); }
			else { ui_clicked("slot_save_now", _arg); }
			break;
		case "slot_save_now":
			var _worked = wsc_save_slot(u.s, _arg);
			ui_read_slots(u);
			u.slot_note = _worked ? "Saved in slot " + string(_arg) + "." : "The game could not be saved. Is the disk full?";
			break;
		case "slot_load":
			if (ui_game_is_kept(u)) { ui_clicked("slot_load_now", _arg); }
			else { ui_ask(u, "Load this game?", "Your current game is not in a save slot, and loading replaces it.", "Go back", "Load", "slot_load_now", _arg); }
			break;
		case "slot_load_now":
			var _found = wsc_load_slot(_arg);
			if (is_undefined(_found)) { ui_read_slots(u); u.slot_note = "That save could not be read."; break; }
			u.s = _found.game;
			u.save = u.s;
			wsc_save(u.s);
			ui_go(u.s.over ? "ending" : "game");
			ui_read(u, false);
			break;
		case "slot_delete": ui_ask(u, "Delete this save?", "The game in slot " + string(_arg) + " will be gone for good.", "Go back", "Delete", "slot_delete_now", _arg); break;
		case "slot_delete_now":
			wsc_delete_slot(_arg);
			ui_read_slots(u);
			u.slot_note = "Slot " + string(_arg) + " is empty now.";
			break;
		case "quit": game_end(); break;
		// new game form
		case "field": u.field = _arg; keyboard_string = u.names[$ _arg]; break;
		case "days": u.days = _arg; break;
		case "pressure": u.pressure = _arg; break;
		case "pick":
			// The upgrade and the level in one number: see ui_pick_row
			u.picks[$ global.wsc_upgrade_ids[floor(_arg / 10)]] = _arg % 10;
			break;
		// permanent upgrades
		case "buy":
			var _up = global.wsc_upgrades[$ _arg];
			var _next = _up.next[u.mine.owned[$ _arg]];
			ui_ask(u, "Unlock " + _next + "?", "This costs " + string(wsc_upgrade_cost(u.mine, _arg)) + " Gene Points. It is yours for good, in every new game.", "Go back", "Unlock", "buy_now", _arg);
			break;
		case "buy_now":
			var _got = wsc_buy_upgrade(u.mine, _arg);
			u.shop_note = _got ? "Unlocked. You can choose it when you start a new game." : "That could not be bought.";
			if (_got) { u.picks[$ _arg] = u.mine.owned[$ _arg]; }
			break;
		case "begin":
			var _picks = wsc_allowed_picks(u.mine, u.picks);
			u.s = wsc_new_game({
				you: ui_name(u.names.you, "Adam"), line: ui_name(u.names.line, "Vale"), her: ui_name(u.names.her, "Mara"),
				days: u.days, pressure: u.pressure, seed: 1 + irandom(2147483000),
				born: wsc_born(_picks), inches: WSC_SIZE_MIN + _picks[$ "inches"]
			});
			ui_go("game");
			ui_after_move(false);
			break;
	}
}
/// @desc Opens a pop-up menu. Closing it goes back to the one it was opened from.
function ui_open_menu(u, _menu) {
	if (u.menu != "") { array_push(u.menu_back, u.menu); }
	u.menu = _menu;
	u.menu_in = 0;
}
/// @desc Asks before doing something. _kind and _arg are the click that follows a yes.
function ui_ask(u, _title, _text, _no, _yes, _kind, _arg) {
	u.ask = { title: _title, text: _text, no: _no, yes: _yes, kind: _kind, arg: _arg };
	ui_open_menu(u, "ask");
}
function ui_read_slots(u) {
	u.slots = [];
	u.slot_note = "";
	for (var _i = 1; _i <= WSC_SLOTS; _i++) { array_push(u.slots, wsc_load_slot(_i)); }
}
/// @desc Would nothing be lost if the current game were replaced?
function ui_game_is_kept(u) {
	if (!is_struct(u.save) || u.save.over) { return true; }
	for (var _i = 0; _i < array_length(u.slots); _i++) {
		if (!is_struct(u.slots[_i])) { continue; }
		var _g = u.slots[_i].game;
		if (_g.rng == u.save.rng && _g.day == u.save.day && _g.phase == u.save.phase && array_length(_g.log) == array_length(u.save.log)
			&& array_length(_g.queue) == array_length(u.save.queue)) { return true; }
	}
	return false;
}
function ui_go(_screen) {
	var u = global.ui;
	u.screen = _screen;
	u.sheet = "";
	u.menu = "";
	u.menu_back = [];
	u.field = "";
	u.dragging = false;
	u.float_time = 0;
	u.banner = 0;
	u.phone = ui_new_phone();
	if (_screen == "game" || _screen == "ending") { ui_set_town(u, (_screen == "ending" && u.s.ending.success) ? 0 : u.s.phase); }
}
function ui_name(_text, _fallback) {
	var _t = string_trim(_text);
	return (_t == "") ? _fallback : _t;
}

// ----- After each move -----
function ui_play(_how, _arg) {
	var u = global.ui;
	var s = u.s;
	var _before = ui_snapshot(s);
	var _when = (s.day * 3) + s.phase;
	var _stage = s.stage;
	var _texts = ui_phone_count(s);
	if (_how == "act") { wsc_act(s, _arg); }
	if (_how == "choice") { wsc_choose(s, _arg); }
	if (_how == "skip") { wsc_skip_day(s); }
	ui_float_changes(u, _before, ui_snapshot(s));
	ui_after_move((s.day * 3) + s.phase != _when);
	if (s.stage > _stage && !s.over) {
		u.banner = 150;
		u.banner_text = (s.stage == 2) ? "Married to " + s.her_name : "Dating " + s.her_name;
	}
	ui_phone_ring(u, _texts);
}
function ui_after_move(_time_passed) {
	var u = global.ui;
	u.save = u.s;
	wsc_save(u.s);
	if (u.s.over) { ui_go("ending"); return; }
	ui_set_town(u, u.s.phase);
	if (_time_passed) {
		u.sheet = "";
		u.banner = 80;
		u.banner_text = global.wsc_days[wsc_weekday(u.s)] + " " + string_lower(global.wsc_phases[u.s.phase]);
	}
	if (array_length(u.s.queue) > 0) { u.sheet = ""; }
	ui_read(u, true);
}
/// @desc Collects what there is to read now, as pages. A scene's choices show after its last page.
function ui_read(u, _type_it) {
	var s = u.s;
	u.pages = [];
	u.scene = undefined;
	u.show_art = true;
	if (s.over) { return; }
	if (array_length(s.queue) > 0) {
		u.scene = wsc_scene(s);
		if (s.last_text != "" && u.scene.name != "opening") { ui_add_page(u, s.last_text); }
		for (var _i = 0; _i < array_length(u.scene.text); _i++) { ui_add_page(u, u.scene.text[_i]); }
	} else {
		if (s.last_text != "") { ui_add_page(u, s.last_text); }
		for (var _i = 0; _i < array_length(s.news); _i++) {
			var _n = s.news[_i];
			if (_n.day == s.day || (_n.day == s.day - 1 && s.phase == 0)) { ui_add_page(u, _n.text); }
		}
		if (s.phase == 0 && wsc_weekday(s) == 0) { ui_add_page(u, global.wsc_notes[floor((s.day - 1) / 7)]); }
	}
	if (array_length(u.pages) == 0) { ui_add_page(u, "The day is yours. Choose a place on the map."); }
	ui_open_page(u, 0);
	if (!_type_it) { u.typed = string_length(u.page_text); }
}
/// @desc Adds a text, over several pages if it has more than three lines.
function ui_add_page(u, _text) {
	var _rows = string_split(ui_wrap(_text, u.story, is_struct(u.scene) ? 1090 : 770), "\n");
	var _page = "";
	for (var _i = 0; _i < array_length(_rows); _i++) {
		if (_i > 0 && _i % 3 == 0) { array_push(u.pages, _page); _page = ""; }
		_page += ((_page == "") ? "" : "\n") + _rows[_i];
	}
	array_push(u.pages, _page);
}
function ui_open_page(u, _page) {
	u.page = _page;
	u.page_text = u.pages[_page];
	u.typed = 0;
}
/// @desc Finishes the page that is being typed, or turns to the next one.
function ui_next_page(u) {
	if (array_length(u.pages) == 0) { return; }
	if (u.typed < string_length(u.page_text)) { u.typed = string_length(u.page_text); }
	else {
		u.show_art = false;
		if (u.page < array_length(u.pages) - 1) { ui_open_page(u, u.page + 1); }
	}
}
function ui_choices_ready(u) {
	return is_struct(u.scene) && u.page == array_length(u.pages) - 1 && u.typed >= string_length(u.page_text);
}

// ----- The little "+3 Closeness" tags -----
function ui_snapshot(s) {
	return [s.bond, s.trust, s.taste, s.you.body, s.you.charm, s.you.status, s.you.care, s.money];
}
function ui_float_changes(u, _before, _after) {
	var _names = [(u.s.stage == 0) ? "Interest" : "Closeness", "Trust", "Watching", "Body", "Charm", "Status", "Care", "Money"];
	var _icons = ["heart", "hand-heart", "eye", "dumbbell", "sparkles", "crown", "hand-heart", "coins"];
	u.floats = [];
	for (var _i = 0; _i < array_length(_names); _i++) {
		var _d = round(_after[_i]) - round(_before[_i]);
		if (_d == 0) { continue; }
		var _t = ((_d > 0) ? "+" : "-") + ((_i == 7) ? "$" : "") + string(abs(_d));
		array_push(u.floats, { text: (_i == 7) ? _t : _t + " " + _names[_i], icon: _icons[_i], good: _d > 0 });
	}
	u.float_time = (array_length(u.floats) > 0) ? 170 : 0;
}

// ----- One frame -----
function ui_draw() {
	var u = global.ui;
	u.mx = device_mouse_x_to_gui(0);
	u.my = device_mouse_y_to_gui(0);
	u.over_button = false;
	u.in_sheet = false;
	// Only the topmost layer can be clicked: the screen, then a scene, then a pop-up menu
	u.top = 0;
	if (u.screen == "game" && is_struct(u.scene)) { u.top = 1; }
	if (u.menu != "") { u.top = 2; }
	u.tier = 0;
	draw_set_alpha(1);
	ui_draw_town(u);
	switch (u.screen) {
		case "title": ui_draw_title(u); break;
		case "setup": ui_draw_setup(u); break;
		case "game": ui_draw_game(u); break;
		case "ending": ui_draw_ending(u); break;
	}
	if (u.menu != "") {
		u.tier = 2;
		ui_draw_menu(u);
	}
	if (mouse_check_button_released(mb_left)) { u.press = ""; }
	window_set_cursor(u.over_button ? cr_handpoint : cr_default);
}
