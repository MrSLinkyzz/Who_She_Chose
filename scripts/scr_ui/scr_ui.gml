// Draws the game and reads the mouse and keyboard. The rules live in scr_engine.
// Everything is laid out on a 1366 x 768 screen, and GameMaker scales it to the window.

// Pictures are found by name, so tell the compiler to keep every sprite tagged "art".
gml_pragma("MarkTagAsUsed", "art");

#macro UI_W 1366
#macro UI_H 768
#macro UI_TOP 64
#macro UI_SPLIT 946

#macro COL_BG make_colour_rgb(59, 10, 30)
#macro COL_DEEP make_colour_rgb(41, 5, 15)
#macro COL_LIFT make_colour_rgb(84, 20, 45)
#macro COL_OVER make_colour_rgb(109, 31, 61)
#macro COL_INK make_colour_rgb(255, 230, 222)
#macro COL_DIM make_colour_rgb(221, 169, 172)
#macro COL_LINE make_colour_rgb(124, 48, 73)
#macro COL_HOT make_colour_rgb(217, 242, 75)
#macro COL_ROSE make_colour_rgb(255, 143, 134)
#macro COL_PLUM make_colour_rgb(122, 47, 72)

/// @desc Loads fonts and shows the title screen. Called once by obj_game.
function ui_start() {
	randomize();
	// Fonts are loaded at twice their size and drawn at half, so they stay sharp in a big window.
	global.ui = {
		screen: "title", tab: "her", ask: false, save: undefined, s: undefined,
		big: font_add("YoungSerif.ttf", 60, false, false, 32, 255),
		head: font_add("YoungSerif.ttf", 32, false, false, 32, 255),
		body: font_add("Figtree.ttf", 25, false, false, 32, 255),
		bold: font_add("Figtree-Bold.ttf", 25, false, false, 32, 255),
		small: font_add("Figtree.ttf", 21, false, false, 32, 255),
		mx: 0, my: 0, press: "", click_kind: "", click_arg: "", over_button: false,
		clip_top: 0, scroll: 0, scroll_max: 0, panel: 0, panel_max: 0, key_choice: 0,
		field: "", names: { you: "Adam", line: "Vale", her: "Mara" },
		origin: "keeper", days: 56, pressure: "standard",
		settings: ui_load_settings(), dragging: false
	};
	global.ui.save = wsc_load();
	audio_master_gain(global.ui.settings.volume);
	if (global.ui.settings.fullscreen) { window_set_fullscreen(true); }
	gpu_set_texfilter(true);
	display_set_gui_size(UI_W, UI_H);
}

// ----- Settings, kept apart from the saved game -----
#macro UI_SETTINGS_FILE "who_she_chose_settings.json"

