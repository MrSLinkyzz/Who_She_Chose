// Building blocks for the interface: panels, buttons, icons, text and meters.
// Shapes are white sprites tinted while drawing, so their edges stay smooth at any window size.

// The order of the frames in spr_icon and spr_face.
global.ui_icons = ["heart", "swords", "users", "user", "book-open", "zap", "coins", "settings", "sun", "sunset", "moon", "eye", "baby", "play", "plus", "log-out", "arrow-left", "chevron-right", "check", "x", "briefcase", "dumbbell", "beer", "coffee", "shopping-basket", "hammer", "house", "footprints", "message-circle", "utensils", "wine", "bed", "smartphone", "mail", "hand-heart", "trending-up", "music", "gift", "shirt", "stethoscope", "test-tube", "hourglass", "door-open", "calendar", "lock", "sparkles", "crown", "fast-forward", "volume-2", "maximize", "pause", "dna", "messages-square", "venetian-mask", "file-warning", "save", "folder-open", "trash-2", "key", "gem", "cctv"];
global.ui_faces = ["her", "dorian", "victor", "eli", "jonah", "tess", "noor", "ines", "you"];
#macro COL_BG make_colour_rgb(59, 10, 30)
#macro COL_DEEP make_colour_rgb(41, 5, 15)
#macro COL_LIFT make_colour_rgb(92, 24, 51)
#macro COL_OVER make_colour_rgb(122, 38, 70)
#macro COL_INK make_colour_rgb(255, 230, 222)
#macro COL_DIM make_colour_rgb(221, 169, 172)
#macro COL_LINE make_colour_rgb(124, 48, 73)
#macro COL_HOT make_colour_rgb(217, 242, 75)
#macro COL_HOT_LOW make_colour_rgb(150, 172, 36)
#macro COL_ROSE make_colour_rgb(255, 143, 134)
#macro COL_PLUM make_colour_rgb(122, 47, 72)
#macro COL_GOLD make_colour_rgb(255, 211, 107)

// ----- Shapes -----
/// @desc A sprite cut into nine, so that its corners keep their shape.
function ui_nine(_sprite, _cut, _x, _y, _w, _h, _r, _colour, _alpha) {
	var _size = sprite_get_width(_sprite);
	var _mid = _size - (_cut * 2);
	var _corner = min(_r, _w / 2, _h / 2);
	var _k = _corner / _cut;
	var _kx = (_w - (_corner * 2)) / _mid;
	var _ky = (_h - (_corner * 2)) / _mid;
	var _x2 = _x + _corner;
	var _x3 = _x + _w - _corner;
	var _y2 = _y + _corner;
	var _y3 = _y + _h - _corner;
	var _far = _cut + _mid;
	draw_sprite_part_ext(_sprite, 0, 0, 0, _cut, _cut, _x, _y, _k, _k, _colour, _alpha);
	draw_sprite_part_ext(_sprite, 0, _far, 0, _cut, _cut, _x3, _y, _k, _k, _colour, _alpha);
	draw_sprite_part_ext(_sprite, 0, 0, _far, _cut, _cut, _x, _y3, _k, _k, _colour, _alpha);
	draw_sprite_part_ext(_sprite, 0, _far, _far, _cut, _cut, _x3, _y3, _k, _k, _colour, _alpha);
	if (_kx > 0) {
		draw_sprite_part_ext(_sprite, 0, _cut, 0, _mid, _cut, _x2, _y, _kx, _k, _colour, _alpha);
		draw_sprite_part_ext(_sprite, 0, _cut, _far, _mid, _cut, _x2, _y3, _kx, _k, _colour, _alpha);
	}
	if (_ky > 0) {
		draw_sprite_part_ext(_sprite, 0, 0, _cut, _cut, _mid, _x, _y2, _k, _ky, _colour, _alpha);
		draw_sprite_part_ext(_sprite, 0, _far, _cut, _cut, _mid, _x3, _y2, _k, _ky, _colour, _alpha);
	}
	if (_kx > 0 && _ky > 0) { draw_sprite_part_ext(_sprite, 0, _cut, _cut, _mid, _mid, _x2, _y2, _kx, _ky, _colour, _alpha); }
}
function ui_panel(_x, _y, _w, _h, _colour, _alpha = 1, _r = 18) {
	ui_nine(spr_round, 32, _x, _y, _w, _h, _r, _colour, _alpha);
}
/// @desc A panel that floats: soft shadow, thin bright rim, solid face.
function ui_card(_x, _y, _w, _h, _colour = COL_BG, _alpha = 1, _r = 22) {
	ui_nine(spr_shadow, 64, _x - 26, _y - 18, _w + 52, _h + 52, 52, c_white, 0.75 * _alpha);
	ui_panel(_x - 2, _y - 2, _w + 4, _h + 4, COL_LINE, _alpha, _r + 2);
	ui_panel(_x, _y, _w, _h, _colour, _alpha, _r);
}
function ui_disc(_x, _y, _r, _colour, _alpha = 1) {
	draw_sprite_stretched_ext(spr_disc, 0, _x - _r, _y - _r, _r * 2, _r * 2, _colour, _alpha);
}
function ui_dim(_alpha) {
	draw_set_alpha(_alpha);
	draw_set_colour(COL_DEEP);
	draw_rectangle(-4, -4, UI_W + 4, UI_H + 4, false);
	draw_set_alpha(1);
}
/// @desc An icon, centred on the point.
function ui_icon(_name, _x, _y, _size, _colour = COL_INK, _alpha = 1) {
	draw_sprite_stretched_ext(spr_icon, array_get_index(global.ui_icons, _name), _x - (_size / 2), _y - (_size / 2), _size, _size, _colour, _alpha);
}
/// @desc Optional art made for the game, or -1 if the project has no sprite with this name.
function ui_find_art(_name) {
	var _sprite = asset_get_index("art_" + _name);
	return sprite_exists(_sprite) ? _sprite : -1;
}
/// @desc A round portrait, centred. art_portrait_<name> replaces the drawn one when it exists.
function ui_face(_name, _x, _y, _size, _alpha = 1) {
	var _art = ui_find_art("portrait_" + _name);
	if (_art != -1) { ui_draw_art(_art, _x - (_size / 2), _y - (_size / 2), _size, _size, _alpha); }
	else { draw_sprite_stretched_ext(spr_face, array_get_index(global.ui_faces, _name), _x - (_size / 2), _y - (_size / 2), _size, _size, c_white, _alpha); }
}
/// @desc Draws a picture as large as fits, centred in the space. Several frames play as an animation.
function ui_draw_art(_sprite, _x, _y, _w, _h, _alpha = 1) {
	var _k = min(_w / sprite_get_width(_sprite), _h / sprite_get_height(_sprite));
	var _aw = sprite_get_width(_sprite) * _k;
	var _ah = sprite_get_height(_sprite) * _k;
	var _frame = floor(current_time / 100) % sprite_get_number(_sprite);
	draw_sprite_stretched_ext(_sprite, _frame, _x + ((_w - _aw) / 2), _y + ((_h - _ah) / 2), _aw, _ah, c_white, _alpha);
}

