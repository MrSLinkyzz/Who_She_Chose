// Cast, places and the short text tables. Everyone in this game is an adult.
// Script-level code runs once, before the first room starts.

global.wsc_trait_ids = ["body", "charm", "status", "care"];
global.wsc_traits = {
	body: { name: "Body", note: "Strength. Raises fertility too." },
	charm: { name: "Charm", note: "Wit, nerve, being good company." },
	status: { name: "Status", note: "Money, and a solid future." },
	care: { name: "Care", note: "Attention. Noticing, and acting on it." }
};
global.wsc_origin_ids = ["grafter", "charmer", "climber", "keeper"];
global.wsc_origins = {
	grafter: {
		name: "The grafter",
		note: "You lift things for a living. Strong body.",
		boost: "body"
	},
	charmer: {
		name: "The charmer",
		note: "You talk your way in, and usually out.",
		boost: "charm"
	},
	climber: {
		name: "The climber",
		note: "Good job, better suit, extra savings.",
		boost: "status",
		money: 250
	},
	keeper: {
		name: "The keeper",
		note: "You remember birthdays. People lean on you.",
		boost: "care"
	}
};
global.wsc_pressure_ids = ["gentle", "standard", "ruthless"];
global.wsc_pressure = {
	gentle: { name: "Gentle", note: "Rivals are slow to act.", k: 0.7 },
	standard: { name: "Standard", note: "Standing still costs you.", k: 1 },
	ruthless: { name: "Ruthless", note: "They want this as much as you do.", k: 1.7 }
};
global.wsc_lengths = [
	{ days: 56, name: "56 days", note: "Quick. You will have to hurry." },
	{ days: 112, name: "112 days", note: "The intended length." },
	{ days: 168, name: "168 days", note: "Room for a whole life together." }
];
global.wsc_her_age = 28;
global.wsc_you_age = 31;

// Rivals
global.wsc_rival_ids = ["dorian", "victor", "eli", "jonah"];
global.wsc_rivals = {
	dorian: {
		name: "Dorian",
		full: "Dorian Kade",
		age: 33,
		trait: "body",
		place: "gym",
		job: "Owns the gym",
		bio: "Built like the reason other men go home early. Remembers every member's name.",
		traits: { body: 80, charm: 48, status: 45, care: 36 },
		his: "the flat above the gym"
	},
	victor: {
		name: "Victor",
		full: "Victor Lang",
		age: 37,
		trait: "status",
		place: "office",
		job: "Her director",
		bio: "Never raises his voice. Has never had to. Already a house on the hill, no children, and lately he mentions it.",
		traits: { body: 42, charm: 50, status: 84, care: 34 },
		his: "the house on the hill"
	},
	eli: {
		name: "Eli",
		full: "Eli Sorrel",
		age: 27,
		trait: "charm",
		place: "bar",
		job: "Plays the Lantern",
		bio: "Sings three nights a week as if to one person. Everyone in the room thinks it is them.",
		traits: { body: 46, charm: 82, status: 26, care: 46 },
		his: "the room over the chandlery"
	},
	jonah: {
		name: "Jonah",
		full: "Jonah Reed",
		age: 31,
		trait: "care",
		place: "cafe",
		job: "Your oldest friend",
		bio: "You introduced them. He asks her how she is, and then waits for the answer.",
		traits: { body: 45, charm: 42, status: 42, care: 80 },
		his: "the cottage by the locks"
	}
};

// Side characters. intimate_at: closeness for the offer. try_at: when she wants a child from it.
global.wsc_side_ids = ["tess", "noor", "ines"];
global.wsc_side = {
	tess: {
		name: "Tess",
		full: "Tess Arden",
		age: 36,
		place: "nextdoor",
		job: "Furniture maker, next door",
		bio: "Divorced, unbothered, and planning to have a child on her own terms. She is only missing one ingredient.",
		weights: { care: 0.45, body: 0.25, status: 0.2, charm: 0.1 },
		intimate_at: 55,
		try_at: 55,
		risk: 0.12
	},
	noor: {
		name: "Noor",
		full: "Noor Haddad",
		age: 30,
		place: "bar",
		job: "Runs the Lantern",
		bio: "Pours, listens, and beats you at darts. Says she never plans further than Friday.",
		weights: { charm: 0.45, care: 0.2, body: 0.25, status: 0.1 },
		intimate_at: 60,
		try_at: 78,
		risk: 0.16
	},
	ines: {
		name: "Ines",
		full: "Ines Caro",
		age: 32,
		place: "cafe",
		job: "{her}'s best friend",
		bio: "A lawyer who hears what you leave out. She knows all of {her}'s secrets and is tired of keeping them.",
		weights: { status: 0.4, care: 0.3, charm: 0.2, body: 0.1 },
		intimate_at: 68,
		try_at: 80,
		risk: 0.32
	}
};