function ui_load_settings() {
	var _out = { fullscreen: false, volume: 1 };
	if (!file_exists(UI_SETTINGS_FILE)) { return _out; }
	var _f = file_text_open_read(UI_SETTINGS_FILE);
	if (_f < 0) { return _out; }
	var _t = file_text_read_string(_f);
	file_text_close(_f);
	try {
		var _data = json_parse(_t);
		_out.fullscreen = bool(_data.fullscreen);
		_out.volume = clamp(_data.volume, 0, 1);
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
	if (keyboard_check_pressed(vk_f11)) { ui_set_fullscreen(!u.settings.fullscreen); }
	if (keyboard_check_pressed(vk_escape)) {
		if (u.ask) { ui_clicked("ask_no", ""); }
		else if (u.screen == "game" || u.screen == "ending") { ui_clicked("menu", ""); }
		else if (u.screen != "title") { ui_clicked("title", ""); }
		return;
	}
	if (u.screen == "settings") {
		var _turn = 0;
		if (keyboard_check_pressed(vk_right)) { _turn = 0.05; }
		if (keyboard_check_pressed(vk_left)) { _turn = -0.05; }
		if (_turn != 0) { ui_set_volume(u.settings.volume + _turn); ui_save_settings(); }
	}

	if (u.screen == "setup" && u.field != "") {
		// Typing a name
		if (string_length(keyboard_string) > 12) { keyboard_string = string_copy(keyboard_string, 1, 12); }
		u.names[$ u.field] = keyboard_string;
		if (keyboard_check_pressed(vk_enter)) { u.field = ""; }
	}
	var _wheel = 0;
	if (mouse_wheel_down()) { _wheel = 70; }
	if (mouse_wheel_up()) { _wheel = -70; }
	if (keyboard_check_pressed(vk_pagedown)) { _wheel = 400; }
	if (keyboard_check_pressed(vk_pageup)) { _wheel = -400; }
	if (_wheel != 0) {
		if (u.screen == "game" && u.mx > UI_SPLIT) { u.panel = clamp(u.panel + _wheel, 0, u.panel_max); }
		else { u.scroll = clamp(u.scroll + _wheel, 0, u.scroll_max); }
	}
	// Number keys answer a scene
	if (u.screen == "game" && !u.ask && array_length(u.s.queue) > 0) {
		for (var _n = 1; _n <= 9; _n++) {
			if (keyboard_check_pressed(ord(string(_n)))) {
				var _c = wsc_scene(u.s).choices;
				if (_n <= array_length(_c)) { ui_clicked("choice", _c[_n - 1].index); return; }
			}
		}
	}
	if (u.click_kind != "") {
		var _kind = u.click_kind;
		u.click_kind = "";
		ui_clicked(_kind, u.click_arg);
	}
}
function ui_clicked(_kind, _arg) {
	var u = global.ui;
	switch (_kind) {
		case "act": wsc_act(u.s, _arg); ui_after_move(); break;
		case "choice": wsc_choose(u.s, _arg); ui_after_move(); break;
		case "skip": wsc_skip_day(u.s); ui_after_move(); break;
		case "tab": u.tab = _arg; u.panel = 0; break;
		case "menu": u.screen = "title"; u.save = u.s; u.scroll = 0; break;
		case "continue":
			u.s = u.save;
			u.screen = u.s.over ? "ending" : "game";
			u.scroll = 0;
			break;
		case "new":
			if (is_struct(u.save) && !u.save.over) { u.ask = true; }
			else { u.screen = "setup"; u.scroll = 0; }
			break;
		case "ask_yes": u.ask = false; u.screen = "setup"; u.scroll = 0; break;
		case "ask_no": u.ask = false; break;
		case "field": u.field = _arg; keyboard_string = u.names[$ _arg]; break;
		case "origin": u.origin = _arg; break;
		case "days": u.days = _arg; break;
		case "pressure": u.pressure = _arg; break;
		case "title": u.screen = "title"; u.field = ""; u.dragging = false; break;
		case "settings": u.screen = "settings"; break;
		case "fullscreen": ui_set_fullscreen(!u.settings.fullscreen); break;
		case "quit": game_end(); break;
		case "begin":
			u.field = "";
			u.s = wsc_new_game({
				you: ui_name(u.names.you, "Adam"), line: ui_name(u.names.line, "Vale"), her: ui_name(u.names.her, "Mara"),
				origin: u.origin, days: u.days, pressure: u.pressure, seed: 1 + irandom(2147483000)
			});
			u.screen = "game";
			u.tab = "her";
			ui_after_move();
			break;
	}
}
function ui_name(_text, _fallback) {
	var _t = string_trim(_text);
	return (_t == "") ? _fallback : _t;
}
function ui_after_move() {
	var u = global.ui;
	u.scroll = 0;
	u.save = u.s;
	wsc_save(u.s);
	if (u.s.over) { u.screen = "ending"; }
}

// ----- Drawing helpers. Each returns the height it used. -----
function ui_height(_text, _font, _width) {
	draw_set_font(_font);
	return string_height_ext(_text, ui_line(_font), _width * 2) / 2;
}
function ui_width(_text, _font) {
	draw_set_font(_font);
	return string_width(_text) / 2;
}
/// @desc Shortens a text until it fits the width.
function ui_fit(_text, _font, _width) {
	if (ui_width(_text, _font) <= _width) { return _text; }
	var _n = string_length(_text);
	while (_n > 1 && ui_width(string_copy(_text, 1, _n) + "...", _font) > _width) { _n--; }
	return string_copy(_text, 1, _n) + "...";
}
/// @desc Distance between lines, in font units (twice the screen size).
function ui_line(_font) {
	var u = global.ui;
	if (_font == u.big) { return 88; }
	if (_font == u.head) { return 52; }
	if (_font == u.small) { return 40; }
	return 50;
}
function ui_text(_x, _y, _text, _font, _colour, _width = 2000, _align = fa_left) {
	var _h = ui_height(_text, _font, _width);
	if (_y + _h > 0 && _y < UI_H) {
		draw_set_halign(_align);
		draw_set_valign(fa_top);
		draw_set_colour(_colour);
		draw_text_ext_transformed(_x, _y, _text, ui_line(_font), _width * 2, 0.5, 0.5, 0);
		draw_set_halign(fa_left);
	}
	return _h;
}
function ui_box(_x, _y, _w, _h, _colour, _round = 0) {
	draw_set_colour(_colour);
	if (_round > 0) { draw_roundrect_ext(_x, _y, _x + _w, _y + _h, _round, _round, false); }
	else { draw_rectangle(_x, _y, _x + _w, _y + _h, false); }
}
function ui_frame(_x, _y, _w, _h, _colour) {
	draw_set_colour(_colour);
	draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 8, 8, true);
}
/// @desc Is the mouse over this area? Nothing above clip_top counts, since the bar covers it.
function ui_over(_x, _y, _w, _h) {
	var u = global.ui;
	return u.my >= u.clip_top && point_in_rectangle(u.mx, u.my, _x, _y, _x + _w, _y + _h);
}
/// @desc Makes an area clickable. Returns true while the mouse is over it.
function ui_hit(_x, _y, _w, _h, _kind, _arg, _layer = false) {
	var u = global.ui;
	if (u.ask != _layer || !ui_over(_x, _y, _w, _h)) { return false; }
	u.over_button = true;
	var _key = _kind + ":" + string(_arg);
	if (mouse_check_button_pressed(mb_left)) { u.press = _key; }
	if (mouse_check_button_released(mb_left) && u.press == _key) {
		u.press = "";
		u.click_kind = _kind;
		u.click_arg = _arg;
	}
	return true;
}
/// @desc A button that fits its label. _main is the bright one. Returns its width.
function ui_button(_x, _y, _label, _kind, _arg, _main, _layer = false) {
	var u = global.ui;
	var _w = ui_width(_label, u.bold) + 44;
	var _over = ui_hit(_x, _y, _w, 46, _kind, _arg, _layer);
	if (_main) { ui_box(_x, _y, _w, 46, _over ? COL_INK : COL_HOT, 8); }
	else {
		if (_over) { ui_box(_x, _y, _w, 46, COL_LIFT, 8); }
		ui_frame(_x, _y, _w, 46, COL_DIM);
	}
	ui_text(_x + 22, _y + 12, _label, u.bold, _main ? COL_DEEP : COL_INK);
	return _w;
}
function ui_paragraphs(_x, _y, _lines, _font, _colour, _width) {
	var _start = _y;
	for (var _i = 0; _i < array_length(_lines); _i++) {
		_y += ui_text(_x, _y, _lines[_i], _font, _colour, _width) + 12;
	}
	return _y - _start;
}
function ui_bar(_x, _y, _w, _label, _value, _colour) {
	var u = global.ui;
	ui_text(_x, _y, _label, u.small, COL_INK);
	ui_box(_x + 92, _y + 7, _w - 130, 8, COL_LIFT);
	if (_value >= 1) { ui_box(_x + 92, _y + 7, (_w - 130) * _value / 100, 8, _colour); }
	ui_text(_x + _w, _y, string(round(_value)), u.small, COL_INK, 200, fa_right);
	return 27;
}
/// @desc Optional art. If the project has a sprite with this name it is drawn, fitted to the space.
///       With no such sprite nothing is drawn and no space is used. See docs/IMAGES.md.
function ui_art(_x, _y, _name, _max_w, _max_h) {
	var _sprite = asset_get_index("art_" + _name);
	if (!sprite_exists(_sprite)) { return 0; }
	var _scale = min(_max_w / sprite_get_width(_sprite), _max_h / sprite_get_height(_sprite));
	var _w = sprite_get_width(_sprite) * _scale;
	var _h = sprite_get_height(_sprite) * _scale;
	var _frame = 0;
	if (sprite_get_number(_sprite) > 1) { _frame = floor(current_time / 100) % sprite_get_number(_sprite); }
	draw_sprite_stretched(_sprite, _frame, _x, _y, _w, _h);
	return _h + 16;
}
/// @desc Art for a scene, preferring a version for one person: art_scene_spy_eli, then art_scene_spy.
function ui_scene_art(_x, _y, _name, _arg, _max_w, _max_h) {
	if (_arg != "") {
		var _h = ui_art(_x, _y, _name + "_" + _arg, _max_w, _max_h);
		if (_h > 0) { return _h; }
	}
	return ui_art(_x, _y, _name, _max_w, _max_h);
}
function ui_wire(_x1, _y1, _x2, _y2, _colour = COL_DIM) {
	draw_set_colour(_colour);
	draw_line_width(_x1, _y1, _x2, _y2, 2);
}
function ui_diamond(_x, _y, _r, _colour, _filled) {
	draw_set_colour(_colour);
	if (_filled) {
		draw_triangle(_x - _r, _y, _x, _y - _r, _x + _r, _y, false);
		draw_triangle(_x - _r, _y, _x, _y + _r, _x + _r, _y, false);
		return;
	}
	ui_wire(_x - _r, _y, _x, _y - _r, _colour);
	ui_wire(_x, _y - _r, _x + _r, _y, _colour);
	ui_wire(_x + _r, _y, _x, _y + _r, _colour);
	ui_wire(_x, _y + _r, _x - _r, _y, _colour);
}

