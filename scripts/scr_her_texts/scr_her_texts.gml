// What she and the rivals write to each other. You read it with the interceptor from the store.
//
// Each entry is one short exchange: a list of texts, in order. A text that starts with ">" is hers.
//   hello:   he has just got her number
//   levels:  0 friendly, 1 flirting, 2 they have kissed, 3 lovers, 4 they cannot leave it alone
//   tonight: they have arranged to meet that day, in secret
//   couple:  she is with him now
// The shared lists under them fit any of the men:
//   behind (you are together, and she has not told you), open (you know), fertile (her days)
// Everyone here is an adult and wants to be there. It gets openly sexual, but never graphic.
// Tokens: {her} {you} {r}, and {said} for what she has told you about tonight.

global.wsc_her_texts = {
	dorian: {
		hello: ["Dorian. From the gym. In case you know another one.", ">I know exactly one Dorian. Hello.", "Good. Drink some water."],
		levels: [
			[
				["You left your bottle here.", ">Is it the green one?", "It's the green one. I'll guard it."],
				["Class moved to six tomorrow.", ">You're a cruel man.", "You'll thank me."]
			],
			[
				["Good session today. You're stronger than you think.", ">You say that to everyone.", "I say it to everyone. I text it to you."],
				[">My shoulders hurt and I blame you.", "I could fix that. I've got good hands.", ">So I've noticed.", "Noticed when?", ">Goodnight, Dorian."],
				["You were staring in the mirror today.", ">I was checking my form.", "You were checking mine."]
			],
			[
				["Can't stop thinking about the stockroom.", ">Neither can I. I had chalk on my back all afternoon.", "I know. I put it there."],
				[">You kiss like you've got all day.", "I'd clear the day.", ">Don't tempt me."],
				["Come up after closing. I'll cook.", ">Just cook?", "To begin with."]
			],
			[
				[">I can still feel your hands on me.", "Where?", ">Everywhere. That's the problem. I'm in a meeting."],
				["You fell asleep on my chest. I didn't move for two hours.", ">You could have woken me.", "I did, in the end.", ">Yes. You did. Twice."],
				["My sheets smell of you.", ">Don't wash them.", "Wasn't going to."],
				[">You picked me up like I weighed nothing.", "You liked that.", ">I liked where you put me down."]
			],
			[
				[">I want you. Now. It's eleven in the morning.", "Gym's shut for lunch at twelve.", ">I'll be there at five to.", "Don't bother with the kit."],
				["You left marks on my back. The lads are asking.", ">What did you tell them?", "That I fell on a cat.", ">I'll do it again tonight. Harder."],
				[">I've never been this sore and this happy.", "Rest day tomorrow?", ">Don't you dare."],
				["Tell me what you want tonight.", ">You, on your back, doing as you're told.", "I can do that.", ">I know you can. I've seen you hold a plank."]
			]
		],
		tonight: [
			["Tonight?", ">Tonight. Leave the side door open.", "It's been open since Tuesday."],
			[">I'm coming over. Don't put a shirt on.", "What shirt?"]
		],
		couple: [
			["Made you eggs. They're on the side.", ">You got up at five and made me eggs?", "Six eggs.", ">Of course it was six."],
			[">Your bed is too big without you in it.", "Last client's at four. Stay where you are.", ">I'm not wearing anything, so that's easy."]
		]
	},

	victor: {
		hello: ["This is Victor. I hope you don't mind my writing outside working hours.", ">It's ten past five.", "I waited until it was."],
		levels: [
			[
				["The Harlow file was excellent. I said so upstairs.", ">You did? Thank you.", "I only said what was true."],
				[">Is the Friday meeting still on?", "I have cancelled it. Nobody was looking forward to it.", ">You're my hero."]
			],
			[
				["You were laughing in the corridor. I lost my place in a sentence.", ">You never lose your place.", "So I believed."],
				[">You've got very nice handwriting. Has anybody told you?", "Not in a tone that made me read it twice."],
				["I have been to that restaurant alone four times. It seems a waste of the second chair.", ">Are you asking me to dinner?", "I am describing a chair."]
			],
			[
				["I have signed the same letter twice this morning. I hold you responsible.", ">Was it the kiss or the coat cupboard?", "I had not been aware that they were separate."],
				[">You took your watch off first. Who does that?", "A man who does not want to know what time it is."],
				["I behaved badly last night.", ">You behaved beautifully. You stopped too soon.", "I shall bear that in mind."]
			],
			[
				[">You're different with your tie off.", "You were the one who took it off.", ">I'd like it back tonight. I had an idea about it."],
				["I can hear you two offices away and I can do nothing about it.", ">Come and ask me for a file.", "I would not get as far as the file."],
				["You left a stocking in my car.", ">I left it there on purpose.", "It is in my breast pocket. I have the board at two."],
				[">I keep thinking about your desk.", "It is a good desk.", ">It's very solid. I was impressed."]
			],
			[
				["Lock your door. I am coming down the corridor.", ">I've been waiting since nine. I'm not wearing much under this."],
				[">Everyone thinks you're so controlled.", "I am.", ">Not last night. I made you beg.", "I did. I would again. Tell me when."],
				["I have never wanted anybody like this. It is extremely inconvenient.", ">Good. Come and be inconvenienced. Bed. Now."],
				[">Say it again. What you said in the dark.", "Not in writing.", ">In writing.", "I want you every night, and in the mornings, and until neither of us can stand."]
			]
		],
		tonight: [
			["I have sent the housekeeper home.", ">I'll be there at eight. Be out of the suit."],
			[">Is the gate open?", "It has been open for an hour. So has the wine."]
		],
		couple: [
			["I have had a drawer cleared for you.", ">A whole drawer?", "I should like it to be a wardrobe. I am pacing myself."],
			[">Come back to bed.", "I have a call with Geneva.", ">Geneva can't do what I'm about to do.", "I have cancelled Geneva."]
		]
	},

	eli: {
		hello: ["hi it's eli. i got your number by being charming", ">You got it by asking four times.", "persistence is a kind of charm"],
		levels: [
			[
				["what's a word for sad but in a nice way", ">Wistful?", "you're hired"],
				[">You left your capo on our table.", "keep it as a hostage. i'll come back for it"]
			],
			[
				["you were in the front row tonight", ">I was at the bar, Eli.", "felt like the front row"],
				[">Who was the slow one about?", "somebody with brown eyes who claps on the wrong beat", ">I do NOT.", "you do and it's ruining my life"],
				["wrote four lines about your neck. is that weird", ">Send me them.", "absolutely not"]
			],
			[
				["i can still taste it", ">The gin?", "not the gin"],
				[">You sang with my lipstick on your collar.", "i know. i sang it to you. nobody else got the joke"],
				["come up and hear the new one", ">Is there a new one?", "there will be if you come up"]
			],
			[
				[">I've got your string marks on my hip.", "those are finger marks", ">I know what they are. I keep looking at them."],
				["you make a sound when you're close and it's a perfect fifth", ">You are the only man alive who would notice that.", "i'm going to hear it again tonight"],
				[">Your mattress is on the floor and I don't even care.", "less far to fall", ">I fell three times."],
				["i've got your shirt on. it smells of you", ">I walked home without it. Under a coat. In the wind.", "i'm going to have to lie down"]
			],
			[
				["the neighbours knocked", ">When?", "both times. and then they clapped"],
				[">I'm in the bath thinking about your mouth.", "which part", ">What you do with it. You know what. Come and do it.", "running. i've got one shoe on"],
				["i can't write. every song is just you with your clothes off", ">Play me one.", "it's got no words. it's mostly you on top of me"],
				[">Third time today. Is that normal?", "for rabbits", ">Come back to bed, rabbit."]
			]
		],
		tonight: [
			["you coming over later", ">Yes. Put the kettle on and take your trousers off.", "in that order??"],
			[">Leave the window open. I'll whistle.", "you can't whistle", ">Then I'll throw something."]
		],
		couple: [
			["told the whole van about you", ">What did you say?", "that i've got a girlfriend and she can read music and she's terrifying"],
			[">I bought you a bed frame.", "is this marriage", ">It's a bed frame. I want to see how much it can take."]
		]
	},

	jonah: {
		hello: ["Hi! It's Jonah. I hope it's all right that I asked.", ">You went bright red. It was lovely.", "I'm red now. Nobody can even see me."],
		levels: [
			[
				["There's a kingfisher by the second lock, if you're passing.", ">I'm going to be passing on purpose."],
				[">What was the name of that soup?", "It was just soup. I'll write it down for you."]
			],
			[
				["You said you were cold on Sunday, so I put a blanket in the boat.", ">I said that once, a week ago.", "I know. I was listening."],
				[">You've got flour on your nose in every photo I have of you.", "You have photos of me?", ">...Delete that message."],
				["I should tell you to go home when it gets late.", ">Why don't you, then?", "I like it when it gets late."]
			],
			[
				["I haven't slept. I keep going over it.", ">The kiss, or the part where you apologised to me for the kiss?", "Both. Mostly the first part."],
				[">You held my face like it might break.", "I've wanted to for a long time.", ">Next time, hold on harder."],
				["We shouldn't.", ">No.", "Are you coming on Thursday?", ">Yes."]
			],
			[
				[">You asked me what I liked. Nobody ever asks.", "I wrote it down.", ">You did NOT.", "Only in my head. I've gone over it a lot."],
				["I found your earring in my bed. And one in the boat.", ">I lost my mind in the boat. The earring was the least of it."],
				[">You're so quiet in public, and then the door shuts.", "I'm sorry.", ">Don't you dare be sorry. I'm still shaking."],
				["I kissed every freckle on your back. There are thirty-one.", ">I fell asleep at twenty.", "You didn't. I could feel you smiling."]
			],
			[
				["Stay all day tomorrow. I don't want to get up at all.", ">What would we do?", "The thing from Sunday. Slower. Until you say my name like that again."],
				[">I'm on the bus and I'm blushing at a memory. You did that.", "Which one?", ">Your mouth. The kitchen table. The soup going cold."],
				["I used to be a good person.", ">You're very, very good. Come here and be good to me again."],
				[">I want you so much that it's embarrassing.", "I'm outside your door. I ran.", ">It's open. I'm already undressed."]
			]
		],
		tonight: [
			["I've lit the stove. If you still want to.", ">I've wanted to all day."],
			[">Is it still all right if I come tonight?", "I've changed the sheets twice.", ">Twice!", "I was nervous."]
		],
		couple: [
			["I told my mother about you. She cried. She's knitting something.", ">What is it?", "Nobody knows yet."],
			[">I like waking up here.", "I like you waking up here.", ">I like what we do before we get up, too.", "So does the boat, it was rocking."]
		]
	}
};
// Shared by all of them. Each needs at least a kiss, and "fertile" needs lovers
global.wsc_her_texts_behind = [
	["Does {you} know?", ">No. I nearly told him last night. He was being so nice."],
	[">I feel terrible.", "Do you want to stop?", ">No. That's the terrible part."],
	["What did you tell him?", ">Nothing. He didn't ask. I almost wish he would."],
	[">He asked why I was smiling at my phone.", "What did you say?", ">That it was a picture of a dog."]
];
global.wsc_her_texts_open = [
	["And he's really all right with it?", ">He's more than all right. He asks me to tell him everything.", "Everything?", ">Everything. So make it good."],
	[">{you} says hello.", "This is the strangest thing I've ever done.", ">You didn't seem to mind on Saturday."],
	["Will he be waiting up?", ">He always does. That's half of why I like it."]
];
global.wsc_her_texts_fertile = [
	[">We need to be careful this week.", "How careful?", ">Very. I look at you and I don't want to be."],
	["You said it was a bad week for it.", ">I said it was a dangerous week. I didn't say not to come."]
];
