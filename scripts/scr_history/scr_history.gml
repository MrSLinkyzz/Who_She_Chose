// What she and the other women have done, counted as the game is played. The two gadgets from
// the store read it: the history reader, and the pregnancy scanner. Each works for one woman.
//
// Everybody has a "past": { kiss, hand, oral, sex, anal, inside, first, first_day }
//   sex counts vaginal sex, and inside is how often he finished inside her.
//   first: who took her virginity. "" while she is a virgin, "you", a rival, or a few words about
//     somebody from before the game. first_day is 0 if it was before.

global.wsc_girl_ids = ["her", "tess", "noor", "ines"];
// The rows that the reader shows
global.wsc_past_rows = [
	{ key: "kiss", name: "Kissed" },
	{ key: "hand", name: "Handjobs" },
	{ key: "oral", name: "Blowjobs" },
	{ key: "sex", name: "Had sex" },
	{ key: "anal", name: "Had anal" },
	{ key: "inside", name: "Vaginal creampies" }
];
// Before the game: how likely she is to be a virgin still, who it was if not, and from-to for each count
global.wsc_past_start = {
	her: { virgin: 0.5, firsts: ["her ex", "a boyfriend at college"], kiss: [60, 180], hand: [4, 20], oral: [3, 18], sex: [15, 70], anal: [0, 2], inside: [0, 6] },
	tess: { virgin: 0, firsts: ["her ex-husband", "a man at college"], kiss: [500, 1400], hand: [30, 90], oral: [40, 120], sex: [350, 900], anal: [3, 20], inside: [120, 300] },
	noor: { virgin: 0, firsts: ["a touring drummer", "a fellow chef"], kiss: [250, 700], hand: [25, 80], oral: [30, 110], sex: [120, 380], anal: [2, 25], inside: [5, 40] },
	ines: { virgin: 0, firsts: ["her ex-husband", "a man at law school"], kiss: [200, 600], hand: [10, 40], oral: [12, 50], sex: [140, 420], anal: [0, 4], inside: [30, 120] }
};

function wsc_girl(s, _who) { return (_who == "her") ? s.her : s.women[$ _who]; }

function wsc_new_past(s, _who) {
	var _d = global.wsc_past_start[$ _who];
	var _p = { kiss: 0, hand: 0, oral: 0, sex: 0, anal: 0, inside: 0, first: "", first_day: 0 };
	if (wsc_rnd(s) < _d.virgin) {
		// She has kissed people, and now and then a little more
		_p.kiss = wsc_between(s, 5, 40);
		_p.hand = wsc_between(s, 0, 3);
		_p.oral = wsc_between(s, 0, 2);
		return _p;
	}
	for (var _i = 0; _i < array_length(global.wsc_past_rows); _i++) {
		var _k = global.wsc_past_rows[_i].key;
		_p[$ _k] = wsc_between(s, _d[$ _k][0], _d[$ _k][1]);
	}
	_p.first = wsc_pick(s, _d.firsts);
	return _p;
}
/// @desc Gives everybody a past. A game from before there were any gets a likely one.
function wsc_add_pasts(s) {
	for (var _i = 0; _i < array_length(global.wsc_girl_ids); _i++) {
		var _who = global.wsc_girl_ids[_i];
		var w = wsc_girl(s, _who);
		if (struct_exists(w, "past")) { continue; }
		w.past = wsc_new_past(s, _who);
		// What she must have done already in this game
		var _by = w.preg.by;
		if (_by == "" && _who == "her") {
			var _top = wsc_top_rival(s);
			if (s.lastLove > 0 && s.stage > 0) { _by = "you"; }
			else if (s.rivals[$ _top].heat >= 65) { _by = _top; }
		}
		if (_by == "" && _who != "her" && w.on) { _by = "you"; }
		if (_by != "") { wsc_past_sex(s, w, _by, w.preg.by != ""); }
	}
}

// ----- Counting -----
function wsc_past_kiss(s, w) { w.past.kiss += wsc_between(s, 1, 3); }
/// @desc A kiss that goes further, but not all the way.
function wsc_past_fool(s, w, _chance) {
	wsc_past_kiss(s, w);
	if (wsc_rnd(s) < _chance) { w.past.hand += 1; }
	if (wsc_rnd(s) < _chance * 0.7) { w.past.oral += 1; }
}
function wsc_past_sex(s, w, _by, _inside) {
	var p = w.past;
	wsc_past_fool(s, w, 0.45);
	if (p.first == "") {
		p.first = _by;
		p.first_day = s.day;
	}
	// Not the first few times
	else if (p.sex >= 4 && wsc_rnd(s) < 0.12) { p.anal += 1; }
	p.sex += 1;
	if (_inside) { p.inside += 1; }
}

// ----- What the gadgets say -----
function wsc_has_reader(s, _who) { return wsc_owned(s, "reader_" + _who) > 0; }
function wsc_has_scanner(s, _who) { return wsc_owned(s, "scanner_" + _who) > 0; }
function wsc_past_name(_by) {
	if (_by == "you") { return "you"; }
	return struct_exists(global.wsc_rivals, _by) ? global.wsc_rivals[$ _by].name : _by;
}
/// @desc Who took her virginity, and when.
function wsc_past_first(p) {
	if (p.first == "") { return "Nobody has taken it"; }
	return "Taken by " + wsc_past_name(p.first) + ((p.first_day > 0) ? ", day " + string(p.first_day) : "");
}
/// @desc How far along she is, in words.
function wsc_scan_age(s, _preg) {
	var _days = max(0, s.day - _preg.day);
	if (_days < 7) { return (_days == 0) ? "Since today" : string(_days) + ((_days == 1) ? " day along" : " days along"); }
	var _weeks = floor(_days / 7);
	return string(_weeks) + ((_weeks == 1) ? " week" : " weeks") + " along (" + string(_days) + " days)";
}