// Places and time
global.wsc_place_ids = ["home", "hers", "office", "gym", "bar", "cafe", "market", "nextdoor", "work", "his", "out"];
global.wsc_places = {
	home: "Home",
	hers: "Her flat",
	office: "The office",
	gym: "Kade's Gym",
	bar: "The Lantern",
	cafe: "The Lock Café",
	market: "The market",
	nextdoor: "Next door",
	work: "Your work",
	his: "His place",
	out: "Out in town"
};
global.wsc_phases = ["Morning", "Afternoon", "Evening"];
global.wsc_days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"];
// Where she plans to be, Monday to Sunday: morning, afternoon, evening.
global.wsc_week = [
	["office", "office", "gym"],
	["office", "office", "home"],
	["office", "cafe", "home"],
	["office", "office", "bar"],
	["office", "office", "home"],
	["gym", "market", "bar"],
	["home", "cafe", "home"]
];
// Who she may meet there, and how likely it is.
global.wsc_meet = {
	office: ["victor", 0.4],
	gym: ["dorian", 0.85],
	bar: ["eli", 0.85],
	cafe: ["jonah", 0.85]
};
global.wsc_lies = [
	"Working late",
	"Drinks with Ines",
	"Dinner with her sister",
	"A class in town",
	"A long walk, on her own"
];
// Before you are together she owes you no explanations, so she says less and lies less.
global.wsc_vague = [
	"She has plans",
	"Busy tonight",
	"Seeing somebody",
	"Out, she says"
];
// What the two of you are: s.stage
global.wsc_together = ["Friends", "Dating", "Married"];
global.wsc_stages = ["Nothing you have noticed", "Flirting", "They have kissed", "Lovers"];

// One per week. These are true.
global.wsc_notes = [
	"A male bowerbird builds an elaborate house that no chick will ever live in. It exists to be looked at, by her, once.",
	"Most superb fairywren chicks are not the offspring of the male who feeds them. He feeds them anyway.",
	"On an elephant seal beach a handful of bulls father most of the pups. The rest of the males spend their lives at the edge of the sand.",
	"A dunnock hen may pair with two males at once. If both believe they have a chance, both bring food.",
	"The peacock's tail makes him slower and easier to catch. That he is still alive to show it is the argument.",
	"A cuckoo lays in another bird's nest and leaves. The nest's owner raises what hatches, and works harder for it.",
	"Black swans pair for years. About one cygnet in six still has a different father.",
	"The male emperor penguin holds one egg on his feet for two months in the dark. Staying is also a strategy.",
	"Female fruit flies can store sperm from several males. The contest goes on after the males have left.",
	"Small male cuttlefish slip past a larger guard by displaying the colours of a female. Size is only one answer.",
	"Many red deer stags never sire a calf. The hills are full of the ones who did not.",
	"Every ancestor you have, without one exception, managed it.",
	"The satin bowerbird decorates with anything blue, and steals it from the neighbours when he runs out.",
	"In seahorses it is the male who carries the young. Nobody has found a rule that everything follows.",
	"A jacana hen keeps several males, and each of them sits on a nest.",
	"Albatross pairs dance together for years before they raise their first chick.",
	"A hangingfly brings the female a meal. The bigger the meal, the longer she stays.",
	"Prairie voles pair for life, more or less. Genetic tests are responsible for the \"more or less\".",
	"When sage grouse gather to display, a few males get most of the mates. The others dance just as hard.",
	"Side-blotched lizards come in three throat colours. Each beats one of the others and loses to the third.",
	"A gentoo penguin courts with a pebble. A good pebble is often a stolen one.",
	"A pair of burying beetles will raise a family together on one dead mouse. By beetle standards it is a marriage.",
	"A male fiddler crab waves one huge claw at every female who passes. Most of them keep walking.",
	"Great tits that find each other early in the winter tend to raise more chicks in the spring."
];