// ----- Text. Fonts are twice the drawn size, so they stay sharp in a big window. -----
/// @desc Distance between lines, in font units.
function ui_line(_font) {
	var u = global.ui;
	if (_font == u.logo) { return 150; }
	if (_font == u.big) { return 96; }
	if (_font == u.head) { return 58; }
	if (_font == u.small) { return 44; }
	if (_font == u.story) { return 62; }
	return 54;
}
function ui_width(_text, _font) {
	draw_set_font(_font);
	return string_width(_text) / 2;
}
function ui_height(_text, _font, _width) {
	draw_set_font(_font);
	return string_height_ext(_text, ui_line(_font), _width * 2) / 2;
}
/// @desc Text that wraps. Returns the height it used.
function ui_text(_x, _y, _text, _font, _colour, _width = 2000, _align = fa_left, _alpha = 1) {
	draw_set_font(_font);
	draw_set_halign(_align);
	draw_set_valign(fa_top);
	draw_set_colour(_colour);
	draw_set_alpha(_alpha);
	draw_text_ext_transformed(_x, _y, _text, ui_line(_font), _width * 2, 0.5, 0.5, 0);
	draw_set_alpha(1);
	draw_set_halign(fa_left);
	return ui_height(_text, _font, _width);
}
/// @desc One line, centred on _y, and shortened if it is wider than _max.
function ui_label(_x, _y, _text, _font, _colour, _align = fa_left, _max = 2000, _alpha = 1) {
	var _t = ui_fit(_text, _font, _max);
	draw_set_font(_font);
	draw_set_halign(_align);
	draw_set_valign(fa_middle);
	draw_set_colour(_colour);
	draw_set_alpha(_alpha);
	draw_text_transformed(_x, _y, _t, 0.5, 0.5, 0);
	draw_set_alpha(1);
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);
	return ui_width(_t, _font);
}
function ui_fit(_text, _font, _width) {
	if (ui_width(_text, _font) <= _width) { return _text; }
	var _n = string_length(_text);
	while (_n > 1 && ui_width(string_copy(_text, 1, _n) + "...", _font) > _width) { _n--; }
	return string_copy(_text, 1, _n) + "...";
}
/// @desc Puts in the line breaks, so that text can be typed out without words jumping.
function ui_wrap(_text, _font, _width) {
	var _out = "";
	var _row = "";
	var _words = string_split(_text, " ");
	for (var _i = 0; _i < array_length(_words); _i++) {
		var _try = (_row == "") ? _words[_i] : _row + " " + _words[_i];
		if (_row != "" && ui_width(_try, _font) > _width) {
			_out += _row + "\n";
			_row = _words[_i];
		} else {
			_row = _try;
		}
	}
	return _out + _row;
}