// ----- One frame -----
function ui_draw() {
	var u = global.ui;
	u.mx = device_mouse_x_to_gui(0);
	u.my = device_mouse_y_to_gui(0);
	u.over_button = false;
	u.clip_top = 0;
	draw_set_alpha(1);
	draw_set_circle_precision(48);
	ui_box(0, 0, UI_W, UI_H, COL_BG);
	switch (u.screen) {
		case "title": ui_draw_title(); break;
		case "setup": ui_draw_setup(); break;
		case "settings": ui_draw_settings(); break;
		case "game": ui_draw_game(); break;
		case "ending": ui_draw_ending(); break;
	}
	if (u.ask) { ui_draw_ask(); }
	if (mouse_check_button_released(mb_left)) { u.press = ""; }
	window_set_cursor(u.over_button ? cr_handpoint : cr_default);
}
function ui_draw_ask() {
	var u = global.ui;
	u.clip_top = 0;
	draw_set_alpha(0.85);
	ui_box(0, 0, UI_W, UI_H, COL_DEEP);
	draw_set_alpha(1);
	ui_box(443, 270, 480, 210, COL_BG, 12);
	ui_text(475, 298, "Start over?", u.head, COL_INK);
	ui_text(475, 346, "Your current game will be replaced.", u.body, COL_INK);
	var _w = ui_button(475, 402, "Start over", "ask_yes", "", true, true);
	ui_button(487 + _w, 402, "Keep playing", "ask_no", "", false, true);
}

/// @desc The family pedigree: squares are men, circles are women, and it narrows to you.
function ui_draw_tree(_mid) {
	var _counts = [8, 6, 4, 2];
	var _child = [[0, 1, 4, 5], [0, 1, 3], [0, 1]];
	for (var _k = 0; _k < 4; _k++) {
		var _n = _counts[_k];
		var _y = 46 + (_k * 74);
		var _gap = 108 + (_k * 4);
		for (var _i = 0; _i < _n; _i += 2) {
			var _a = _mid + ((_i - ((_n - 1) / 2)) * _gap);
			var _b = _a + _gap;
			var _m = (_a + _b) / 2;
			ui_wire(_a, _y, _b, _y);
			if (_k < 3) {
				var _to = _child[_k][_i / 2];
				var _tx = _mid + ((_to - ((_counts[_k + 1] - 1) / 2)) * (_gap + 4));
				ui_wire(_m, _y, _m, _y + 36);
				ui_wire(_m, _y + 36, _tx, _y + 36);
				ui_wire(_tx, _y + 36, _tx, _y + 74);
			} else {
				ui_wire(_m, _y, _m, _y + 74);
			}
			ui_box(_a - 14, _y - 14, 28, 28, COL_INK);
			draw_set_colour(COL_ROSE);
			draw_circle(_b, _y, 15, false);
		}
	}
	ui_box(_mid - 21, 324, 42, 42, COL_HOT);
	ui_text(_mid + 34, 334, "You", global.ui.body, COL_INK);
	for (var _d = 0; _d < 3; _d++) { ui_wire(_mid, 372 + (_d * 11), _mid, 377 + (_d * 11), COL_HOT); }
	ui_diamond(_mid, 422, 16, COL_HOT, false);
}
function ui_draw_title() {
	var u = global.ui;
	var _split = 436;
	ui_box(_split, 0, UI_W - _split, UI_H, COL_DEEP);
	if (ui_art(_split + 40, 30, "title", UI_W - _split - 80, 470) == 0) { ui_draw_tree((_split + UI_W) / 2); }

	ui_text(56, 150, "Who She Chose", u.big, COL_INK);
	ui_text(58, 206, "A game about natural selection", u.small, COL_DIM);
	var _y = 270;
	if (is_struct(u.save)) {
		_y += ui_menu_item(_y, u.save.over ? "See your ending" : "Continue, day " + string(u.save.day), "continue", true);
		_y += ui_menu_item(_y, "New game", "new", false);
	} else {
		_y += ui_menu_item(_y, "I am 18 or older. New game", "new", true);
	}
	_y += ui_menu_item(_y, "Settings", "settings", false);
	ui_menu_item(_y, "Quit", "quit", false);

	var _tx = _split + 150;
	_y = 540;
	_y += ui_text(_tx, _y, "You are the last of your family. The woman you live with wants a child this summer, and four other men have noticed her. Compete, spy, bargain, look elsewhere, or open the door and watch. You may also do nothing, and let it end with you.", u.body, COL_INK, 630) + 14;
	ui_text(_tx, _y, "For adults only. Contains infidelity, voyeurism, cuckolding and pregnancy. Everyone in it is an adult and makes their own choices. Nothing is shown graphically.", u.small, COL_DIM, 630);
}
/// @desc One line of the main menu. Returns the space it used.
function ui_menu_item(_y, _label, _kind, _main) {
	var u = global.ui;
	var _over = ui_hit(56, _y, 324, 52, _kind, "");
	if (_main) { ui_box(56, _y, 324, 52, _over ? COL_INK : COL_HOT, 8); }
	else { ui_box(56, _y, 324, 52, _over ? COL_OVER : COL_LIFT, 8); }
	ui_text(76, _y + 15, _label, u.bold, _main ? COL_DEEP : COL_INK);
	return 62;
}

