// What people write to each other. One entry for each person in your phone:
//
//   hello:   the first text, when you get their number
//   says:    conversations you can start: { text, reply, fx, run, cond, from, upto, gone }
//   writes:  texts that may come by themselves: { key, text, answers, on, once, cond, from, upto, gone }
//            answers: what you can write back: [{ text, reply, fx, run }]. [] if it needs no answer
//
//   reply is a list, and one of them is picked. run(s, who) can return another reply, or "" to keep it.
//   on(s, who) happens when the text arrives.  cond(s, who) says when it fits.
//   from, upto and fx work as they do in scr_scenes.  gone: only when she has left (texts from her).
//   once: never comes twice. Others may come again after three weeks.
// Tokens: {her} {you} {line}, {r} for the rival and {w} for the woman you are writing to.

/// @desc You ask a rival straight out. The better he knows you, the likelier you get the truth.
function wsc_text_straight(s, r) {
	if (wsc_rnd(s) > 0.3 + (s.rivals[$ r].pal / 160)) { return global.wsc_text_dodge[$ r]; }
	wsc_learn(s, r);
	return wsc_at(global.wsc_text_truth[$ r], wsc_stage(s.rivals[$ r].heat));
}
function wsc_text_can_ask(s, r) { return !s.open && s.gone == "" && s.rivals[$ r].pal >= 40; }
/// @desc What she writes when you ask about tonight. It is what she says, not always what is true.
function wsc_text_tonight(s, _who) {
	var _p = s.plan[2];
	if (_p.secret && s.open) { return "You know exactly what I'm doing. " + global.wsc_rivals[$ _p.r].name + " says hello."; }
	if (_p.secret && s.stage == 0) { return "I've got plans tonight. I'll tell you about it some time."; }
	if (_p.secret) { return _p.said + ". Don't wait up."; }
	if (_p.place == "home") { return "Nothing at all. Sofa, toast, you."; }
	if (_p.place == "hers") { return "Nothing at all. I'm at the flat, in my worst trousers."; }
	return "I'll be at " + string_replace(_p.said, "The ", "the ") + ". You know where it is.";
}
/// @desc Is she with him at this moment, in secret?
function wsc_text_with_him(s, _who) {
	var _p = s.plan[s.phase];
	return _p.secret && _p.r != "" && s.gone == "";
}
function wsc_text_lied(s, _who) { return !s.open && wsc_text_with_him(s, _who); }
function wsc_text_open_now(s, _who) { return s.open && wsc_text_with_him(s, _who); }
/// @desc Texts a rival sends once it has got as far as a kiss, or further.
function wsc_text_kissed(s, r) { return !s.open && s.gone == "" && s.rivals[$ r].heat >= 50 && s.rivals[$ r].known < 2; }
function wsc_text_shares(s, r) { return s.open && s.gone == "" && s.rivals[$ r].heat >= 65; }
function wsc_text_hopes(s, r) { return !s.open && s.gone == "" && s.rivals[$ r].heat < 50 && !s.her.preg.known; }
function wsc_text_away(s, r) { return !wsc_available(s, r); }

global.wsc_text_dodge = {
	dorian: "Ask her that, not me.",
	victor: "I don't discuss colleagues. You wouldn't either.",
	eli: "A gentleman never tells. I'm not one, but still.",
	jonah: "I'd rather not do this by text."
};
// By stage: nothing, flirting, kissed, lovers
global.wsc_text_truth = {
	dorian: ["Nothing. I'd tell you.", "We have a laugh. She laughs at most things I say. Make of that what you like.", "We kissed. I'm not going to lie to you about it.", "Yes. For a while now. I like you, so I'm telling you straight."],
	victor: ["Nothing beyond the office. You have my word.", "I enjoy her company, and I think she enjoys mine.", "There has been a kiss. I would rather you heard it from me.", "We are seeing each other. I won't insult you by denying it."],
	eli: ["Ha. No. She claps politely, like everyone else.", "There's a look. I've written half a song about it.", "One kiss. All right, more than one. It was raining.", "You know, don't you? You're only asking to be sure. Yes."],
	jonah: ["No! God, no. I'd never.", "I think about her more than I should. That's all it is.", "I kissed her. I've been sick about it for a week.", "Yes. I'm so sorry. I'm not sorry enough to stop, and that's the worst part."]
};
// What happens when you spend time with a rival as a friend
global.wsc_pal_text = {
	dorian: [
		"Dorian counts for you, and he never skips a number. Afterwards he tells you about his grandmother, who could lift a calf.",
		"You train until your arms stop answering. Dorian buys two terrible protein shakes and you drink them on the step like old men.",
		"He asks how you are, and waits. It is annoying how easy he is to like."
	],
	victor: [
		"Victor orders for himself and lets you order for yourself. He has read one book more than you about everything.",
		"You talk about boats, then about money, and then, for one minute, about his father. He folds his napkin exactly in half.",
		"He laughs at something you say, once, and looks surprised at the noise."
	],
	eli: [
		"Eli tells you a story about a wedding, a goat and a borrowed van. Halfway through you find that you are on his side.",
		"He plays you eight bars of something new and watches your face. \"Too sad?\" he says. It is exactly sad enough.",
		"You buy one drink and he buys the next two, with somebody else's money, as it turns out."
	],
	jonah: [
		"You and Jonah do the crossword the way you did at school. He still lets you think that you got the long one.",
		"He asks about your week and remembers last week. You have known him for twenty years and he has never once been late.",
		"You sit by the locks and feed a duck that Jonah has named. It is the best hour you have had for days."
	]
};

