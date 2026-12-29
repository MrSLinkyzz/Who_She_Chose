// Permanent upgrades, bought with Gene Points in the main menu. They are kept in a file of their
// own, so they carry over to every new game and no save can undo them.
//
// To add an upgrade, add an entry to wsc_upgrades and its name to wsc_upgrade_ids.
//   costs: the price of each level, in Gene Points
//   steps: what each level is called, starting with the one everybody has from the start
//   next: what each level is called in full, when it is for sale
// Any unlocked level can be picked for a new game.
// Nothing gives Gene Points yet. To give some, add to global.ui.mine.points and call
// wsc_save_upgrades(global.ui.mine).

#macro WSC_UPGRADE_FILE "who_she_chose_upgrades.json"
#macro WSC_SIZE_MIN 3
#macro WSC_SIZE_MAX 8
#macro WSC_BORN_STEP 10

global.wsc_upgrade_ids = ["body", "charm", "status", "care", "watching", "inches"];
global.wsc_upgrades = {
	body: wsc_trait_upgrade("Body", "Strength, and fertility"),
	charm: wsc_trait_upgrade("Charm", "Wit and good company"),
	status: wsc_trait_upgrade("Status", "Money and a future"),
	care: wsc_trait_upgrade("Care", "Noticing, and acting on it"),
	watching: wsc_trait_upgrade("Watching", "Opens the watching choices sooner"),
	inches: {
		name: "Penis size",
		note: "She wants you more often after your first time",
		costs: [10, 20, 30, 40, 50],
		steps: ["3 in", "4 in", "5 in", "6 in", "7 in", "8 in"],
		next: ["4 inches", "5 inches", "6 inches", "7 inches", "8 inches"]
	}
};
/// @desc An upgrade that raises what a trait, or Watching, starts at.
function wsc_trait_upgrade(_name, _note) {
	var _out = { name: _name, note: _note, costs: [10, 20, 30, 40, 50], steps: ["+0"], next: [] };
	for (var _i = 1; _i <= 5; _i++) {
		array_push(_out.steps, "+" + string(_i * WSC_BORN_STEP));
		array_push(_out.next, _name + " +" + string(_i * WSC_BORN_STEP));
	}
	return _out;
}

/// @desc What the player has: { v, points, owned }. Anything missing or broken counts as nothing.
function wsc_load_upgrades() {
	var _out = { v: 1, points: 0, owned: {} };
	var _data = wsc_read(WSC_UPGRADE_FILE);
	var _old = undefined;
	if (is_struct(_data)) {
		if (struct_exists(_data, "points") && is_numeric(_data.points)) { _out.points = max(0, floor(_data.points)); }
		if (struct_exists(_data, "owned") && is_struct(_data.owned)) { _old = _data.owned; }
	}
	for (var _i = 0; _i < array_length(global.wsc_upgrade_ids); _i++) {
		var _k = global.wsc_upgrade_ids[_i];
		var _level = 0;
		if (is_struct(_old) && struct_exists(_old, _k) && is_numeric(_old[$ _k])) { _level = floor(_old[$ _k]); }
		_out.owned[$ _k] = clamp(_level, 0, array_length(global.wsc_upgrades[$ _k].costs));
	}
	return _out;
}
function wsc_save_upgrades(_mine) { return wsc_write(WSC_UPGRADE_FILE, _mine); }

/// @desc The price of the next level, or -1 if there is none left.
function wsc_upgrade_cost(_mine, _name) {
	var _costs = global.wsc_upgrades[$ _name].costs;
	var _level = _mine.owned[$ _name];
	return (_level < array_length(_costs)) ? _costs[_level] : -1;
}
/// @desc Buys the next level and saves it. Returns whether it worked. If not, nothing is spent.
function wsc_buy_upgrade(_mine, _name) {
	var _cost = wsc_upgrade_cost(_mine, _name);
	if (_cost < 0 || _mine.points < _cost) { return false; }
	_mine.points -= _cost;
	_mine.owned[$ _name] += 1;
	if (wsc_save_upgrades(_mine)) { return true; }
	_mine.points += _cost;
	_mine.owned[$ _name] -= 1;
	return false;
}
// ----- What the upgrades do -----
/// @desc The levels to use for a new game: what was picked, but never more than is unlocked.
function wsc_allowed_picks(_mine, _picks) {
	var _out = {};
	for (var _i = 0; _i < array_length(global.wsc_upgrade_ids); _i++) {
		var _k = global.wsc_upgrade_ids[_i];
		_out[$ _k] = clamp(_picks[$ _k], 0, _mine.owned[$ _k]);
	}
	return _out;
}
/// @desc The traits you start with, and Watching (which the engine calls taste), for wsc_new_game.
function wsc_born(_picks) {
	var _out = {};
	for (var _i = 0; _i < array_length(global.wsc_trait_ids); _i++) {
		var _k = global.wsc_trait_ids[_i];
		_out[$ _k] = _picks[$ _k] * WSC_BORN_STEP;
	}
	_out.taste = _picks[$ "watching"] * WSC_BORN_STEP;
	return _out;
}
/// @desc How much likelier she is to want you, 0 to 0.2. It only counts after the first time.
function wsc_size_bonus(s) {
	return (s.lastLove > 0) ? (s.inches - WSC_SIZE_MIN) * 0.04 : 0;
}