// ----- Settings -----
function ui_draw_settings() {
	var u = global.ui;
	var _x = 383;
	var _w = 600;
	ui_text(_x, 150, "Settings", u.big, COL_INK);

	// Full screen
	var _on = u.settings.fullscreen;
	var _over = ui_hit(_x, 240, _w, 76, "fullscreen", "");
	ui_box(_x, 240, _w, 76, _over ? COL_LIFT : COL_DEEP, 8);
	ui_text(_x + 22, 254, "Full screen", u.bold, COL_INK);
	ui_text(_x + 22, 281, "F11 does the same at any time", u.small, COL_DIM);
	ui_text(_x + _w - 98, 267, _on ? "On" : "Off", u.body, COL_INK, 200, fa_right);
	ui_box(_x + _w - 82, 263, 60, 30, _on ? COL_HOT : COL_LINE, 30);
	draw_set_colour(_on ? COL_DEEP : COL_INK);
	draw_circle(_x + _w - (_on ? 37 : 67), 278, 11, false);

	// Master volume
	ui_box(_x, 328, _w, 110, COL_DEEP, 8);
	ui_text(_x + 22, 344, "Master volume", u.bold, COL_INK);
	ui_text(_x + _w - 22, 344, string(round(u.settings.volume * 100)) + "%", u.body, COL_INK, 200, fa_right);
	var _tx = _x + 34;
	var _tw = _w - 68;
	var _near = ui_over(_tx - 14, 380, _tw + 28, 44);
	if (_near) { u.over_button = true; }
	if (_near && mouse_check_button_pressed(mb_left)) { u.dragging = true; }
	if (u.dragging) {
		u.over_button = true;
		ui_set_volume((u.mx - _tx) / _tw);
		if (!mouse_check_button(mb_left)) { u.dragging = false; ui_save_settings(); }
	}
	var _knob = _tw * u.settings.volume;
	ui_box(_tx, 399, _tw, 6, COL_LINE, 6);
	if (_knob >= 1) { ui_box(_tx, 399, _knob, 6, COL_HOT, 6); }
	draw_set_colour((_near || u.dragging) ? COL_INK : COL_HOT);
	draw_circle(_tx + _knob, 402, 12, false);

	ui_button(_x, 466, "Back", "title", "", true);
}

// ----- New game -----
function ui_draw_setup() {
	var u = global.ui;
	ui_text(183, 34, "Before the summer", u.big, COL_INK);
	var _fields = ["you", "line", "her"];
	var _labels = ["Your name", "Your family name", "Her name"];
	for (var _i = 0; _i < 3; _i++) {
		var _x = 183 + (_i * 338);
		var _f = _fields[_i];
		ui_text(_x, 112, _labels[_i], u.small, COL_DIM);
		ui_hit(_x, 136, 324, 46, "field", _f);
		ui_box(_x, 136, 324, 46, COL_DEEP, 8);
		ui_frame(_x, 136, 324, 46, (u.field == _f) ? COL_HOT : COL_LINE);
		var _caret = (u.field == _f && floor(current_time / 500) % 2 == 0) ? "|" : "";
		ui_text(_x + 14, 147, u.names[$ _f] + _caret, u.body, COL_INK);
	}
	ui_text(183, 208, "What you were born with", u.head, COL_INK);
	for (var _i = 0; _i < 4; _i++) {
		var _k = global.wsc_origin_ids[_i];
		ui_option(183 + (_i * 252), 246, 244, 98, global.wsc_origins[$ _k], u.origin == _k, "origin", _k);
	}
	ui_text(183, 372, "How long the summer is", u.head, COL_INK);
	for (var _i = 0; _i < 3; _i++) {
		var _l = global.wsc_lengths[_i];
		ui_option(183 + (_i * 338), 410, 324, 76, _l, u.days == _l.days, "days", _l.days);
	}
	ui_text(183, 514, "How hard the rivals push", u.head, COL_INK);
	for (var _i = 0; _i < 3; _i++) {
		var _k = global.wsc_pressure_ids[_i];
		ui_option(183 + (_i * 338), 552, 324, 76, global.wsc_pressure[$ _k], u.pressure == _k, "pressure", _k);
	}
	var _w = ui_button(183, 668, "Start day one", "begin", "", true);
	ui_button(195 + _w, 668, "Back", "title", "", false);
}
function ui_option(_x, _y, _w, _h, _data, _picked, _kind, _arg) {
	var u = global.ui;
	var _over = ui_hit(_x, _y, _w, _h, _kind, _arg);
	ui_box(_x, _y, _w, _h, _picked ? COL_INK : (_over ? COL_LIFT : COL_DEEP), 8);
	ui_text(_x + 14, _y + 12, _data.name, u.bold, _picked ? COL_DEEP : COL_INK);
	ui_text(_x + 14, _y + 38, _data.note, u.small, _picked ? COL_PLUM : COL_DIM, _w - 28);
}