global.wsc_texts = {
	her: {
		hello: "It's {her}. Now you have mine and I have yours. No going back.",
		says: [
			{ text: "How was your day?", reply: ["Long. Better now somebody has asked.", "I ate lunch standing up and somebody cried in the lift. It wasn't me this time.", "Good! Boring, but good. How was yours?"], fx: { bond: 1, trust: 1 } },
			{ text: "I just saw a seagull steal a whole pizza.", reply: ["A whole one?? I respect that."],
				run: function(s, who) {
					if (wsc_rnd(s) < 0.4 + (s.you.charm / 160)) { wsc_fx(s, { bond: 2 }); return "I have just laughed out loud in a meeting. Thanks for that."; }
					return "Ha. Poor pizza.";
				} },
			{ text: "What are you up to tonight?", reply: ["Not sure yet!"], run: wsc_text_tonight },
			{ text: "Did you sleep any better?", reply: ["You remembered. Yes, a bit. Thank you.", "Like a cat on a radiator. How did you know I hadn't been?"], fx: { bond: 1, trust: 2, care: 0.4 } },
			{ text: "I was hoping I'd run into you today.", upto: 0, cond: function(s, who) { return s.bond >= 38; }, reply: ["Were you now."],
				run: function(s, who) {
					if (wsc_rnd(s) < 0.35 + (s.you.charm / 150)) { wsc_fx(s, { bond: 3 }); return "Were you now. I walked past your work twice, for no reason. Don't read anything into that."; }
					return "Aw. You're sweet. I've been flat out!";
				} },
			{ text: "I miss your face.", from: 1, upto: 1, reply: ["It misses you. The rest of me too.", "Come and get it then."], fx: { bond: 2 } },
			{ text: "Dinner soon? I'm paying.", from: 1, reply: ["Two desserts or I'm not coming.", "Yes. I'll wear the green one."], fx: { bond: 1 } },
			{ text: "Shall I bring anything home?", from: 2, reply: ["Milk. And you.", "Those biscuits. You know the ones. Don't open them on the way."], fx: { bond: 1, trust: 1 } },
			{ text: "I love you. That's the whole text.", from: 2, reply: ["I love you too. That's the whole reply.", "What have you broken?"], fx: { bond: 2 } },
			{ text: "Tell me everything when you get back.", cond: wsc_text_open_now, reply: ["Everything? Are you sure? All right. Everything.", "I like it when you ask me that. Stay awake."], fx: { taste: 2, bond: 1 } },
			{ text: "I hope you're all right.", gone: true, reply: ["I am, mostly. It's nice of you to ask.", "Getting there. Are you eating?"], fx: { bond: 1, trust: 1 } },
			{ text: "I found your blue scarf.", gone: true, reply: ["Keep it warm for me.", "I wondered where that had gone. I've been wondering about a few things."], fx: { bond: 2 } },
			{ text: "Do you ever think about us?", gone: true, reply: ["That isn't a question for a phone.", "Yes. Don't make me say more than that today."], fx: { bond: 1 } }
		],
		writes: [
			{ key: "bridge", text: "Quick, settle something. Is a hot dog a sandwich?", answers: [
				{ text: "Obviously, yes.", reply: ["You are wrong and I still like you. Just about."], fx: { bond: 1 } },
				{ text: "It's a taco.", reply: ["Oh no. Oh, that's clever. I hate it."], fx: { bond: 2 } },
				{ text: "Who is on the other side?", reply: ["The whole office. It's got ugly. Victor has drawn a diagram."], fx: { trust: 1 } }
			] },
			{ key: "badday", text: "Bad day. I don't want to talk about it, I just wanted to tell somebody.", answers: [
				{ text: "I'm here. No talking needed.", reply: ["That was exactly the right thing to say."], fx: { bond: 2, trust: 3, care: 0.5 } },
				{ text: "Who do I need to fight?", reply: ["Ha. The printer. Bring a hammer."], fx: { bond: 2 } },
				{ text: "You should talk about it.", reply: ["I know I should. Not today."], fx: { bond: -1 } }
			] },
			{ key: "dog", text: "There is a dog in the café wearing a better coat than mine.", answers: [
				{ text: "I need a photo at once.", reply: ["He wouldn't pose. He knows what he's worth."], fx: { bond: 1 } },
				{ text: "Your coat is lovely.", reply: ["You noticed my coat? Which one is it, then? No, don't answer. You noticed."], fx: { bond: 1, care: 0.3 } }
			] },
			{ key: "song", text: "What's that song you hum when you think nobody can hear?", upto: 1, answers: [
				{ text: "My dad's. He couldn't sing either.", reply: ["Oh. Hum it louder, then."], fx: { bond: 2, trust: 2 } },
				{ text: "I have never hummed in my life.", reply: ["You're humming now. I can feel it from here."], fx: { bond: 1 } }
			] },
			{ key: "friendly", text: "Jonah says you were a very serious child. I want photographs.", upto: 0, once: true, answers: [
				{ text: "There's one with a briefcase.", reply: ["A BRIEFCASE. I'm coming round."], fx: { bond: 3 } },
				{ text: "Jonah is a liar.", reply: ["That is just what a serious child would say."], fx: { bond: 1 } }
			] },
			{ key: "asks", text: "Can I ask you something? Do you think it's strange to want two different things at once?", cond: function(s, who) { return s.rivals[$ wsc_top_rival(s)].heat >= 35 && !s.open; }, answers: [
				{ text: "No. I think everybody does.", reply: ["You're very calm about it. I'm not sure if that helps."], fx: { trust: 5, taste: 2 } },
				{ text: "What are the two things?", reply: ["Forget it. I'm tired. Good night, you."], fx: { trust: 1 } },
				{ text: "Is one of them me?", reply: ["One of them is always you. That's what makes it difficult."], fx: { bond: 2, trust: 2 } }
			] },
			{ key: "late", text: "Running late tonight. Don't worry about me!", from: 1, cond: wsc_text_lied, answers: [
				{ text: "Have a good time.", reply: ["You're the best. x"], fx: { trust: 2, bond: 1 } },
				{ text: "Where are you?", reply: ["Just out. The signal's awful. Talk later!"], fx: { suspicion: 4 } },
				{ text: "I know who you're with.", reply: ["We'll talk when I see you."], run: function(s, who) { wsc_learn(s, s.phone.people[$ who].about); wsc_fx(s, { suspicion: 10, trust: -3, taste: 2 }); return ""; } }
			] },
			{ key: "withhim", text: "He's gone to find a second glass. I keep thinking about you knowing it.", cond: wsc_text_open_now, answers: [
				{ text: "Good. Keep thinking it.", reply: ["You're terrible. I'm turning my phone off now."], fx: { taste: 3, bond: 2 } },
				{ text: "Come home safe.", reply: ["Always. Leave a light on."], fx: { bond: 2, trust: 2 } }
			] },
			{ key: "dream", text: "I had a dream that you were a lighthouse. You were very good at it.", from: 1, answers: [
				{ text: "Tall and a bit damp?", reply: ["Steady. I was going to say steady. But yes, damp."], fx: { bond: 2 } },
				{ text: "Were you a boat?", reply: ["I was, actually. I kept coming back."], fx: { bond: 2, trust: 1 } }
			] },
			{ key: "flat", text: "I've made too much soup. This is not a hint. It is a bit of a hint.", from: 1, upto: 1, answers: [
				{ text: "Putting my shoes on.", reply: ["Bring bread!"], fx: { bond: 2 } },
				{ text: "Save me some for tomorrow.", reply: ["I'll guard it with my life."], fx: { bond: 1 } }
			] },
			{ key: "milk", text: "We are out of milk. One of us finished it and put the carton back. I'm not saying who.", from: 2, answers: [
				{ text: "It was me. I'll get more.", reply: ["An honest man. I knew I'd married one."], fx: { bond: 1, trust: 2 } },
				{ text: "Must have been a burglar.", reply: ["A burglar in your socks."], fx: { bond: 1 } }
			] },
			{ key: "name", text: "I'm not saying anything by this, but what do you think of the name Arthur?", from: 1, once: true, cond: function(s, who) { return s.trying || s.her.preg.known; }, answers: [
				{ text: "Arthur {line}. I like it.", reply: ["I said it out loud on the stairs. It sounds like somebody."], fx: { bond: 3 } },
				{ text: "He'd be bullied by a badger.", reply: ["That is oddly specific. Back to the list."], fx: { bond: 1 } }
			] },
			{ key: "gone_hi", text: "I walked past your door today. I didn't knock. I don't know why I'm telling you.", gone: true, answers: [
				{ text: "Knock next time.", reply: ["Maybe I will."], fx: { bond: 3 } },
				{ text: "I'm glad you told me.", reply: ["You were always good at that. At being told things."], fx: { bond: 2, trust: 3 } }
			] },
			{ key: "gone_post", text: "Has any post come for me?", gone: true, answers: [
				{ text: "Only bills. I kept them for you.", reply: ["My hero. I'll come and get them some time."], fx: { bond: 1, trust: 1 } },
				{ text: "No, but I look every day.", reply: ["Don't say things like that when I'm on a bus."], fx: { bond: 2 } }
			] }
		]
	},

	jonah: {
		hello: "New phone, same old me. This is Jonah.",
		says: [
			{ text: "How are the locks?", reply: ["Wet. How are you, though? Really?", "A heron has moved in. I've not told the council."], fx: { pal: { jonah: 2 } } },
			{ text: "Remember the raft?", reply: ["We were nine. We nearly died. Best day of my life.", "I still have the scar. I still say it floated."], fx: { pal: { jonah: 3 } } },
			{ text: "I had a rotten week.", reply: ["Coffee. My treat. I'll do the listening.", "I'm sorry. Do you want help, or do you want company?"], fx: { pal: { jonah: 2 }, energy: 3 } },
			{ text: "Is there anything between you and {her}?", cond: wsc_text_can_ask, reply: ["I'd rather not do this by text."], run: wsc_text_straight }
		],
		writes: [
			{ key: "duck", text: "The duck has had ducklings. I've had to rename everybody.", answers: [
				{ text: "Congratulations, grandad.", reply: ["I cried a bit. Don't tell anyone."], fx: { pal: { jonah: 3 } } },
				{ text: "Send them my love.", reply: ["Will do. Mr Biscuit says quack."], fx: { pal: { jonah: 2 } } }
			] },
			{ key: "eat", text: "Have you eaten a vegetable this week? Be honest.", answers: [
				{ text: "Chips are a vegetable.", reply: ["I'm bringing you a cauliflower."], fx: { pal: { jonah: 2 }, energy: 3 } },
				{ text: "Yes, mum.", reply: ["Good boy."], fx: { pal: { jonah: 1 } } }
			] },
			{ key: "likes", text: "You know {her} better than anyone. Would she like a book about canals?", cond: wsc_text_hopes, answers: [
				{ text: "She'd love it.", reply: ["You think so? Brilliant. Thanks. I mean it."], fx: { heat: { jonah: -3 }, pal: { jonah: 2 } } },
				{ text: "She'd like the one about lighthouses.", reply: ["That's perfect. How do you always know?"], fx: { heat: { jonah: 4 }, pal: { jonah: 5 }, taste: 2 } },
				{ text: "Why do you ask?", reply: ["No reason! Forget it. How's the weather?"], fx: { pal: { jonah: -2 } } }
			] },
			{ key: "sorry", text: "I have to tell you something, and I'm a coward, so it's a text. I kissed {her}. I'm so sorry.", once: true, cond: wsc_text_kissed,
				on: function(s, who) { wsc_learn(s, who); }, answers: [
				{ text: "Thank you for telling me.", reply: ["I thought you'd hate me. I wish you'd shout."], fx: { pal: { jonah: 4 }, taste: 3 } },
				{ text: "Stay away from her.", reply: ["All right. I'll try. I owe you that."], fx: { deter: { jonah: 6 }, heat: { jonah: -6 }, pal: { jonah: -12 } } },
				{ text: "What was it like?", reply: ["What? Why would you... It was like coming home. Sorry. I'm going to bed."], fx: { taste: 6, pal: { jonah: 1 } } }
			] },
			{ key: "open", text: "She says you know about tonight. I just want to check that you're really all right with it.", cond: wsc_text_shares, answers: [
				{ text: "I am. Look after her.", reply: ["Always. You're a stranger man than I thought, and I've known you since we were nine."], fx: { taste: 3, pal: { jonah: 4 } } },
				{ text: "Ask me tomorrow.", reply: ["I will. I'll bring breakfast."], fx: { pal: { jonah: 2 } } }
			] }
		]
	},

	dorian: {
		hello: "Dorian here. Drink some water.",
		says: [
			{ text: "My legs have stopped working.", reply: ["That means it worked. Stairs backwards. Trust me.", "Ha! See you tomorrow, then."], fx: { pal: { dorian: 3 } } },
			{ text: "Any tips for a beginner?", reply: ["Sleep. Eat. Turn up. Everything else is marketing.", "Slow on the way down. That goes for most things."], fx: { pal: { dorian: 2 }, body: 0.5 } },
			{ text: "How's your grandmother?", reply: ["She arm-wrestled the postman. He's off work.", "Eighty-eight and still scares me. Thanks for asking, man."], fx: { pal: { dorian: 4 } } },
			{ text: "Straight question. You and {her}?", cond: wsc_text_can_ask, reply: ["Ask her that, not me."], run: wsc_text_straight }
		],
		writes: [
			{ key: "six", text: "Gym's empty at six tomorrow. Just saying.", answers: [
				{ text: "Six in the MORNING?", reply: ["There's another one?"], fx: { pal: { dorian: 2 } } },
				{ text: "I'll be there.", reply: ["That's what I like to hear."], fx: { pal: { dorian: 4 }, body: 0.6, energy: -3 } }
			] },
			{ key: "eggs", text: "How many eggs do you eat in a day?", answers: [
				{ text: "One?", reply: ["One. ONE. Come and see me."], fx: { pal: { dorian: 3 } } },
				{ text: "Nine.", reply: ["Liar. But I like your attitude."], fx: { pal: { dorian: 2 } } }
			] },
			{ key: "likes", text: "You're mates with {her}, right? Is she the type who likes flowers?", cond: wsc_text_hopes, answers: [
				{ text: "She's allergic.", reply: ["Good job I asked. Cheers."], fx: { heat: { dorian: -3 }, pal: { dorian: 1 } } },
				{ text: "Take her climbing instead.", reply: ["You're a good man, you know that?"], fx: { heat: { dorian: 4 }, pal: { dorian: 6 }, taste: 2 } },
				{ text: "Ask her yourself.", reply: ["Fair enough. I might."], fx: { heat: { dorian: 1 } } }
			] },
			{ key: "straight", text: "I don't do secrets, so here it is. Me and {her} kissed. If you've got something to say, come and say it.", once: true, cond: wsc_text_kissed,
				on: function(s, who) { wsc_learn(s, who); }, answers: [
				{ text: "I respect that you told me.", reply: ["Yeah. Well. You've earned it."], fx: { pal: { dorian: 5 }, taste: 3 } },
				{ text: "See you in the ring.", reply: ["Any time. Bring a gumshield."], fx: { pal: { dorian: 2 }, body: 1 } },
				{ text: "She does that. Kisses people.", reply: ["You're not even angry. Huh."], fx: { taste: 5 } }
			] },
			{ key: "open", text: "She's on her way over. She told me about the arrangement. You're all right, you.", cond: wsc_text_shares, answers: [
				{ text: "Have her back by breakfast.", reply: ["I'll do the eggs."], fx: { taste: 3, pal: { dorian: 3 } } },
				{ text: "Be good to her.", reply: ["Never been anything else."], fx: { pal: { dorian: 4 } } }
			] }
		]
	},

	eli: {
		hello: "guess who (it's eli) (from the lantern) (the talented one)",
		says: [
			{ text: "Good set last night.", reply: ["you came!! what did you think of the sad one", "one string broke and i cried but musically"], fx: { pal: { eli: 3 } } },
			{ text: "Does anything rhyme with orange?", reply: ["door hinge. if you believe in yourself", "no and it haunts me"], fx: { pal: { eli: 3 }, charm: 0.4 } },
			{ text: "Do you ever sleep?", reply: ["in the van. in the bath. once at a funeral", "sleep is for drummers"], fx: { pal: { eli: 2 } } },
			{ text: "Is something going on with you and {her}?", cond: wsc_text_can_ask, reply: ["a gentleman never tells"], run: wsc_text_straight }
		],
		writes: [
			{ key: "lyric", text: "which is better: 'the harbour forgets' or 'the harbour forgives'", answers: [
				{ text: "Forgives.", reply: ["ugh you're right. you get half a percent"], fx: { pal: { eli: 4 }, charm: 0.4 } },
				{ text: "Forgets.", reply: ["darker. i like it. are you ok"], fx: { pal: { eli: 3 } } },
				{ text: "It's one in the morning.", reply: ["exactly the right time to ask"], fx: { pal: { eli: 1 } } }
			] },
			{ key: "twenty", text: "could you lend me twenty until friday", cond: function(s, r) { return s.money >= 60; }, answers: [
				{ text: "Here. Friday.", reply: ["you're a saint. i'll put you in a song"], fx: { money: -20, pal: { eli: 9 } } },
				{ text: "Which Friday?", reply: ["philosophically? all of them"], fx: { pal: { eli: 1 } } }
			] },
			{ key: "likes", text: "asking for a friend. what kind of music does {her} like", cond: wsc_text_hopes, answers: [
				{ text: "Bagpipes.", reply: ["BAGPIPES. ok. ok i can learn"], fx: { heat: { eli: -4 }, pal: { eli: 1 } } },
				{ text: "The old slow ones.", reply: ["oh i know all of those. thank you. my friend thanks you"], fx: { heat: { eli: 4 }, pal: { eli: 6 }, taste: 2 } },
				{ text: "Does your friend play guitar?", reply: ["he's very handsome too"], fx: { pal: { eli: 2 } } }
			] },
			{ key: "song2", text: "i wrote a song about {her}. you should know why before you hear it. we kissed. sorry. it's a good song though", once: true, cond: wsc_text_kissed,
				on: function(s, who) { wsc_learn(s, who); }, answers: [
				{ text: "Send it to me.", reply: ["really? ok. ok. you're either very kind or very odd"], fx: { taste: 6, pal: { eli: 5 } } },
				{ text: "Never play it.", reply: ["i can't promise that. i can promise not on thursdays"], fx: { heat: { eli: -4 }, pal: { eli: -8 } } }
			] },
			{ key: "road", text: "eleven dates up the coast!! the van smells of fish. i miss everyone", cond: wsc_text_away, answers: [
				{ text: "Break a leg.", reply: ["nearly did. the stage had a hole in it"], fx: { pal: { eli: 2 } } },
				{ text: "Stay as long as you like.", reply: ["that's the nicest thing you've ever said to me"], fx: { pal: { eli: 2 } } }
			] },
			{ key: "open", text: "she's here and she's reading over my shoulder. she says hi. i also say hi", cond: wsc_text_shares, answers: [
				{ text: "Hi, both of you.", reply: ["this is the most grown-up thing i've ever been part of"], fx: { taste: 3, pal: { eli: 3 } } },
				{ text: "Play her the slow one.", reply: ["already did. she's asleep on my good arm"], fx: { taste: 4, bond: 1 } }
			] }
		]
	},

	victor: {
		hello: "Victor Lang. Please don't share this number.",
		says: [
			{ text: "Thanks for lunch.", reply: ["My pleasure. You were better company than the board.", "Next time, order the fish."], fx: { pal: { victor: 3 } } },
			{ text: "How do you get a promotion around here?", reply: ["Ask for the job before it exists.", "Be the last to speak. People assume you've thought about it."], fx: { pal: { victor: 2 }, status: 0.5 } },
			{ text: "What are you reading?", reply: ["A life of a man who drained a marsh. It is better than it sounds.", "Letters, mostly. My father's. I'm not enjoying them."], fx: { pal: { victor: 4 } } },
			{ text: "Is there something between you and {her}?", cond: wsc_text_can_ask, reply: ["I don't discuss colleagues. You wouldn't either."], run: wsc_text_straight }
		],
		writes: [
			{ key: "tie", text: "Would you say that this tie is blue? The photograph will not send.", answers: [
				{ text: "Without a doubt.", reply: ["Thank you. I am surrounded by people who agree with me."], fx: { pal: { victor: 3 } } },
				{ text: "Grey, surely.", reply: ["Nobody else would have said so. I appreciate it."], fx: { pal: { victor: 5 } } }
			] },
			{ key: "wine", text: "I have two tickets for the opera and nobody to be bored with.", answers: [
				{ text: "I'm good at being bored.", reply: ["Then I shall see you at seven. Wear the good shoes."], fx: { pal: { victor: 6 }, status: 0.6 } },
				{ text: "Not my thing, sorry.", reply: ["Nor mine. That is rather the point of it."], fx: { pal: { victor: 1 } } }
			] },
			{ key: "likes", text: "You know {her} socially. Does she want children, would you say?", cond: wsc_text_hopes, answers: [
				{ text: "She can't stand them.", reply: ["I see. That is a pity."], fx: { heat: { victor: -4 } } },
				{ text: "She'd be wonderful with them.", reply: ["Yes. I thought so too. Thank you for being so frank."], fx: { heat: { victor: 4 }, pal: { victor: 5 }, taste: 2 } },
				{ text: "That's a question for her.", reply: ["Quite right. I withdraw it."], fx: { pal: { victor: 2 } } }
			] },
			{ key: "letter", text: "I believe in being direct. {her} and I have kissed. I would not want you to hear it in a corridor.", once: true, cond: wsc_text_kissed,
				on: function(s, who) { wsc_learn(s, who); }, answers: [
				{ text: "That's decent of you.", reply: ["Decent is not the word I would choose. But thank you."], fx: { pal: { victor: 4 }, taste: 3 } },
				{ text: "You're her director.", reply: ["I am aware of it. I think of little else."], fx: { heat: { victor: -4 }, pal: { victor: -4 } } },
				{ text: "Tell me more.", reply: ["I shall not. Though I notice that you asked."], fx: { taste: 5 } }
			] },
			{ key: "open", text: "{her} will be with me this evening. She tells me you are aware of it. I admire your composure.", cond: wsc_text_shares, answers: [
				{ text: "Make her laugh. She likes that.", reply: ["I have been practising."], fx: { taste: 3, pal: { victor: 4 } } },
				{ text: "It isn't composure.", reply: ["No. I didn't suppose it was."], fx: { taste: 2, pal: { victor: 2 } } }
			] }
		]
	},

	tess: {
		hello: "This is Tess, next door. I can see you reading this.",
		says: [
			{ text: "What are you building?", reply: ["A chair. It has opinions. I'm sanding them off.", "A table for a man who measured his kitchen in feet. His own feet."], fx: { side: { tess: 1 } } },
			{ text: "Need a hand with anything?", reply: ["Always. Bring gloves and low expectations.", "You're a good neighbour. I'll shout over the fence."], fx: { side: { tess: 2 }, care: 0.3 } },
			{ text: "Your light's on late.", reply: ["So is yours. Go to bed, both of us.", "Glue waits for nobody."], fx: { side: { tess: 1 } } }
		],
		writes: [
			{ key: "ladder", text: "Have you got my ladder?", answers: [
				{ text: "You've got mine.", reply: ["...so I have. It's a very good ladder."], fx: { side: { tess: 2 } } },
				{ text: "I'll bring it round.", reply: ["Kettle's on, then."], fx: { side: { tess: 2 }, care: 0.3 } }
			] },
			{ key: "fence", text: "The fence is down again. I think we should just stop having a fence.", answers: [
				{ text: "I never liked it.", reply: ["Good. More room for beans."], fx: { side: { tess: 3 } } },
				{ text: "I'll help you put it back.", reply: ["Saturday. I'll do lunch."], fx: { side: { tess: 2 }, care: 0.4 } }
			] },
			{ key: "cradle", text: "I've had an order for a cradle. I've made it twice as well as they paid for.", answers: [
				{ text: "You should keep that one.", reply: ["Don't. I had thought of it."], fx: { side: { tess: 3 } } },
				{ text: "Somebody's lucky.", reply: ["Somebody is. Night, neighbour."], fx: { side: { tess: 2 } } }
			] }
		]
	},

	noor: {
		hello: "noor. if this is about the tab, new number who's this",
		says: [
			{ text: "Quiet night?", reply: ["One man and a crossword. He's winning.", "Hen party. Send help. Send a mop."], fx: { side: { noor: 1 } } },
			{ text: "I've been practising my darts.", reply: ["On what? The wall? I've seen you play.", "Good. I was getting bored of winning."], fx: { side: { noor: 2 } } },
			{ text: "What should I drink tonight?", reply: ["Water. Then whatever you like.", "The one I'm not supposed to sell. Ask nicely."], fx: { side: { noor: 1 }, charm: 0.3 } }
		],
		writes: [
			{ key: "coat", text: "Somebody left a wedding cake here. Not a slice. A cake.", answers: [
				{ text: "I'm on my way.", reply: ["Bring forks. I've lost all mine."], fx: { side: { noor: 2 }, energy: 3 } },
				{ text: "And the couple?", reply: ["No sign. I've got so many theories."], fx: { side: { noor: 2 } } }
			] },
			{ key: "advice", text: "You're a man. If somebody writes 'we'll see', what does it mean?", answers: [
				{ text: "It means no.", reply: ["Thank you. Finally, somebody honest."], fx: { side: { noor: 3 } } },
				{ text: "Who is he? I'll have a word.", reply: ["You'd say sorry to him within a minute. But thank you."], fx: { side: { noor: 2 } } }
			] },
			{ key: "friday", text: "I made a plan for next month. A whole month. I had to lie down.", answers: [
				{ text: "I'm proud of you.", reply: ["Shut up. Come in on Thursday."], fx: { side: { noor: 3 } } },
				{ text: "Who are you, and where is Noor?", reply: ["She's fine. She's in the cellar."], fx: { side: { noor: 2 } } }
			] }
		]
	},

	ines: {
		hello: "Ines Caro. I bill by the minute, so be interesting.",
		says: [
			{ text: "Win anything today?", reply: ["Twice before lunch. One of them cried. It was the judge.", "I settled. It is the lawyer's word for being bored."], fx: { side: { ines: 1 } } },
			{ text: "I need some advice.", reply: ["Say less than you want to. That one is free.", "Never sign anything at a party."], fx: { side: { ines: 1 }, status: 0.3 } },
			{ text: "How is {her}, really?", cond: function(s, w) { return !s.open && s.gone == ""; }, reply: ["You could ask her that."],
				run: function(s, w) {
					if (wsc_rnd(s) > 0.2 + (s.women.ines.bond / 140)) { return "You could ask her that. You'd get further."; }
					var r = wsc_top_rival(s);
					if (wsc_stage(s.rivals[$ r].heat) == 0) { return "She's fine. She talks about you more than you'd think."; }
					wsc_learn(s, r);
					return "You didn't get this from me. Keep an eye on " + global.wsc_rivals[$ r].name + ".";
				} },
			{ text: "You work too much.", reply: ["Yes. Who told you? Have you been talking to my mother?", "You're the first person to say so who wasn't being paid."], fx: { side: { ines: 2 } } }
		],
		writes: [
			{ key: "court", text: "The other side has turned up without shoes. I can't tell you more than that.", answers: [
				{ text: "You have to tell me more.", reply: ["In private. Over wine. In ten years."], fx: { side: { ines: 2 } } },
				{ text: "Objection.", reply: ["Sustained. That was quite good."], fx: { side: { ines: 3 } } }
			] },
			{ key: "secret", text: "Do you ever get tired of knowing things?", answers: [
				{ text: "I'd rather know.", reply: ["Would you? Most people only think so."], fx: { side: { ines: 2 }, taste: 1 } },
				{ text: "Tell me one. It'll be lighter.", reply: ["You're dangerous. I nearly did."], fx: { side: { ines: 3 } } }
			] },
			{ key: "gift", text: "It's nearly somebody's name day. She'll say that she doesn't want anything. She's lying.", upto: 1, answers: [
				{ text: "What does she want?", reply: ["To be asked twice. Everybody does."], fx: { side: { ines: 2 }, care: 0.5 } },
				{ text: "You're a good friend.", reply: ["I'm an excellent friend. It's exhausting."], fx: { side: { ines: 2 } } }
			] }
		]
	}
};
