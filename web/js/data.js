// Cast, places and the short text tables. Everyone in this game is an adult.
(function (W) {
  W.TRAITS = {
    body: { name: 'Body', note: 'Strength and health. Also raises your fertility.' },
    charm: { name: 'Charm', note: 'Wit, nerve, being good company.' },
    status: { name: 'Status', note: 'Money, standing, a future that looks solid.' },
    care: { name: 'Care', note: 'Attention. Noticing, and acting on it.' }
  };

  W.ORIGINS = {
    grafter: { name: 'The grafter', note: 'You lift things for a living. Strong body.', boost: 'body' },
    charmer: { name: 'The charmer', note: 'You talk your way in, and usually out.', boost: 'charm' },
    climber: { name: 'The climber', note: 'Good job, better suit, extra savings.', boost: 'status', money: 250 },
    keeper: { name: 'The keeper', note: 'You remember birthdays. People lean on you.', boost: 'care' }
  };

  W.PRESSURE = {
    gentle: { name: 'Gentle', note: 'Rivals are slow to act.', k: 0.7 },
    standard: { name: 'Standard', note: 'Standing still costs you.', k: 1 },
    ruthless: { name: 'Ruthless', note: 'They want this as much as you do.', k: 1.7 }
  };

  W.LENGTHS = {
    28: { name: '28 days', note: 'One cycle, one real chance.' },
    56: { name: '56 days', note: 'Two cycles. The intended length.' },
    84: { name: '84 days', note: 'Three cycles and a long siege.' }
  };

  W.HER_AGE = 28;
  W.YOU_AGE = 31;

  W.RIVALS = {
    dorian: { name: 'Dorian', full: 'Dorian Kade', age: 33, trait: 'body', place: 'gym', job: 'Owns the gym',
      bio: 'Built like the reason other men go home early. Remembers every member\'s name.',
      traits: { body: 80, charm: 48, status: 45, care: 36 }, his: 'the flat above the gym' },
    victor: { name: 'Victor', full: 'Victor Lang', age: 44, trait: 'status', place: 'office', job: 'Her director',
      bio: 'Never raises his voice. Has never had to. Two houses, no children, and lately he mentions it.',
      traits: { body: 42, charm: 50, status: 84, care: 34 }, his: 'the house on the hill' },
    eli: { name: 'Eli', full: 'Eli Sorrel', age: 27, trait: 'charm', place: 'bar', job: 'Plays the Lantern',
      bio: 'Sings three nights a week as if to one person. Everyone in the room thinks it is them.',
      traits: { body: 46, charm: 82, status: 26, care: 46 }, his: 'the room over the chandlery' },
    jonah: { name: 'Jonah', full: 'Jonah Reed', age: 31, trait: 'care', place: 'cafe', job: 'Your oldest friend',
      bio: 'He helped you both move in. He asks her how she is, and then waits for the answer.',
      traits: { body: 45, charm: 42, status: 42, care: 80 }, his: 'the cottage by the locks' }
  };

  // intimateAt: closeness for the offer. tryAt: closeness at which she wants a child from it.
  W.SIDE = {
    tess: { name: 'Tess', full: 'Tess Arden', age: 36, place: 'nextdoor', job: 'Furniture maker, next door',
      bio: 'Divorced, unbothered, and planning to have a child on her own terms. She is only missing one ingredient.',
      weights: { care: .45, body: .25, status: .2, charm: .1 }, intimateAt: 55, tryAt: 55, risk: .12 },
    noor: { name: 'Noor', full: 'Noor Haddad', age: 30, place: 'bar', job: 'Runs the Lantern',
      bio: 'Pours, listens, and beats you at darts. Says she never plans further than Friday.',
      weights: { charm: .45, care: .2, body: .25, status: .1 }, intimateAt: 60, tryAt: 78, risk: .16 },
    ines: { name: 'Ines', full: 'Ines Caro', age: 32, place: 'cafe', job: '{her}\'s best friend',
      bio: 'A lawyer who hears what you leave out. She knows all of {her}\'s secrets and is tired of keeping them.',
      weights: { status: .4, care: .3, charm: .2, body: .1 }, intimateAt: 68, tryAt: 80, risk: .32 }
  };

  W.PLACES = {
    home: 'Home', office: 'The office', gym: 'Kade\'s Gym', bar: 'The Lantern', cafe: 'The Lock Café',
    market: 'The market', nextdoor: 'Next door', work: 'Your work', his: 'His place', out: 'Out in town'
  };
  W.PHASES = ['Morning', 'Afternoon', 'Evening'];
  W.DAYS = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  W.WEEK = [
    ['office', 'office', 'gym'], ['office', 'office', 'home'], ['office', 'cafe', 'home'],
    ['office', 'office', 'bar'], ['office', 'office', 'home'], ['gym', 'market', 'bar'], ['home', 'cafe', 'home']
  ];
  W.MEET = { office: ['victor', .4], gym: ['dorian', .85], bar: ['eli', .85], cafe: ['jonah', .85] };
  W.LIES = ['Working late', 'Drinks with Ines', 'Dinner with her sister', 'A class in town', 'A long walk, on her own'];
  W.STAGES = ['Nothing you have noticed', 'Flirting', 'They have kissed', 'Lovers'];

  // One per week. These are true.
  W.NOTES = [
    'A male bowerbird builds an elaborate house that no chick will ever live in. It exists to be looked at, by her, once.',
    'Most superb fairywren chicks are not the offspring of the male who feeds them. He feeds them anyway.',
    'On an elephant seal beach a handful of bulls father most of the pups. The rest of the males spend their lives at the edge of the sand.',
    'A dunnock hen may pair with two males at once. If both believe they have a chance, both bring food.',
    'The peacock\'s tail makes him slower and easier to catch. That he is still alive to show it is the argument.',
    'A cuckoo lays in another bird\'s nest and leaves. The nest\'s owner raises what hatches, and works harder for it.',
    'Black swans pair for years. About one cygnet in six still has a different father.',
    'The male emperor penguin holds one egg on his feet for two months in the dark. Staying is also a strategy.',
    'Female fruit flies can store sperm from several males. The contest goes on after the males have left.',
    'Small male cuttlefish slip past a larger guard by displaying the colours of a female. Size is only one answer.',
    'Many red deer stags never sire a calf. The hills are full of the ones who did not.',
    'Every ancestor you have, without one exception, managed it.'
  ];

  // What you see when you follow her. Never graphic: the camera stays outside.
  W.SPY = {
    dorian: {
      talk: ['Through the gym\'s front window you watch him correct her grip, two fingers under her wrist. He steps back as soon as she has it. He is very good at stepping back.'],
      flirt: ['He is holding the pads and she is hitting them hard, laughing between rounds. When she misses he catches her glove and keeps it a second too long. She lets him.',
        'He has finished his shift and has not left. They sit on the mats with their shoulders touching, sharing one bottle of water. She has not laughed like that at home this week.'],
      kiss: ['The gym lights are off, except the one over the ropes. She has her back against the wall and her hands flat on his chest, and she is the one who leans in.'],
      sex: ['The flat above the gym has thin curtains. You see her pull him away from the window by his shirt. You see the shapes become one shape. Then the lamp goes out and you are a man standing in a car park, listening to his own pulse.',
        'He carries her up the last few stairs because she dared him to. The door does not quite close. You hear her say his name in a voice you had thought was yours.']
    },
    victor: {
      talk: ['From the plaza you can see the ninth floor. He is standing beside her desk, reading over her shoulder, asking what she thinks. She sits up straighter to answer.'],
      flirt: ['He takes her to the restaurant with no prices on the menu. He listens. When the bill comes he does not look at it, and she notices him not looking.',
        'She comes out to his car to fetch a file. It takes eleven minutes. She is smiling at the pavement when she walks back.'],
      kiss: ['His car is parked where the streetlight has failed. She kisses him as if she is signing something, carefully first and then all at once.'],
      sex: ['The house on the hill is mostly glass. He undoes her necklace, sets it down as though it were worth something, and she turns around to face him. He finds a switch. The glass goes black and shows you only yourself.',
        'You see her shoes on his pale stairs, one, then the other further up. A light moves from the hall to the bedroom. An hour later it is still on.']
    },
    eli: {
      talk: ['He is tuning up. She asks him about the song and he tells her a story that is probably untrue. She knows it, and pulls up a stool anyway.'],
      flirt: ['He plays the slow one and does not look at anyone else. At the chorus she looks down into her glass, and her ears are pink.',
        'He is teaching her a chord, her fingers under his fingers. It sounds terrible. They are delighted with it.'],
      kiss: ['Behind the Lantern, between the crates, he says something and she stops laughing and kisses him mid-sentence. The guitar slides down the wall and neither of them catches it.'],
      sex: ['His window over the chandlery is open for the heat. A record is playing. You see her bare shoulder, his hand, the curtain breathing in and out. The record ends and nobody gets up to turn it over.',
        'They go up the outside stairs with their shoes in their hands, shushing each other. The light never comes on. You can hear her trying to be quiet, and then not trying.']
    },
    jonah: {
      talk: ['They have the corner table. She is talking with her hands, and he has let his coffee go cold so as not to interrupt.'],
      flirt: ['He has brought her the book she mentioned a month ago. She presses it to her chest and looks at him in a new way, as if checking something.',
        'They walk the towpath very slowly. Their hands brush, and brush again, and on the third time they stop pretending it is an accident.'],
      kiss: ['She is crying a little on the lock bridge and he is holding her, properly, the way you should have. She lifts her face. Your oldest friend closes his eyes first.'],
      sex: ['The cottage kitchen is lit up like a stage. He says something and she takes his face in both hands. They leave the kettle screaming on the stove. When he comes back to turn it off he is barefoot, and he is smiling, and he does not see you in the dark.',
        'She knows where he keeps his spare key. You watch her use it. Through the bedroom blind there is one low lamp and two people being very gentle with each other, which is worse.']
    }
  };
  W.ALONE = [
    'You follow her for two hours. She buys pears, reads half a chapter on a bench, and goes back to work. You learn that she eats the pears before she gets home.',
    'She sits by herself with a coffee, writing a list. From where you stand you can make out one line: "talk to him".',
    'Nothing happens. She stops outside the shop with the small shoes in the window, and stays there for longer than you expect.'
  ];
  W.CLUES = {
    dorian: ['She comes in with damp hair and says she showered at the gym. The gym closed at eight.', 'There is a bruise on her shoulder the size of a thumb. "Boxing," she says, quite happily.'],
    victor: ['A new necklace. "It was in the sale." You have never seen a sale look like that.', 'Her phone lights up at midnight. "V: Sleep well." She turns it over without hurrying.'],
    eli: ['She is humming something in the shower. You do not know it, and you know all her songs.', 'There is a plectrum in the washing machine. Neither of you plays.'],
    jonah: ['Jonah calls you to catch up. He asks about everything except her.', 'She quotes something funny Jonah said on Tuesday. She told you she had not seen him since Sunday.']
  };
})(globalThis.WSC = globalThis.WSC || {});
