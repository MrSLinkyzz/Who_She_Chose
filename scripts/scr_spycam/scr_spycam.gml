// The spycam from the store. Once it is set up, every time she sleeps with a rival it keeps a
// recording: at his place, or at hers. The Spycam app on the phone plays them.
//
// s.phone.cam holds { clips, seen }. clips: [{ r, shot, day, phase, at, watched }]
//   shot: a name from global.wsc_cam_ids, which is also the order of the frames in spr_spycam
//   at: "his", "hers" or "home"    seen: how often each shot has been recorded

#macro WSC_CAM_MAX 24
// How often a secret meeting is at her flat, while she still lives there
#macro WSC_AT_HERS 0.35

global.wsc_cam_ids = [
	"dorian_his_1", "dorian_his_2", "dorian_hers",
	"victor_his_1", "victor_his_2", "victor_hers",
	"eli_his_1", "eli_his_2", "eli_hers",
	"jonah_his_1", "jonah_his_2", "jonah_hers"
];
// What the recording shows. The camera stays polite about it.
global.wsc_cam_shots = {
	dorian_his_1: "She pulls him away from the window by his vest, and he goes where she takes him. The lamp is the last thing either of them remembers.",
	dorian_his_2: "He carries her in from the stairs because she dared him to. She is still laughing when the door swings shut.",
	dorian_hers: "He looks far too big for her bed. She climbs in beside him anyway, and he is very careful with her, until she tells him not to be.",
	victor_his_1: "He stands behind her in front of all that glass and kisses her neck. She leans back into him before he reaches for the switch.",
	victor_his_2: "Her shoes are somewhere on his stairs. In the bedroom the light stays on, and neither of them is in any hurry.",
	victor_hers: "His jacket is folded over her chair. It is the last tidy thing in the room.",
	eli_his_1: "A record is playing and the window is open. The record ends, and nobody gets up to turn it over.",
	eli_his_2: "They come up the outside stairs with their shoes in their hands. The door does not quite close behind them.",
	eli_hers: "They were going to listen to one song on her sofa. The song finished a long time ago.",
	jonah_his_1: "She takes his face in both hands in the cottage kitchen. The kettle goes on screaming behind them.",
	jonah_his_2: "One low lamp, and two people being very gentle with each other.",
	jonah_hers: "He came round with a book. It is face down on the floor now, and she has pulled the blanket over them both."
};
// What they write when he is coming to her flat
global.wsc_her_texts_hers = [
	["Your place tonight?", ">Mine. Come up the back stairs."],
	[">Come to mine. I've changed the sheets.", "For me?", ">Don't make it weird. Just come."],
	["I'll be at yours by eight.", ">Make it seven."]
];

function wsc_new_cam() { return { clips: [], seen: {} }; }
function wsc_has_cam(s) { return wsc_owned(s, "spycam") > 0; }

/// @desc Where a secret meeting takes place: "his", "hers" or "home".
function wsc_meet_at(_p) {
	if (_p.place == "hers" || _p.place == "home") { return _p.place; }
	return (_p[$ "at_hers"] ?? false) ? "hers" : "his";
}
function wsc_cam_place(s, _clip) {
	if (_clip.at == "home") { return "Your home"; }
	if (_clip.at == "hers") { return s.her_name + "'s flat"; }
	return string_replace(global.wsc_rivals[$ _clip.r].his, "the ", "The ");
}
/// @desc Called when she sleeps with a rival.
function wsc_cam_record(s, _p) {
	if (!wsc_has_cam(s)) { return; }
	var _cam = s.phone.cam;
	var _at = wsc_meet_at(_p);
	var _shot = _p.r + "_hers";
	if (_at == "his") {
		// The two at his place take turns
		var _one = _p.r + "_his_1";
		var _two = _p.r + "_his_2";
		_shot = ((_cam.seen[$ _one] ?? 0) <= (_cam.seen[$ _two] ?? 0)) ? _one : _two;
	}
	_cam.seen[$ _shot] = (_cam.seen[$ _shot] ?? 0) + 1;
	array_push(_cam.clips, { r: _p.r, shot: _shot, day: s.day, phase: s.phase, at: _at, watched: false });
	while (array_length(_cam.clips) > WSC_CAM_MAX) { array_delete(_cam.clips, 0, 1); }
}
function wsc_cam_unseen(s) {
	if (!wsc_has_cam(s)) { return 0; }
	var _n = 0;
	for (var _i = 0; _i < array_length(s.phone.cam.clips); _i++) { if (!s.phone.cam.clips[_i].watched) { _n += 1; } }
	return _n;
}
/// @desc You watch a recording. The first time, it tells you something, and does something to you.
function wsc_cam_watch(s, _index) {
	var _clip = s.phone.cam.clips[_index];
	if (_clip.watched) { return; }
	_clip.watched = true;
	s.rivals[$ _clip.r].known = 3;
	wsc_fx(s, { taste: 3 });
	if (_clip.day >= s.day - 1) { s.boost = max(s.boost, 1); }
}
function wsc_cam_text(s, _clip) { return wsc_say(s, global.wsc_cam_shots[$ _clip.shot], _clip.r); }