// ----- The day -----
function ui_draw_game() {
	var u = global.ui;
	var s = u.s;
	// The story and the panel scroll under the top bar, so the bar is drawn last.
	u.clip_top = UI_TOP;
	var _bottom = ui_draw_story(s, 40, UI_TOP + 26 - u.scroll, UI_SPLIT - 80);
	u.scroll_max = max(0, _bottom + u.scroll + 40 - UI_H);
	u.scroll = min(u.scroll, u.scroll_max);
	ui_scrollbar(UI_SPLIT - 8, UI_TOP, u.scroll, u.scroll_max);

	ui_box(UI_SPLIT, UI_TOP, UI_W - UI_SPLIT, UI_H - UI_TOP, COL_DEEP);
	u.clip_top = UI_TOP + 48;
	var _px = UI_SPLIT + 24;
	var _pw = UI_W - _px - 28;
	var _py = u.clip_top + 20 - u.panel;
	switch (u.tab) {
		case "her": _py = ui_panel_her(s, _px, _py, _pw); break;
		case "rivals": _py = ui_panel_rivals(s, _px, _py, _pw); break;
		case "others": _py = ui_panel_others(s, _px, _py, _pw); break;
		case "you": _py = ui_panel_you(s, _px, _py, _pw); break;
	}
	u.panel_max = max(0, _py + u.panel + 30 - UI_H);
	u.panel = min(u.panel, u.panel_max);
	ui_scrollbar(UI_W - 8, u.clip_top, u.panel, u.panel_max);

	u.clip_top = 0;
	ui_box(UI_SPLIT, UI_TOP, UI_W - UI_SPLIT, 48, COL_DEEP);
	var _tabs = ["her", "rivals", "others", "you"];
	var _names = [s.her_name, "Rivals", "Others", "You"];
	for (var _i = 0; _i < 4; _i++) {
		var _x = UI_SPLIT + (_i * 105);
		var _on = u.tab == _tabs[_i];
		var _over = ui_hit(_x, UI_TOP, 105, 47, "tab", _tabs[_i]);
		ui_text(_x + 52, UI_TOP + 14, ui_fit(_names[_i], u.body, 98), u.body, (_on || _over) ? COL_INK : COL_DIM, 400, fa_center);
		if (_on) { ui_box(_x, UI_TOP + 45, 104, 3, COL_HOT); }
	}
	ui_wire(UI_SPLIT, UI_TOP + 48, UI_W, UI_TOP + 48, COL_LINE);
	ui_wire(UI_SPLIT, UI_TOP, UI_SPLIT, UI_H, COL_LINE);

	ui_box(0, 0, UI_W, UI_TOP, COL_DEEP);
	ui_text(40, 18, "Day " + string(s.day), u.head, COL_INK);
	ui_text(52 + ui_width("Day " + string(s.day), u.head), 25, "of " + string(s.days) + ", " + string_lower(global.wsc_phases[s.phase]), u.small, COL_DIM);
	ui_stat(720, string(round(s.energy)), "energy");
	ui_stat(870, "$" + string(s.money), "rent $" + string(WSC_RENT) + " on Sunday");
	if (ui_hit(1270, 8, 80, 48, "menu", "")) { ui_box(1270, 14, 80, 36, COL_LIFT, 8); }
	ui_text(1310, 22, "Menu", u.small, COL_INK, 200, fa_center);
}
function ui_stat(_x, _value, _label) {
	var u = global.ui;
	ui_text(_x, 20, _value, u.bold, COL_INK);
	ui_text(_x + ui_width(_value, u.bold) + 8, 23, _label, u.small, COL_DIM);
}
function ui_scrollbar(_x, _top, _at, _max) {
	if (_max <= 0) { return; }
	var _view = UI_H - _top;
	var _size = _view * _view / (_view + _max);
	ui_box(_x, _top + ((_view - _size) * _at / _max), 5, _size, COL_LINE, 4);
}
/// @desc The left side: what just happened, then a scene or the list of actions. Returns the bottom.
function ui_draw_story(s, _x, _y, _w) {
	var u = global.ui;
	var _read = min(_w, 700);
	if (array_length(s.queue) > 0) {
		var _scene = wsc_scene(s);
		if (s.last_text != "" && _scene.name != "opening") {
			_y += ui_text(_x, _y, s.last_text, u.body, COL_DIM, _read) + 20;
			ui_wire(_x, _y, _x + _read, _y, COL_LINE);
			_y += 20;
		}
		_y += ui_scene_art(_x, _y, "scene_" + _scene.name, _scene.arg, _w, 360);
		_y += ui_text(_x, _y, _scene.title, u.big, COL_INK, _w) + 10;
		_y += ui_paragraphs(_x, _y, _scene.text, u.body, COL_INK, _read) + 10;
		for (var _i = 0; _i < array_length(_scene.choices); _i++) {
			var _c = _scene.choices[_i];
			var _h = max(ui_height(_c.label, u.body, _w - 330), ui_height(_c.hint, u.small, 270)) + 22;
			var _over = ui_hit(_x, _y, _w, _h, "choice", _c.index);
			ui_box(_x, _y, _w, _h, _over ? c_white : COL_INK, 8);
			ui_text(_x + 16, _y + 11, string(_i + 1), u.body, COL_PLUM);
			ui_text(_x + 40, _y + 11, _c.label, u.body, COL_DEEP, _w - 330);
			if (_c.hint != "") { ui_text(_x + _w - 16, _y + 14, _c.hint, u.small, COL_PLUM, 270, fa_right); }
			_y += _h + 8;
		}
		return _y;
	}

	if (s.last_id != "") { _y += ui_art(_x, _y, s.last_id, _w, 300); }
	_y += ui_text(_x, _y, global.wsc_days[wsc_weekday(s)] + " " + string_lower(global.wsc_phases[s.phase]), u.big, COL_INK, _w) + 8;
	var _lines = [];
	if (s.last_text != "") { array_push(_lines, s.last_text); }
	if (s.phase == 0 && wsc_weekday(s) == 0) { array_push(_lines, global.wsc_notes[floor((s.day - 1) / 7)]); }
	if (array_length(_lines) == 0) { array_push(_lines, "The day is yours."); }
	_y += ui_paragraphs(_x, _y, _lines, u.body, COL_INK, _read);
	for (var _i = 0; _i < array_length(s.news); _i++) {
		var _n = s.news[_i];
		if (_n.day == s.day || (_n.day == s.day - 1 && s.phase == 0)) { _y += ui_text(_x, _y, _n.text, u.body, COL_ROSE, _read) + 10; }
	}
	var _where = ui_where_is_she(s);
	if (_where != "") { _y += ui_text(_x, _y, _where, u.small, COL_DIM, _read) + 10; }

	// Actions, grouped by place, in two columns
	var _list = wsc_actions(s);
	var _cw = (_w - 16) / 2;
	var _left = _y;
	var _right = _y;
	for (var _p = 0; _p < array_length(global.wsc_place_ids); _p++) {
		var _place = global.wsc_place_ids[_p];
		var _n = 0;
		for (var _i = 0; _i < array_length(_list); _i++) { if (_list[_i].place == _place) { _n++; } }
		if (_n == 0) { continue; }
		var _use_left = _left <= _right;
		var _cx = _use_left ? _x : _x + _cw + 16;
		var _cy = _use_left ? _left : _right;
		ui_text(_cx, _cy + 6, global.wsc_places[$ _place], u.head, COL_INK);
		_cy += 42;
		for (var _i = 0; _i < array_length(_list); _i++) {
			if (_list[_i].place == _place) { _cy += ui_action(_cx, _cy, _cw, _list[_i]) + 6; }
		}
		if (_use_left) { _left = _cy + 6; } else { _right = _cy + 6; }
	}
	_y = max(_left, _right) + 10;
	ui_button(_x, _y, "Let the rest of the day go by", "skip", "", false);
	return _y + 46;
}
function ui_action(_x, _y, _w, _a) {
	var u = global.ui;
	var _can = _a.why == "";
	var _main = _can && _a.name == "love";
	var _over = _can && ui_hit(_x, _y, _w, 56, "act", _a.name);
	if (_can) { ui_box(_x, _y, _w, 56, _main ? (_over ? COL_INK : COL_HOT) : (_over ? COL_OVER : COL_LIFT), 8); }
	else { ui_frame(_x, _y, _w, 56, COL_LINE); }
	ui_text(_x + 14, _y + 7, _a.label, u.body, _main ? COL_DEEP : (_can ? COL_INK : COL_DIM));
	ui_text(_x + 14, _y + 31, _a.hint, u.small, _main ? COL_PLUM : COL_DIM);
	var _cost = _a.why;
	if (_can) {
		if (_a.money > 0) { _cost = "$" + string(_a.money); }
		if (_a.cost > 0) { _cost += ((_cost != "") ? ", " : "") + string(_a.cost) + " energy"; }
	}
	ui_text(_x + _w - 14, _y + 9, _cost, u.small, _main ? COL_PLUM : COL_DIM, 200, fa_right);
	return 56;
}
function ui_where_is_she(s) {
	if (s.gone != "") { return ""; }
	var _p = s.plan[s.phase];
	if (wsc_her_home(s)) { return s.her_name + " is at home."; }
	if (_p.place == "home") { return global.wsc_rivals[$ _p.r].name + " is here."; }
	if (_p.secret && !s.open) { return s.her_name + " is out. " + _p.said + ", she says."; }
	if (_p.secret) { return s.her_name + " is with " + global.wsc_rivals[$ _p.r].name + "."; }
	return s.her_name + " is at " + string_replace(_p.said, "The ", "the ") + ".";
}