// What you see when you follow her. Never graphic: the camera stays outside.
global.wsc_spy = {
	dorian: {
		talk: [
			"Through the gym's front window you watch him correct her grip, two fingers under her wrist. He steps back as soon as she has it. He is very good at stepping back."
		],
		flirt: [
			"He is holding the pads and she is hitting them hard, laughing between rounds. When she misses he catches her glove and keeps it a second too long. She lets him.",
			"He has finished his shift and has not left. They sit on the mats with their shoulders touching, sharing one bottle of water. You have never made her laugh like that."
		],
		kiss: [
			"The gym lights are off, except the one over the ropes. She has her back against the wall and her hands flat on his chest, and she is the one who leans in."
		],
		sex: [
			"The flat above the gym has thin curtains. You see her pull him away from the window by his shirt. You see the shapes become one shape. Then the lamp goes out and you are a man standing in a car park, listening to his own pulse.",
			"He carries her up the last few stairs because she dared him to. The door does not quite close. You hear her say his name in a voice you had hoped was for you."
		]
	},
	victor: {
		talk: [
			"From the plaza you can see the ninth floor. He is standing beside her desk, reading over her shoulder, asking what she thinks. She sits up straighter to answer."
		],
		flirt: [
			"He takes her to the restaurant with no prices on the menu. He listens. When the bill comes he does not look at it, and she notices him not looking.",
			"She comes out to his car to fetch a file. It takes eleven minutes. She is smiling at the pavement when she walks back."
		],
		kiss: [
			"His car is parked where the streetlight has failed. She kisses him as if she is signing something, carefully first and then all at once."
		],
		sex: [
			"The house on the hill is mostly glass. He undoes her necklace, sets it down as though it were worth something, and she turns around to face him. He finds a switch. The glass goes black and shows you only yourself.",
			"You see her shoes on his pale stairs, one, then the other further up. A light moves from the hall to the bedroom. An hour later it is still on."
		]
	},
	eli: {
		talk: [
			"He is tuning up. She asks him about the song and he tells her a story that is probably untrue. She knows it, and pulls up a stool anyway."
		],
		flirt: [
			"He plays the slow one and does not look at anyone else. At the chorus she looks down into her glass, and her ears are pink.",
			"He is teaching her a chord, her fingers under his fingers. It sounds terrible. They are delighted with it."
		],
		kiss: [
			"Behind the Lantern, between the crates, he says something and she stops laughing and kisses him mid-sentence. The guitar slides down the wall and neither of them catches it."
		],
		sex: [
			"His window over the chandlery is open for the heat. A record is playing. You see her bare shoulder, his hand, the curtain breathing in and out. The record ends and nobody gets up to turn it over.",
			"They go up the outside stairs with their shoes in their hands, shushing each other. The light never comes on. You can hear her trying to be quiet, and then not trying."
		]
	},
	jonah: {
		talk: [
			"They have the corner table. She is talking with her hands, and he has let his coffee go cold so as not to interrupt."
		],
		flirt: [
			"He has brought her the book she mentioned a month ago. She presses it to her chest and looks at him in a new way, as if checking something.",
			"They walk the towpath very slowly. Their hands brush, and brush again, and on the third time they stop pretending it is an accident."
		],
		kiss: [
			"She is crying a little on the lock bridge and he is holding her, properly, the way you would like to. She lifts her face. Your oldest friend closes his eyes first."
		],
		sex: [
			"The cottage kitchen is lit up like a stage. He says something and she takes his face in both hands. They leave the kettle screaming on the stove. When he comes back to turn it off he is barefoot, and he is smiling, and he does not see you in the dark.",
			"She knows where he keeps his spare key. You watch her use it. Through the bedroom blind there is one low lamp and two people being very gentle with each other, which is worse."
		]
	}
};
global.wsc_alone = [
	"You follow her for two hours. She buys pears, reads half a chapter on a bench, and goes back to work. You learn that she eats all of the pears.",
	"She sits by herself with a coffee, writing a list. From where you stand you can make out one line: \"talk to him\".",
	"Nothing happens. She stops outside the shop with the small shoes in the window, and stays there for longer than you expect."
];
// Clues while she lives in her own flat
global.wsc_clues_apart = {
	dorian: [
		"Her gym bag is by her door again. That is the fifth time this week.",
		"Dorian says hello to you in the street, very warmly, like a man with a secret."
	],
	victor: [
		"A long grey car is parked outside her building. The engine is still ticking.",
		"There are flowers on her desk, the kind that come with a card. She has put the card in her bag."
	],
	eli: [
		"She is humming something. You know all her songs, and you do not know this one.",
		"There is a plectrum in the bowl where she keeps her keys. She does not play."
	],
	jonah: [
		"Jonah calls you to catch up. He asks about everything except her.",
		"She quotes something funny Jonah said on Tuesday. He told you he was busy on Tuesday."
	]
};
global.wsc_clues = {
	dorian: [
		"She comes in with damp hair and says she showered at the gym. The gym closed at eight.",
		"There is a bruise on her shoulder the size of a thumb. \"Boxing,\" she says, quite happily."
	],
	victor: [
		"A new necklace. \"It was in the sale.\" You have never seen a sale look like that.",
		"Her phone lights up at midnight. \"V: Sleep well.\" She turns it over without hurrying."
	],
	eli: [
		"She is humming something in the shower. You do not know it, and you know all her songs.",
		"There is a plectrum in the washing machine. Neither of you plays."
	],
	jonah: [
		"Jonah calls you to catch up. He asks about everything except her.",
		"She quotes something funny Jonah said on Tuesday. She told you she had not seen him since Sunday."
	]
};

