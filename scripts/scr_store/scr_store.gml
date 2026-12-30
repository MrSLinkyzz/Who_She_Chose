// Limpopo, the shop in your phone. "Everything, eventually."
//
// To put something on sale, call wsc_add_item at the end of this file:
//
//   wsc_add_item("mug", "home", "A very large mug", "It holds a whole pot", 12, "coffee", {
//       once: true,
//       run: function(s) { wsc_fx(s, { energy: 5 }); return "The mug has come. It is larger than the photograph."; }
//   });
//
//   wsc_add_item(key, category, name, note, price, icon, options)
//   category: a key from global.wsc_store_categories.  icon: a name from global.ui_icons
//   options: once (can only be bought one time), days (until it arrives, 1 unless you say otherwise),
//            cond (when it is on sale), who (whom it is for, if it is for one person),
//            run(s, item) (what it does when it arrives; returns the text to show, or "")
// wsc_owned(s, key) says how many of something the player has, for use anywhere else in the game.

global.wsc_store_items = [];
global.wsc_store_categories = [
	{ key: "all", name: "All" },
	{ key: "gifts", name: "Gifts" },
	{ key: "home", name: "Home" },
	{ key: "clothes", name: "Clothes" },
	{ key: "health", name: "Health" },
	{ key: "tech", name: "Tech" }
];

function wsc_add_item(_id, _category, _name, _note, _price, _icon, _options = {}) {
	array_push(global.wsc_store_items, {
		key: _id, category: _category, name: _name, note: _note, price: _price, icon: _icon,
		once: _options[$ "once"] ?? false, days: _options[$ "days"] ?? 1, who: _options[$ "who"] ?? "",
		cond: _options[$ "cond"] ?? wsc_item_always, run: _options[$ "run"] ?? wsc_item_nothing
	});
}
function wsc_item_always(s) { return true; }
function wsc_item_nothing(s, _item) { return ""; }

// ----- What is on sale -----
// It opens her chats with the rivals in Messages. The rules are under "Her own texts" in scr_phone
wsc_add_item("interceptor", "tech", "Text interceptor", "Read her private texts", 120, "eye", {
	once: true,
	run: function(s) { return wsc_say(s, "The interceptor has come. It is the size of a stamp. {her}'s texts with the rivals are in your Messages now, under Hers."); }
});
// The two gadgets, one of each for every woman. What they show is in scr_history
function wsc_reader_here(s, _item) {
	return "The history reader has come, and it is set to " + wsc_person_name(s, _item.who) + ". What it shows is under Records, next to the journal.";
}
function wsc_scanner_here(s, _item) {
	return "The baby scanner has come, and it is set to " + wsc_person_name(s, _item.who) + ". What it shows is under Records, next to the journal.";
}
wsc_add_item("reader_her", "tech", "History reader: {her}", "Her sexual history", 80, "book-open", { once: true, who: "her", run: wsc_reader_here });
wsc_add_item("reader_tess", "tech", "History reader: Tess", "Her sexual history", 80, "book-open", { once: true, who: "tess", run: wsc_reader_here });
wsc_add_item("reader_noor", "tech", "History reader: Noor", "Her sexual history", 80, "book-open", { once: true, who: "noor", run: wsc_reader_here });
wsc_add_item("reader_ines", "tech", "History reader: Ines", "Her sexual history", 80, "book-open", { once: true, who: "ines", run: wsc_reader_here });
wsc_add_item("scanner_her", "health", "Baby scanner: {her}", "Whose, and how far along", 60, "baby", { once: true, who: "her", run: wsc_scanner_here });
wsc_add_item("scanner_tess", "health", "Baby scanner: Tess", "Whose, and how far along", 60, "baby", { once: true, who: "tess", run: wsc_scanner_here });
wsc_add_item("scanner_noor", "health", "Baby scanner: Noor", "Whose, and how far along", 60, "baby", { once: true, who: "noor", run: wsc_scanner_here });
wsc_add_item("scanner_ines", "health", "Baby scanner: Ines", "Whose, and how far along", 60, "baby", { once: true, who: "ines", run: wsc_scanner_here });
// A camera at her place and at each rival's. What it records is in scr_spycam
wsc_add_item("spycam", "tech", "Spycam", "See who she sleeps with", 150, "cctv", {
	once: true,
	run: function(s) { return wsc_say(s, "The spycam has come, a set of five. You hide one at {her}'s and one at each rival's place. There is a new Spycam app on your phone."); }
});