// ----- The right-hand panel. Each returns its bottom. -----
function ui_panel_her(s, _x, _y, _w) {
	var u = global.ui;
	_y += ui_art(_x, _y, "portrait_her", _w, 260);
	_y += ui_text(_x, _y, s.her_name, u.head, COL_INK) + 2;
	var _line = "With you, three years.";
	if (s.gone == "alone") { _line = "Staying at her sister's."; }
	else if (s.gone != "") { _line = "Living with " + global.wsc_rivals[$ s.gone].name + "."; }
	else if (s.open) { _line = "With you, and not only with you."; }
	_y += ui_text(_x, _y, string(global.wsc_her_age) + ". " + _line, u.small, COL_DIM) + 10;
	_y += ui_bar(_x, _y, _w, "Closeness", s.bond, COL_ROSE);
	_y += ui_bar(_x, _y, _w, "Trust", s.trust, COL_ROSE);
	if (s.suspicion > 8) { _y += ui_bar(_x, _y, _w, "Wary", s.suspicion, COL_ROSE); }
	var _wants = "You are not sure what she is drawn to. Talk with her.";
	if (array_length(s.her.wants) > 0) {
		_wants = "Drawn to " + string_lower(global.wsc_traits[$ s.her.wants[0]].name);
		if (array_length(s.her.wants) > 1) { _wants += ", then " + string_lower(global.wsc_traits[$ s.her.wants[1]].name); }
		_wants += ".";
	}
	_y += ui_text(_x, _y + 4, _wants, u.small, COL_INK, _w) + 20;

	if (s.gone == "") {
		_y += ui_text(_x, _y, "What she says she is doing", u.head, COL_INK, _w) + 6;
		for (var _i = 0; _i < 3; _i++) {
			var _font = (_i == s.phase) ? u.bold : u.small;
			var _col = (_i < s.phase) ? COL_DIM : COL_INK;
			ui_text(_x, _y, global.wsc_phases[_i], _font, _col);
			ui_text(_x + _w, _y, s.plan[_i].said, _font, _col, 500, fa_right);
			_y += 28;
		}
		_y += 12;
	}
	_y += ui_text(_x, _y, "Her cycle", u.head, COL_INK) + 4;
	if (s.her.preg.known) { _y += ui_text(_x, _y, "She is pregnant.", u.small, COL_INK) + 14; }
	else if (!s.her.cycleKnown) { _y += ui_text(_x, _y, "You do not know the days yet. Talk with her more, or ask the clinic.", u.small, COL_INK, _w) + 14; }
	else {
		_y += ui_text(_x, _y, "The next two weeks. Bright days are fertile, and the last three are best.", u.small, COL_DIM, _w) + 8;
		var _cell = _w / 14;
		for (var _i = 0; _i < 14; _i++) {
			var _left = s.her.ov - (s.day + _i);
			var _on = _left >= 0 && _left <= 5;
			ui_box(_x + (_i * _cell), _y, _cell - 4, 24, _on ? COL_HOT : COL_LIFT);
			ui_text(_x + (_i * _cell) + ((_cell - 4) / 2), _y + 2, string(s.day + _i), u.small, _on ? COL_DEEP : COL_DIM, 100, fa_center);
		}
		_y += 34;
		if (s.her.ov - 5 > s.day + 13) { _y += ui_text(_x, _y, "Her next fertile days start on day " + string(s.her.ov - 5) + ".", u.small, COL_INK, _w); }
		_y += 8;
	}
	if (s.open) {
		_y += ui_text(_x, _y, "The arrangement", u.head, COL_INK) + 4;
		var _terms = "No rules.";
		if (s.terms == "careful") { _terms = "She is careful with them."; }
		if (s.terms == "window") { _terms = "Her fertile days are yours."; }
		if (s.yielded != "") { _terms += " You have told her that you want it to be " + global.wsc_rivals[$ s.yielded].name + "'s."; }
		_y += ui_text(_x, _y, _terms, u.small, COL_INK, _w) + 14;
	}
	_y += ui_text(_x, _y, "The next generation", u.head, COL_INK) + 10;
	return _y + ui_children(s, _x, _y, _w, false);
}
/// @desc The four women and their children. _all shows the truth, for the ending.
function ui_children(s, _x, _y, _w, _all) {
	var u = global.ui;
	var _step = _w / 4;
	for (var _i = 0; _i < 4; _i++) {
		var _is_her = _i == 0;
		var _woman = _is_her ? s.her : s.women[$ global.wsc_side_ids[_i - 1]];
		var _name = _is_her ? s.her_name : global.wsc_side[$ global.wsc_side_ids[_i - 1]].name;
		var _cx = _x + (_step * (_i + 0.5));
		var _p = _woman.preg;
		var _child = _p.by != "" && (_all || _p.known);
		var _sure = _child && (_all || !_is_her || _p.tested);
		var _mine = _sure && _p.by == "you";
		draw_set_colour(COL_ROSE);
		draw_circle(_cx, _y + 14, 13, !_is_her);
		ui_text(_cx, _y + 32, ui_fit(_name, u.small, _step - 6), u.small, COL_INK, 300, fa_center);
		ui_wire(_cx, _y + 56, _cx, _y + 68, _child ? COL_DIM : COL_LINE);
		ui_diamond(_cx, _y + 82, 13, _child ? (_mine ? COL_HOT : COL_ROSE) : COL_LINE, _sure);
		var _whose = "None";
		if (_mine) { _whose = "Yours"; }
		else if (_sure) { _whose = global.wsc_rivals[$ _p.by].name + "'s"; }
		else if (_child) { _whose = "Whose?"; }
		ui_text(_cx, _y + 100, _whose, u.small, _mine ? COL_HOT : COL_DIM, 300, fa_center);
	}
	return 124;
}
function ui_panel_rivals(s, _x, _y, _w) {
	var u = global.ui;
	_y += ui_text(_x, _y, "What you know, which may not be what is true.", u.small, COL_DIM, _w) + 14;
	for (var _i = 0; _i < array_length(global.wsc_rival_ids); _i++) {
		var _k = global.wsc_rival_ids[_i];
		var _r = global.wsc_rivals[$ _k];
		var _now = s.rivals[$ _k];
		_y += ui_art(_x, _y, "portrait_" + _k, _w, 200);
		_y += ui_text(_x, _y, _r.name, u.head, COL_INK);
		_y += ui_text(_x, _y, string(_r.age) + ". " + _r.job + ". Strong suit: " + string_lower(global.wsc_traits[$ _r.trait].name) + ".", u.small, COL_DIM, _w) + 6;
		_y += ui_text(_x, _y, _r.bio, u.small, COL_INK, _w) + 6;
		_y += ui_text(_x, _y, global.wsc_stages[_now.known] + ".", u.small, (_now.known > 0) ? COL_ROSE : COL_DIM, _w);
		if (_now.deter > 0) { _y += ui_text(_x, _y, "Out of the way for " + string(_now.deter) + ((_now.deter == 1) ? " day." : " days."), u.small, COL_HOT, _w); }
		_y += 12;
		ui_wire(_x, _y, _x + _w, _y, COL_LINE);
		_y += 14;
	}
	return _y;
}
function ui_panel_others(s, _x, _y, _w) {
	var u = global.ui;
	_y += ui_text(_x, _y, "Other ways a line can go on.", u.small, COL_DIM, _w) + 14;
	for (var _i = 0; _i < array_length(global.wsc_side_ids); _i++) {
		var _k = global.wsc_side_ids[_i];
		var _d = global.wsc_side[$ _k];
		var _now = s.women[$ _k];
		_y += ui_art(_x, _y, "portrait_" + _k, _w, 200);
		_y += ui_text(_x, _y, _d.name, u.head, COL_INK);
		_y += ui_text(_x, _y, string(_d.age) + ". " + wsc_say(s, _d.job) + ".", u.small, COL_DIM, _w) + 6;
		_y += ui_text(_x, _y, wsc_say(s, _d.bio), u.small, COL_INK, _w) + 8;
		_y += ui_bar(_x, _y, _w, "Closeness", _now.bond, COL_ROSE) + 2;
		var _line = "Likes " + string_lower(global.wsc_traits[$ wsc_at(wsc_likes_order(_d.weights), 0)].name) + ".";
		if (_now.preg.known) {
			_line = (_now.preg.by == "you") ? "Pregnant, and it is yours." : "Pregnant, by " + global.wsc_rivals[$ _now.preg.by].name + ".";
		} else if (_now.on) {
			_line += (_now.bond >= _d.try_at) ? " It could happen." : " She is being careful.";
		}
		_y += ui_text(_x, _y, _line, u.small, (_now.preg.known && _now.preg.by == "you") ? COL_HOT : COL_INK, _w) + 12;
		ui_wire(_x, _y, _x + _w, _y, COL_LINE);
		_y += 14;
	}
	return _y;
}
function ui_panel_you(s, _x, _y, _w) {
	var u = global.ui;
	_y += ui_text(_x, _y, s.name + " " + s.line, u.head, COL_INK, _w) + 2;
	_y += ui_text(_x, _y, string(global.wsc_you_age) + ". The last of them, so far.", u.small, COL_DIM, _w) + 10;
	for (var _i = 0; _i < array_length(global.wsc_trait_ids); _i++) {
		var _t = global.wsc_trait_ids[_i];
		_y += ui_bar(_x, _y, _w, global.wsc_traits[$ _t].name, s.you[$ _t], COL_HOT);
	}
	_y += ui_bar(_x, _y, _w, "Watching", s.taste, COL_HOT);
	_y += ui_text(_x, _y + 4, "Watching is your taste for being the one who sees. It opens choices that other men do not get.", u.small, COL_DIM, _w) + 14;
	var _v = wsc_virility(s);
	var _line = "Fertility tonight: " + ((_v < 0.5) ? "poor" : ((_v < 0.7) ? "fair" : ((_v < 0.9) ? "good" : "very good"))) + ".";
	if (s.vitamins > 0) { _line += " Supplements for " + string(s.vitamins) + " more days."; }
	if (s.boost > 0) { _line += " What you saw is still in your blood, and it helps."; }
	_y += ui_text(_x, _y, _line, u.small, COL_INK, _w) + 20;
	_y += ui_text(_x, _y, "Journal", u.head, COL_INK) + 6;
	var _day = -1;
	var _oldest = max(0, array_length(s.log) - 40);
	for (var _i = array_length(s.log) - 1; _i >= _oldest; _i--) {
		var _l = s.log[_i];
		if (_l.day != _day) {
			_day = _l.day;
			_y += ui_text(_x, _y + 4, "Day " + string(_day), u.bold, COL_INK) + 8;
		}
		_y += ui_text(_x, _y, _l.text, u.small, COL_DIM, _w) + 8;
	}
	return _y;
}