// Endings
global.wsc_ending_ids = [
	"dynasty",
	"chose_you",
	"watched_won",
	"elsewhere",
	"branch",
	"gift",
	"accepted",
	"cuckoo",
	"replaced",
	"content",
	"passive",
	"tried",
	"alone",
	"friend"
];
global.wsc_endings = {
	dynasty: {
		title: "The founder",
		text: "More than one cradle, in more than one house. Selection has no opinion about how you managed it. It only counts, and it has counted you more than once."
	},
	chose_you: {
		title: "She chose you",
		text1: "In the spring there is a baby with your father's ridiculous ears. {her} still has her own flat, and nobody can find anything in either place. You carry the baby along your hall at five in the morning, past the photographs, one by one. \"This is everybody,\" you are saying. \"Everybody, look.\"",
		text: "In the spring there is a baby with your father's ridiculous ears. {her} finds you in the hall at five in the morning, holding it up to the photographs one by one. \"This is everybody,\" you are saying. \"Everybody, look.\""
	},
	watched_won: {
		title: "Watched, and won",
		text: "You opened the door, you saw everything, and when the counting was done the child was yours. {her} says she always knew it would be. She did not, and neither did you, and neither of you has ever felt so awake."
	},
	elsewhere: {
		title: "Your blood, his house",
		text: "The child is yours. The house it grows up in is not. On alternate Sundays somebody small with your eyes shows you a drawing of a family, and you count the people in it."
	},
	branch: {
		title: "A branch off the trunk",
		text: "It was not the way the men in the photographs did it, as far as they ever admitted. But there is a child, and the line goes on, by a side door."
	},
	gift: {
		title: "You chose him",
		text: "You had the chance and you gave it away, with your eyes open. The child has {r}'s mouth. {her} watches you warm the bottle at three in the morning, and has never loved anyone so much or understood them so little. The line of {line} ends with a man who is, against all biology, content."
	},
	accepted: {
		title: "The willing nest",
		text: "It is {r}'s, and everybody at the table knows it. The child has your surname, your bad jokes, and none of your blood. The photographs in the hall have nothing to say about that, so you hang a new one."
	},
	cuckoo: {
		title: "The cuckoo",
		text: "It is a beautiful baby. Everyone says so. Ines says so and then looks at the floor. In a certain light it looks just like {r}. You get up at three, and at five. You work harder than any of them."
	},
	replaced: {
		title: "Selected against",
		text0: "She has {r}'s child in the spring. You send a card. You see the pram outside the café, and she waves, because you are friends. There is nothing wrong with you. There was only somebody else.",
		text: "She is with {r}, and by spring there are three of them. You see the pram outside the café. There is nothing wrong with you. There was only somebody else."
	},
	content: {
		title: "The last of the line",
		text: "You let it end. No accident, no failure: you were handed three hundred years, and you put them down. You take the photographs out of the hall and there is much more light."
	},
	passive: {
		title: "The edge of the sand",
		text: "It all happened, and you were near it. Most males of most species end exactly like this, and nobody writes about them. The boats go out. You have a biscuit."
	},
	tried: {
		title: "So close",
		text1: "She is yours, as far as anybody is anybody's, and there is no child. Some lines need longer than you gave this one. {her} is asleep on your sofa with a book on her face. There is still time, she always says. There always was.",
		text: "You did nearly everything right, and it did not take. That is most of natural selection: not a judgement, only a coin, thrown a great many times. {her} takes your hand. The calendar in the cupboard has another month in it."
	},
	alone: {
		title: "Two suitcases",
		title0: "Somebody else's arm",
		text0: "There is no child, and she is on somebody else's arm. In the hall, the photographs stop where they stopped. You make eggs in the good pan, for one.",
		text1: "There is no child, and she does not ring any more. In the hall, the photographs stop where they stopped. You make eggs in the good pan, for one.",
		text: "There is no child, and there is no {her}. In the hall, the photographs stop where they stopped. You make eggs in the good pan, for one."
	},
	friend: {
		title: "A very good friend",
		text: "You are a very good friend to {her}. Everybody says so. She tells you about the others, and you listen, and you are good at it. In the hall there is a space on the wall where the next photograph would go."
	}
};