// ----- Clicking -----
/// @desc Makes an area clickable. Returns 0, 1 while the mouse is over it, or 2 while it is held down.
function ui_hit(_x, _y, _w, _h, _kind, _arg = "") {
	var u = global.ui;
	if (u.tier != u.top || !point_in_rectangle(u.mx, u.my, _x, _y, _x + _w, _y + _h)) { return 0; }
	// An open place menu covers whatever is under it
	if (!u.in_sheet && u.sheet != "" && u.screen == "game" && u.tier == 0) {
		if (point_in_rectangle(u.mx, u.my, u.sheet_box.left, u.sheet_box.top, UI_W, u.sheet_box.bottom)) { return 0; }
	}
	u.over_button = true;
	var _key = _kind + ":" + string(_arg);
	if (mouse_check_button_pressed(mb_left)) { u.press = _key; }
	if (mouse_check_button_released(mb_left) && u.press == _key) {
		u.press = "";
		u.click_kind = _kind;
		u.click_arg = _arg;
	}
	return (mouse_check_button(mb_left) && u.press == _key) ? 2 : 1;
}
/// @desc A solid button that sinks when pressed. _look: "main", "plain" or "dark".
function ui_button(_x, _y, _w, _h, _label, _icon, _kind, _arg = "", _look = "plain") {
	var u = global.ui;
	var _state = ui_hit(_x, _y, _w, _h, _kind, _arg);
	var _face = COL_LIFT;
	var _low = COL_DEEP;
	var _ink = COL_INK;
	if (_look == "main") { _face = COL_HOT; _low = COL_HOT_LOW; _ink = COL_DEEP; }
	if (_look == "dark") { _face = COL_DEEP; _low = make_colour_rgb(20, 0, 8); }
	if (_state > 0) { _face = (_look == "main") ? make_colour_rgb(236, 255, 122) : COL_OVER; }
	var _drop = (_state == 2) ? 4 : 0;
	ui_panel(_x, _y + 5, _w, _h, _low, 1, 14);
	ui_panel(_x, _y + _drop, _w, _h, _face, 1, 14);
	var _cy = _y + _drop + (_h / 2);
	if (_label == "") { ui_icon(_icon, _x + (_w / 2), _cy, min(_w, _h) * 0.5, _ink); return; }
	var _room = _w - 32 - ((_icon != "") ? 34 : 0);
	var _lw = min(ui_width(_label, u.bold), _room);
	var _lx = _x + ((_w - _lw) / 2) + ((_icon != "") ? 17 : 0);
	if (_icon != "") { ui_icon(_icon, _lx - 21, _cy, 24, _ink); }
	ui_label(_lx, _cy, _label, u.bold, _ink, fa_left, _room);
}
/// @desc A small rounded tag. Returns its width.
function ui_chip(_x, _y, _text, _icon, _face, _ink, _alpha = 1) {
	var u = global.ui;
	var _w = ui_width(_text, u.small) + 22 + ((_icon != "") ? 22 : 0);
	ui_panel(_x, _y, _w, 28, _face, _alpha, 14);
	if (_icon != "") { ui_icon(_icon, _x + 20, _y + 14, 16, _ink, _alpha); }
	ui_label(_x + _w - 11, _y + 14, _text, u.small, _ink, fa_right, 400, _alpha);
	return _w;
}
function ui_meter(_x, _y, _w, _h, _value, _colour) {
	ui_panel(_x, _y, _w, _h, COL_LIFT, 1, _h / 2);
	if (_value > 0) { ui_panel(_x, _y, max(_h, _w * min(_value, 100) / 100), _h, _colour, 1, _h / 2); }
}
/// @desc Icon, name, number and meter. Returns the height it used.
function ui_stat(_x, _y, _w, _icon, _label, _value, _colour) {
	var u = global.ui;
	ui_icon(_icon, _x + 13, _y + 15, 26, _colour);
	ui_label(_x + 38, _y + 9, _label, u.small, COL_INK);
	ui_label(_x + _w, _y + 9, string(round(_value)), u.small, COL_INK, fa_right);
	ui_meter(_x + 38, _y + 22, _w - 38, 10, _value, _colour);
	return 46;
}