// ----- The end -----
function ui_draw_ending() {
	var u = global.ui;
	var s = u.s;
	var _e = s.ending;
	var _y = 50 - u.scroll;
	_y += ui_art(90, _y, "ending_" + _e.name, 1186, 380);
	_y += ui_text(90, _y, "After " + string(s.days) + " days", u.small, COL_DIM) + 4;
	_y += ui_text(90, _y, _e.title, u.big, COL_INK) + 16;
	var _left = _y + ui_paragraphs(90, _y, _e.text, u.body, COL_INK, 600) + 14;

	// Everyone's tally, most children first
	var _x = 790;
	var _right = _y;
	for (var _n = 4; _n >= 0; _n--) {
		for (var _i = -1; _i < array_length(global.wsc_rival_ids); _i++) {
			var _k = (_i < 0) ? "you" : global.wsc_rival_ids[_i];
			if (_e.tally[$ _k] != _n) { continue; }
			ui_wire(_x, _right, _x + 486, _right, COL_LINE);
			ui_text(_x, _right + 11, (_i < 0) ? ui_fit(s.name, u.bold, 150) : global.wsc_rivals[$ _k].name, u.bold, COL_INK);
			for (var _j = 0; _j < _n; _j++) { ui_diamond(_x + 170 + (_j * 28), _right + 23, 10, (_i < 0) ? COL_HOT : COL_ROSE, true); }
			ui_text(_x + 486, _right + 12, (_n == 0) ? "no children" : ((_n == 1) ? "one child" : string(_n) + " children"), u.small, COL_DIM, 300, fa_right);
			_right += 46;
		}
	}
	_right += 16;
	_right += ui_children(s, _x, _right, 486, true) + 16;
	var _wants = wsc_wants_order(s);
	_right += ui_text(_x, _right, "She was drawn to " + string_lower(global.wsc_traits[$ _wants[0]].name) + ", then " + string_lower(global.wsc_traits[$ _wants[1]].name) + ". Next time she may not be.", u.small, COL_DIM, 486);
	var _w = ui_button(90, _left, "Play again", "new", "", true);
	ui_button(102 + _w, _left, "Menu", "menu", "", false);
	u.scroll_max = max(0, max(_left + 46, _right) + u.scroll + 40 - UI_H);
	ui_scrollbar(UI_W - 8, 0, u.scroll, u.scroll_max);
}