// Time with the side characters: getting closer, being careful, trying, pregnant, and the ending.
global.wsc_side_text = {
	tess: {
		time: [
			"You hold things while Tess glues them. She talks about her divorce as if it were a badly built chair.",
			"Tess teaches you to cut a dovetail. Yours looks like a bite mark. She keeps it on the shelf.",
			"She shows you the cot she is making. \"It's a commission,\" she says. It is not a commission."
		],
		careful: "It is friendly, slightly businesslike, and then for a moment not businesslike at all. Tess finds a wood shaving in your hair and keeps it.",
		trying: "It is friendly, slightly businesslike, and then for a moment not businesslike at all. Tess finds a wood shaving in your hair and keeps it.",
		pregnant: "Tess puts your hand flat on her stomach, briefly, like somebody checking a joint for level. \"Good work,\" she says.",
		ending: "Tess's cot is finished. It was never a commission. You are allowed to visit on Sundays, and bring wood."
	},
	noor: {
		time: [
			"Noor slides you something green. \"It hasn't got a name,\" she says. \"Neither will you, after two.\"",
			"You make Noor laugh in the middle of a pour. She charges you for the spillage.",
			"She does her impressions of the regulars. Then she does you. It is devastating."
		],
		careful: "Noor is careful, and tells you so. The jukebox plays to an empty room.",
		trying: "\"I didn't bring anything,\" says Noor, against your neck. \"Do you mind?\" The jukebox plays to an empty room.",
		pregnant: "Noor is drinking ginger beer and winning at darts. \"Friday,\" she says, patting herself. \"I may have planned past Friday.\"",
		ending: "Noor has put a high chair at the end of the bar. The regulars are learning to swear quietly."
	},
	ines: {
		time: [
			"Ines cross-examines you about your week and finds two inconsistencies.",
			"You talk about work, and then about why she really left her husband. She looks surprised that she has told you.",
			"She insists on paying. \"Conflict of interest,\" she says, not looking at you."
		],
		careful: "Ines puts her watch on the bedside table, face up. She is careful about everything, even this.",
		trying: "Ines puts her watch on the bedside table, face down. \"I don't want to be careful,\" she says. \"Just once I would like not to be careful.\"",
		pregnant: "Ines has already drafted three versions of how to say it. She rests her head on your shoulder. \"None of them are any good,\" she says.",
		ending: "Ines tells people the truth in one sentence and lets them deal with it. The baby has your frown, and wins every argument."
	}
};
