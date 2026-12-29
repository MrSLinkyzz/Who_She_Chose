// Rules of the game. No DOM in here: state is plain JSON, so it saves, loads and tests in Node.
(function (W) {
  const RID = Object.keys(W.RIVALS), WID = Object.keys(W.SIDE);
  const clamp = (v, a = 0, b = 100) => Math.max(a, Math.min(b, v));

  // ----- Random numbers, seeded so that a run can be repeated -----
  function rnd(s) {
    s.rng = (s.rng + 0x6D2B79F5) | 0;
    let t = Math.imul(s.rng ^ (s.rng >>> 15), 1 | s.rng);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  }
  const pick = (s, a) => a[Math.floor(rnd(s) * a.length)];
  const between = (s, a, b) => a + Math.floor(rnd(s) * (b - a + 1));

  // ----- Setup -----
  W.newGame = function (o = {}) {
    const s = {
      v: 1, rng: (o.seed ?? Math.floor(Math.random() * 2 ** 31)) | 0,
      name: o.name || 'Adam', line: o.line || 'Vale', herName: o.her || 'Mara',
      length: W.LENGTHS[o.length] ? +o.length : 56, pressure: W.PRESSURE[o.pressure] ? o.pressure : 'standard',
      day: 1, phase: 0, energy: 100, money: 300,
      you: { body: 40, charm: 40, status: 38, care: 40 },
      bond: 58, trust: 50, taste: 0, suspicion: 0,
      her: { bond: 0, cycleKnown: false, encounters: [], preg: null, weights: {}, wants: [] },
      women: {}, rivals: {}, open: false, terms: null, yielded: null, gone: null, goneSince: 0,
      flags: {}, seen: {}, effort: 0, idle: 0, lastTouch: 1, lastLove: 0, boost: 0, vitamins: 0,
      watched: 0, love: 0, plan: [], queue: [], hold: false, last: null, log: [], over: null
    };
    const og = W.ORIGINS[o.origin] || W.ORIGINS.keeper;
    s.you[og.boost] += 18; s.money += og.money || 0;
    // What she is drawn to is dealt fresh every game.
    const order = Object.keys(W.TRAITS).map(t => [rnd(s), t]).sort((a, b) => a[0] - b[0]).map(x => x[1]);
    [.4, .28, .2, .12].forEach((w, i) => { s.her.weights[order[i]] = w; });
    s.her.ov = between(s, 10, 18);
    for (const id of WID) s.women[id] = { bond: 18, on: false, preg: null, encounters: [], ov: between(s, 5, 26) };
    for (const id of RID) s.rivals[id] = { traits: { ...W.RIVALS[id].traits }, heat: between(s, 4, 14), known: 0, deter: 0, firsts: 0 };
    makePlan(s);
    push(s, 'opening');
    return s;
  };

  // ----- Text -----
  W.say = (s, t, arg) => String(t).replace(/\{(\w+)\}/g, (m, k) =>
    k === 'her' ? s.herName : k === 'you' ? s.name : k === 'line' ? s.line
      : k === 'r' && W.RIVALS[arg] ? W.RIVALS[arg].name : k === 'w' && W.SIDE[arg] ? W.SIDE[arg].name : m);
  function note(s, t) { s.log.push({ d: s.day, p: s.phase, t }); if (s.log.length > 120) s.log.shift(); }
  function push(s, id, arg, text) { s.queue.push({ id, arg: arg ?? null, text: text || null }); }
  W.push = push;

  // ----- Measures -----
  W.attraction = (weights, traits) => Object.keys(weights).reduce((a, t) => a + weights[t] * traits[t], 0);
  W.yourPull = s => W.attraction(s.her.weights, s.you);
  W.rivalPull = (s, r) => W.attraction(s.her.weights, s.rivals[r].traits);
  W.stage = h => h >= 65 ? 3 : h >= 50 ? 2 : h >= 25 ? 1 : 0;
  W.topRival = s => RID.reduce((a, b) => s.rivals[b].heat > s.rivals[a].heat ? b : a);
  W.available = (s, r) => s.rivals[r].deter <= 0;
  W.herHome = s => !s.gone && s.plan[s.phase] && s.plan[s.phase].place === 'home' && !s.plan[s.phase].r;
  W.fertile = (s, w) => { const d = w.ov - s.day; return d >= 0 && d <= 5; };
  W.weekday = s => (s.day - 1) % 7;

  // ----- Effects -----
  W.addHeat = function (s, r, n) {
    const x = s.rivals[r]; x.heat = clamp(x.heat + n);
    // Outside an open arrangement she only ever gets serious about two men.
    if (!s.open) {
      const rank = RID.slice().sort((a, b) => s.rivals[b].heat - s.rivals[a].heat).indexOf(r);
      if (rank > 1) x.heat = Math.min(x.heat, 49);
    }
  };
  W.learn = function (s, r) { const x = s.rivals[r]; x.known = Math.max(x.known, W.stage(x.heat)); };
  W.fx = function (s, f) {
    if (!f) return;
    for (const k of ['trust', 'taste', 'suspicion', 'energy']) if (f[k]) s[k] = clamp(s[k] + f[k]);
    // Closeness is easy to lose and gets harder to add to.
    if (f.bond) s.bond = clamp(s.bond + (f.bond > 0 ? f.bond * clamp(1.25 - s.bond / 90, .15, 1) : f.bond));
    if (f.money) s.money = Math.max(0, s.money + f.money);
    for (const k in W.TRAITS) if (f[k]) s.you[k] = clamp(s.you[k] + f[k]);
    for (const r in f.heat || {}) W.addHeat(s, r, f.heat[r]);
    for (const w in f.side || {}) s.women[w].bond = clamp(s.women[w].bond + f.side[w]);
    for (const r in f.deter || {}) s.rivals[r].deter = Math.max(s.rivals[r].deter, f.deter[r]);
  };
  const train = (s, t, n) => { const g = n * (1 - s.you[t] / 112); s.you[t] = clamp(s.you[t] + g); return g; };
  W.odds = (s, c) => clamp(.5 + (s.you[c.trait] - c.dc) / 60, .08, .94);
  const contest = (s, r, t) => clamp(.5 + (s.you[t] - s.rivals[r].traits[t]) / 70, .1, .9);

  // ----- Conception -----
  // Nobody conceives on the night itself. Each encounter is stored, and on ovulation day the
  // last five days compete: timing, fertility and who she wants each count.
  const RECENCY = [.65, 1, .85, .55, .3, .12];
  W.virility = s => clamp(.5 + s.you.body / 330 + s.energy / 600 + (s.vitamins > 0 ? .12 : 0) + (s.boost > 0 ? .18 : 0)
    - (s.lastLove && s.day - s.lastLove === 1 ? .08 : 0), .2, 1.15);
  function resolveCycle(s, w, bias) {
    if (s.day < w.ov) return;
    if (!w.preg) {
      const pool = w.encounters.map(e => ({ by: e.by, p: .55 * (RECENCY[w.ov - e.day] || 0) * e.v * bias(e.by) })).filter(e => e.p > 0);
      const none = pool.reduce((a, e) => a * (1 - clamp(e.p, 0, .9)), 1);
      if (rnd(s) > none) {
        let x = rnd(s) * pool.reduce((a, e) => a + e.p, 0), by = pool[pool.length - 1].by;
        for (const e of pool) { x -= e.p; if (x <= 0) { by = e.by; break; } }
        w.preg = { by, day: s.day, known: false, tested: false, men: [...new Set(pool.map(e => e.by))] };
      }
    }
    w.ov += 28 + between(s, -1, 1); w.encounters = [];
  }

  // ----- Her week -----
  function makePlan(s) {
    const base = W.WEEK[W.weekday(s)];
    s.plan = base.map((place, i) => {
      const m = W.MEET[place];
      const r = m && W.available(s, m[0]) && rnd(s) < m[1] ? m[0] : null;
      return { place, said: W.PLACES[place], r, secret: false };
    });
    const lover = RID.filter(r => W.available(s, r) && s.rivals[r].heat >= 50).sort((a, b) => s.rivals[b].heat - s.rivals[a].heat);
    if (s.gone) {
      const w = W.RIVALS[s.gone] && W.available(s, s.gone) ? s.gone : null;
      s.plan = s.plan.map(p => p.place === 'home' ? { place: 'his', said: null, r: w, secret: true } : p);
      return;
    }
    for (const r of lover) {
      const guarded = s.open && s.terms === 'window' && W.fertile(s, s.her) && !s.her.preg;
      let p = (s.rivals[r].heat - 36) / 135 + (s.open ? .12 : 0) + (W.fertile(s, s.her) ? .08 : 0) - s.bond / 700;
      if (guarded) p = rnd(s) < .4 + s.trust / 170 ? 0 : p;
      if (rnd(s) < p) {
        const i = W.weekday(s) > 4 && rnd(s) < .35 ? 1 : 2;
        s.plan[i] = { place: 'his', said: s.open ? 'With ' + W.RIVALS[r].name + ', at ' + W.RIVALS[r].his : pick(s, W.LIES), r, secret: true };
        break;
      }
    }
  }

  W.comeHome = function (s) { s.gone = null; s.goneSince = 0; const now = s.phase; makePlan(s); s.plan[now] = { place: 'home', said: W.PLACES.home, r: null, secret: false }; };

  // What will happen between her and him in this part of the day.
  function outcome(s, p) {
    if (p.kind) return p.kind;
    const h = s.rivals[p.r].heat, st = W.stage(h);
    if (st === 3 && p.secret) p.kind = rnd(s) < .35 + (h - 65) / 60 ? 'sex' : 'kiss';
    else p.kind = ['talk', 'flirt', 'kiss', 'kiss'][st];
    return p.kind;
  }
  function meet(s, p) {
    const r = p.r, x = s.rivals[r], kind = outcome(s, p);
    const gap = W.rivalPull(s, r) - (W.yourPull(s) + (s.bond - 50) * .22);
    let gain = clamp(3 + gap / 8, .2, 5.6) * W.PRESSURE[s.pressure].k;
    if (s.her.preg && s.her.preg.known) gain *= .5;
    W.addHeat(s, r, gain);
    if (kind !== 'sex') return;
    s.love++;
    if (s.her.preg) return;
    let bare;
    if (s.yielded === r || s.terms === 'none') bare = .9;
    else if (s.terms === 'careful') bare = clamp(.4 - s.trust / 250 + (x.heat - 80) / 100, .03, .5);
    else bare = clamp(.25 + (x.heat - 65) / 45, .2, .9);
    if (rnd(s) < bare) s.her.encounters.push({ by: r, day: s.day, v: .72 + x.traits.body / 500 });
  }

  // ----- Scene outcomes that need logic -----
  W.fxWatch = function (s, r) {
    const p = s.plan[s.phase], k = outcome(s, p);
    W.learn(s, r); s.watched++;
    const hot = k === 'sex' ? 11 : k === 'kiss' ? 8 : 4;
    W.fx(s, { taste: hot }); if (k === 'sex' || k === 'kiss') s.boost = 2;
    if (k === 'talk') return 'You stay for all of it, and there is not much of it. Two people talk, and one of them goes home. You catch yourself being very slightly disappointed.';
    if (k === 'flirt') return s.taste < 25 ? 'You watch her be charming for somebody else. You had forgotten what it looks like from the outside.' : 'Nothing has happened, and you can see exactly how it is going to. You would not have missed it.';
    return s.taste < 25 ? 'You mean to look away, and then it is much later and your hands are cold. You are ashamed, and wide awake. You walk home fast.'
      : s.taste < 60 ? 'You stay until there is nothing more to see. It hurts in the same place it always hurts, and you have stopped pretending that hurting is all it does.'
        : 'You know the good spot by now, and the way her shoulders go when she stops thinking. You could draw it. You walk home lit up like a wire.';
  };
  W.fxBreakUp = function (s, r) {
    const p = s.plan[s.phase], k = outcome(s, p); W.learn(s, r);
    p.r = null; p.kind = null;
    W.fx(s, { suspicion: 25, trust: -7, bond: s.bond > 55 ? 2 : -4, deter: { [r]: k === 'talk' ? 2 : 6 } }); W.addHeat(s, r, k === 'talk' ? 2 : -9);
    if (k === 'talk') return 'You arrive like a policeman at a conversation about parking. ' + W.RIVALS[r].name + ' offers you a chair. {her} looks at you as if you had a fever.';
    return 'You say her name. It is a small sound and it stops everything. ' + W.RIVALS[r].name + ' steps back with his hands open. {her} comes home with you, a metre apart, and neither of you says a word until the door is shut. Then you say all of them.';
  };
  W.fxDemand = function (s, r) {
    const x = s.rivals[r]; W.learn(s, r);
    if (rnd(s) < clamp(.5 + (s.bond + W.yourPull(s) - x.heat - 45) / 90, .08, .92)) {
      W.addHeat(s, r, -34); W.fx(s, { bond: -3, deter: { [r]: 12 } });
      return 'She is silent for so long that you hear the fridge switch off. "All right," she says. "It\'s done. But don\'t ask me to say that it was nothing." She rings him from the garden. It takes four minutes.';
    }
    W.fx(s, { bond: -11, trust: -6 }); W.addHeat(s, r, 6);
    return '"You don\'t get to notice me now," {her} says, "just because somebody else did." She sleeps on the sofa. You both know that you have just made it easier for her.';
  };
  W.fxForgive = function (s, r) {
    W.learn(s, r); W.addHeat(s, r, -11); W.fx(s, { trust: 11, bond: 6, taste: 3 });
    return 'You had a speech, and you do not use it. "I know," you say. "I\'m still here." She puts both hands over her face. Later, in the dark, she tells you some of it. You ask only one question, and it is not the one she expected.';
  };
  W.fxConfess = function (s, r) {
    W.learn(s, r);
    if (s.trust + s.taste + s.bond / 2 >= 88) {
      push(s, 'terms');
      return 'So you tell her. You tell her where you stood, what you saw, and what it did to you. {her} listens with her head on one side. "All this time," she says, "I thought you hadn\'t noticed. And you were noticing more than anybody."';
    }
    W.fx(s, { taste: 5, trust: 4, bond: -3 });
    return '"You want to what?" says {her}. It is not disgust, exactly. She needs to trust you more before she can hear this, and she goes to bed with the light on.';
  };
  W.fxAskWhose = function (s) {
    const p = s.her.preg, sure = p.men.length === 1;
    if (s.trust >= 55 || s.open) {
      if (sure) { p.tested = true; W.fx(s, { trust: 5 }); return p.by === 'you' ? '"Yours," she says at once. "I can count. There wasn\'t anybody else, not then." Three hundred years let out a breath.' : '"' + W.RIVALS[p.by].name + '\'s," she says. She does not look away while she says it, and you will always give her that.'; }
      W.fx(s, { trust: 4 }); return '"I don\'t know," says {her}. "That\'s the truth. It could be one of ' + ['nought', 'one', 'two', 'three', 'four', 'five'][p.men.length] + '." There is a clinic on Harbour Street, if you want a certain answer.';
    }
    W.fx(s, { bond: -6 }); return '"Yours," says {her}, a little too fast. There is a clinic on Harbour Street, if you want a certain answer.';
  };
  W.fxTellResult = function (s) {
    if (s.her.preg.by === 'you') { W.fx(s, { bond: 9, trust: 6 }); return '{her} reads it twice. Then she puts it under the magnet on the fridge, as if it were a school prize.'; }
    W.fx(s, { bond: s.taste >= 40 ? 6 : -4, trust: 14 }); return '"I think I knew," she says. She waits for you to shout. You do not, and the waiting goes on for a long time, and turns into something else.';
  };
  W.fxLeave = function (s) { const r = W.topRival(s); s.gone = s.rivals[r].heat >= 50 ? r : 'alone'; s.goneSince = s.day; s.open = false; s.terms = null; W.learn(s, r); makePlan(s); };

  // ----- Actions -----
  // where: heading, cost: energy, money, on: phases, free: does not use up time.
  const wkd = s => W.weekday(s) < 5;
  const A = W.ACTIONS = [];
  const act = (id, where, label, hint, o) => A.push(Object.assign({ id, where, label, hint, cost: 0, money: 0, on: [0, 1, 2], if: () => true }, o));

  act('love', 'home', 'Take her to bed', 'Your chance at an heir', { cost: 18, on: [2], if: W.herHome, run(s) {
    const top = s.rivals[W.topRival(s)].heat;
    const p = clamp(.42 + s.bond / 190 + (W.yourPull(s) - 42) / 130 - top / 420 + (s.boost > 0 ? .08 : 0), .08, .96);
    s.lastTouch = s.day;
    if (rnd(s) > p) { W.fx(s, { bond: 1 }); return pick(s, ['"Not tonight," {her} says, and means it kindly. You read beside her until she falls asleep on your arm.', 'She kisses you like somebody closing a book at a good place to stop. "Tomorrow," she says.']); }
    if (!s.her.preg) s.her.encounters.push({ by: 'you', day: s.day, v: W.virility(s) });
    s.lastLove = s.day; W.fx(s, { bond: 3 });
    if (s.boost > 0) return 'There is something in you tonight that was not there last month. {her} feels it, and pulls back to look at you. "Where did you come from?" she says. You do not tell her. You turn off the lamp.';
    return pick(s, ['She meets you halfway across the room. The lamp goes over and nobody picks it up. Afterwards she lies with her head on your chest, listening to whatever is in there.', 'It is slow and familiar, and then all at once it is not familiar at all. "Hello," she says afterwards, as if you had been away.', 'You leave a trail of clothes up the stairs like a bad detective story. She laughs until you give her a reason to stop.']);
  } });
  act('talk', 'home', 'Talk with her', 'Learn what she wants', { cost: 8, if: W.herHome, run(s) {
    s.lastTouch = s.day; W.fx(s, { bond: 3 + s.you.care / 40, trust: 3 });
    const order = Object.entries(s.her.weights).sort((a, b) => b[1] - a[1]).map(x => x[0]);
    const n = s.her.wants.length;
    if (n < 2) {
      s.her.wants.push(order[n]);
      return ({ body: 'She tells you about a man on a ferry who lifted a stranger\'s motorbike off a child. She has told you before. Her eyes still go wide at the same part.', charm: 'She tells you what she missed when she was with the last one: being surprised. "He was so sensible," she says. "I used to laugh on my own."', status: 'She talks about her mother counting coins on the kitchen table. "I never want to be frightened of the post," she says.', care: '"Do you know what I like?" she says. "When somebody remembers. Not flowers. When I say a thing once and somebody remembers it."' })[order[n]]
        + (n ? ' That matters to her as well: ' : ' You think that is the thing she is drawn to most: ') + W.TRAITS[order[n]].name.toLowerCase() + '.';
    }
    if (!s.her.cycleKnown) { s.her.cycleKnown = true; return 'She shows you the calendar on the inside of the bathroom cupboard, with the days ringed in pencil. "There," says {her}. "Now you can\'t say you didn\'t know."'; }
    return pick(s, ['You talk about nothing for two hours. It is the best nothing you have had in weeks.', 'She tells you about her day, and you ask the second question, the one after "how was it".', 'You argue happily about names. She hates all of yours.']);
  } });
  act('cook', 'home', 'Cook for her', 'Bond and care', { cost: 12, money: 15, on: [2], if: W.herHome, run(s) { s.lastTouch = s.day; train(s, 'care', 3); W.fx(s, { bond: 4 + s.you.care / 30 }); return pick(s, ['You make the thing with the lemons. She eats standing up, straight from the pan, and that is a compliment.', 'You have remembered that she hates coriander. She notices. She does not say so, but she does the washing-up.']); } });
  act('date', 'home', 'Take her out', 'A big night, if you can pay', { cost: 16, money: 70, on: [2], if: W.herHome, run(s) { s.lastTouch = s.day; train(s, 'charm', 2); W.fx(s, { bond: 6 + s.you.charm / 22 }); W.addHeat(s, W.topRival(s), -3); return pick(s, ['You take her to the place on the pier and she has two desserts. Walking back, she puts her cold hand in your pocket and leaves it there.', 'You get lost on purpose and find a bar with a terrible band. {her} dances with a retired postman. She keeps looking to see if you are looking.']); } });
  act('rest', 'home', 'Rest', 'Recover energy', { run(s) { W.fx(s, { energy: 34 }); return pick(s, ['You lie down for ten minutes and wake up in another part of the day.', 'You do nothing, thoroughly.']); } });
  act('phone', 'home', 'Look at her phone', 'See who she is close to. She may catch you', { cost: 5, on: [0, 2], if: s => W.herHome(s) && !s.open, run(s) {
    if (rnd(s) < .2 + s.suspicion / 220) { W.fx(s, { trust: -12, suspicion: 22, bond: -4 }); return '"Find anything?" says {her} from the doorway. She holds her hand out for it. She changes the code while you watch.'; }
    W.fx(s, { suspicion: 6 }); const r = W.topRival(s), st = W.stage(s.rivals[r].heat); W.learn(s, r);
    return st === 0 ? 'There is nothing in it. There are photographs of your own sleeping face, taken from very close. You put it back exactly as it was.' : W.RIVALS[r].name + (st === 1 ? ' makes her laugh. That is all it is, forty messages of it.' : st === 2 ? ': "I can still taste it." Sent at 01:12. She has saved it.' : ' has a thread she has not bothered to hide very well. There is an address, and times, and one line from her: "I can\'t stop thinking about it either."');
  } });
  act('confront', 'home', 'Ask her about someone', 'Have it out, or let it in', { cost: 6, if: s => W.herHome(s) && !s.open && RID.some(r => s.rivals[r].known > 0 && s.rivals[r].heat >= 25), run(s) {
    const r = RID.filter(r => s.rivals[r].known > 0 && s.rivals[r].heat >= 25).sort((a, b) => s.rivals[b].heat - s.rivals[a].heat)[0];
    push(s, 'confront', r); return null;
  } });
  act('invite', 'home', 'Ask her to invite someone over', 'You choose who', { cost: 0, on: [0, 1], free: true, if: s => W.herHome2(s) && !s.plan[2].invited && RID.some(r => W.available(s, r) && s.rivals[r].heat >= 35), run(s) { push(s, 'invite'); return null; } });
  act('watch', 'home', 'Stay in the room', 'She knows that you are there', { cost: 8, on: [1, 2], if: s => s.open && !!s.plan[s.phase].r && s.plan[s.phase].secret, run(s) {
    const p = s.plan[s.phase], r = p.r, k = outcome(s, p); s.watched++; s.boost = 2; s.lastTouch = s.day; W.learn(s, r); W.fx(s, { taste: 7, bond: 5, trust: 4 });
    return pick(s, ['You take the chair by the window. {r} looks at you once, to be sure, and then forgets about you. She does not. Whenever she opens her eyes it is you she is looking for.', 'She has told {r} that you will be there, and that it is not up for discussion. ' + (k === 'sex' ? 'You see her stop performing and start meaning it. Near the end she reaches a hand out sideways, and you take it.' : 'They get no further than the sofa. She keeps checking your face, and what she finds there makes her bolder.')]).replace(/\{r\}/g, W.RIVALS[r].name);
  } });
  act('waitup', 'home', 'Wait up for her', 'She will tell you about it', { cost: 4, on: [2], if: s => s.open && !!s.plan[2].r && s.plan[2].secret, run(s) {
    const r = s.plan[2].r; W.learn(s, r); s.boost = 2; s.lastTouch = s.day; W.fx(s, { taste: 5, bond: 6, trust: 3 });
    return 'She comes in at one with her shoes in her hand and finds you sitting on the stairs. "Do you want to know?" she says. You do. She tells you about ' + W.RIVALS[r].name + ' in the dark, in order, leaving in the parts that people usually leave out.';
  } });
  act('yield', 'home', 'Tell her whose it should be', 'Give up your own chance, on purpose', { on: [0, 1, 2], free: true, if: s => W.herHome(s) && s.open && s.taste >= 55 && !s.yielded && !s.her.preg, run(s) { push(s, 'yield', W.topRival(s)); return null; } });
  act('close', 'home', 'Ask her to end the arrangement', 'Back to just the two of you', { cost: 6, if: s => W.herHome(s) && s.open, run(s) {
    if (rnd(s) < clamp((s.bond + s.trust) / 150, .1, .92)) { s.open = false; s.terms = null; s.yielded = null; for (const r of RID) W.addHeat(s, r, -22); W.fx(s, { bond: 3 }); return '"Okay," says {her}. She looks relieved, and a little sorry, and she is honest enough to let you see both.'; }
    W.fx(s, { bond: -6 }); return '"You opened this," she says. "You don\'t get to be the only one with a hand on the door."';
  } });

  act('shift', 'work', 'Work a shift', 'Rent is due every Sunday', { cost: 20, on: [0, 1], run(s) { const pay = Math.round(62 + s.you.status * .55); s.money += pay; train(s, 'status', .9); return pick(s, ['You put in the hours.', 'It is dull work, done well.', 'Somebody senior learns your name.']) + ' You are paid $' + pay + '.'; } });
  act('push', 'work', 'Go for the promotion', 'Raises status', { cost: 24, on: [0, 1], if: wkd, run(s) { const g = train(s, 'status', 5); s.money += 25; return pick(s, ['You stay in the meeting after the meeting, which is where things are decided.', 'You volunteer for the ugly project and make it look easy.']) + ' Status +' + g.toFixed(1) + '.'; } });

  act('lift', 'gym', 'Train', 'Raises body and fertility', { cost: 24, run(s) { const g = train(s, 'body', 5); return pick(s, ['You add a plate, and regret it, and do it again.', 'The mirror is starting to be on your side.', 'Dorian fixes your stance as he goes past. It helps, damn him.']) + ' Body +' + g.toFixed(1) + '.'; } });
  act('spar', 'gym', 'Challenge Dorian', null, { cost: 28, odds: s => contest(s, 'dorian', 'body'), if: s => W.available(s, 'dorian'), run(s) {
    if (rnd(s) < contest(s, 'dorian', 'body')) { W.fx(s, { deter: { dorian: 8 } }); W.addHeat(s, 'dorian', -13); train(s, 'body', 3); return 'Three rounds. In the third he drops his left, and you have waited two weeks for that. The whole gym sees him sit down. By evening {her} has heard about it from four people.'; }
    W.addHeat(s, 'dorian', 4); train(s, 'body', 4); return 'He is careful with you, and it shows. You go home with a split lip and his number, in case you feel dizzy.';
  } });

  act('mingle', 'bar', 'Work the room', 'Raises charm', { cost: 15, money: 12, on: [2], run(s) { const g = train(s, 'charm', 5); s.women.noor.bond = clamp(s.women.noor.bond + 1); return pick(s, ['You tell the one about the priest and the outboard motor. It has never gone better.', 'You practise listening, which turns out to be most of it.']) + ' Charm +' + g.toFixed(1) + '.'; } });
  act('noor', 'bar', 'Sit with Noor', 'She likes charm', { cost: 12, money: 8, on: [2], side: 'noor' });
  act('tour', 'bar', 'Pay for Eli\'s tour', 'He leaves town for two weeks', { cost: 6, money: 260, on: [2], if: s => W.available(s, 'eli'), run(s) { W.fx(s, { deter: { eli: 14 } }); W.addHeat(s, 'eli', -14); return 'You go through a friend of a friend. Eli gets eleven dates up the coast and thinks it is his big break. It might even be. He sings {her} a goodbye that you have paid for.'; } });

  act('ines', 'cafe', 'Coffee with Ines', 'She likes status, and knows things', { cost: 12, money: 8, on: [1], side: 'ines' });
  act('gossip', 'cafe', 'Ask Ines what she knows', 'She may tell you about a rival', { cost: 6, on: [1], if: s => s.women.ines.bond >= 28 && !s.open, run(s) {
    const r = W.topRival(s), x = s.rivals[r];
    if (W.stage(x.heat) === 0) return '"Honestly? Nothing," says Ines. "She talks about you. It\'s quite boring."';
    if (x.known >= W.stage(x.heat)) return '"You already know what I know," says Ines. "So what are you going to do with it?"';
    W.learn(s, r); return '"I didn\'t say this," says Ines, and she says it: ' + W.RIVALS[r].name + '. ' + ['', 'It is only looks, so far.', 'It has gone further than looks.', 'It has gone as far as it goes.'][x.known];
  } });
  act('jonah', 'cafe', 'Be honest with Jonah', null, { cost: 14, on: [1], odds: s => contest(s, 'jonah', 'care') + .12, if: s => W.available(s, 'jonah'), run(s) {
    if (rnd(s) < contest(s, 'jonah', 'care') + .12) { W.fx(s, { deter: { jonah: 12 }, care: 2 }); W.addHeat(s, 'jonah', -13); return '"I\'m asking you as my friend," you say. He looks at the water for a long time. "That\'s a low blow," says Jonah. Then: "All right. I\'ll stay away for a bit."'; }
    W.addHeat(s, 'jonah', 3); return '"Somebody has to look after her," says Jonah, and he goes red, because neither of you had expected him to say it.';
  } });

  act('gift', 'market', 'Buy her something', 'It has to be the right thing', { cost: 6, money: 45, on: [0, 1], run(s) { if (s.gone) return 'You choose something, and then remember, and carry it about all afternoon.'; W.fx(s, { bond: 3 + s.you.care / 18 }); s.lastTouch = s.day; return s.you.care >= 55 ? 'You find the exact edition she lost in the move. She sits down on the stairs to hold it.' : 'It is a nice scarf. "It\'s nice," says {her}.'; } });
  act('suit', 'market', 'Dress better', 'Charm and status, once a week', { cost: 6, money: 110, on: [0, 1], if: s => s.day - (s.flags.suit || -9) >= 7, run(s) { s.flags.suit = s.day; train(s, 'charm', 4); train(s, 'status', 5); return 'The tailor on Tar Street says nothing, takes a pin out of his mouth, and moves your shoulder two centimetres. Now you see it.'; } });
  act('read', 'market', 'Help at the kitchen on Quay Lane', 'Raises care', { cost: 18, on: [0, 1], run(s) { const g = train(s, 'care', 5); return pick(s, ['You serve ninety lunches and learn eleven names.', 'An old woman tells you her whole life. You remember to ask her about it the next time.']) + ' Care +' + g.toFixed(1) + '.'; } });
  act('clinic', 'market', 'Fertility check and supplements', 'Better odds for ten days', { cost: 6, money: 90, on: [0, 1], if: s => s.vitamins <= 0, run(s) { s.vitamins = 10; s.her.cycleKnown = true; return 'The doctor turns the screen round so that you can see them swimming. "Plenty," she says. "It\'s mostly a question of turning up on the right day." She draws you a chart of when that is.'; } });
  act('test', 'market', 'Order a paternity test', 'Find out for certain', { cost: 4, money: 150, on: [0, 1], if: s => s.her.preg && s.her.preg.known && !s.her.preg.tested, run(s) {
    const p = s.her.preg; p.tested = true;
    push(s, 'result', null, [p.by === 'you' ? 'It is one sheet of paper. Probability of paternity: 99.98%. You read your own name until it stops looking like a word.' : 'It is one sheet of paper. You are excluded. It does not say who, but you can count, and you know: ' + W.RIVALS[p.by].name + '.']); return null;
  } });

  act('tess', 'nextdoor', 'Help Tess in the workshop', 'She likes care', { cost: 14, side: 'tess' });
  act('tip', 'work', 'Report Victor to his board', 'You need to know something first', { cost: 10, on: [0, 1], if: s => wkd(s) && W.available(s, 'victor') && s.rivals.victor.known >= 1, run(s) {
    if (rnd(s) < .62) { W.fx(s, { deter: { victor: 13 } }); W.addHeat(s, 'victor', -14); return 'The rule about directors and their staff is on page forty. Victor is sent to the northern office "for a period of reflection".'; }
    W.fx(s, { suspicion: 15, trust: -6 }); W.addHeat(s, 'victor', 5); return 'Nothing happens to Victor. {her} is called into a small room and asked questions. She comes home white with anger and wonders aloud who could have done it.';
  } });

  act('follow', 'out', 'Follow her', 'See where she really goes', { cost: 14, if: s => !s.gone && !s.open && (s.plan[s.phase].place !== 'home' || !!s.plan[s.phase].r), run(s) {
    const p = s.plan[s.phase];
    if (rnd(s) < .1 + s.suspicion / 190) { if (p.r) W.learn(s, p.r); push(s, 'caught'); return null; }
    W.fx(s, { suspicion: 7 });
    if (!p.r) { W.fx(s, { trust: 0 }); return pick(s, W.ALONE); }
    const k = outcome(s, p); push(s, 'spy', p.r, [(p.secret ? 'She said: ' + p.said.toLowerCase() + '. She goes to ' + W.RIVALS[p.r].his + '. ' : '') + pick(s, W.SPY[p.r][k])]); return null;
  } });
  act('winback', 'out', 'Go and see her', 'You could still mend it', { cost: 14, if: s => !!s.gone, run(s) {
    W.fx(s, { bond: 3 + s.you.care / 25 }); s.lastTouch = s.day;
    if (s.bond >= 46 && s.day - s.goneSince >= 3) { push(s, 'back'); return null; }
    return pick(s, ['She lets you buy the coffee. You talk about the weather, then about the boiler, and then for one minute about something real.', 'You do not ask her to come back. You ask how she is sleeping. She looks at you oddly. "Badly," she says.']);
  } });
  act('wait', 'out', 'Let it pass', 'Do nothing. That is allowed', { run(s) { s.idle++; W.fx(s, { energy: 14 }); return pick(s, ['You watch the boats. Nothing is required of you.', 'The world goes on competing without you. You have a biscuit.', 'You sit in the hall for a while with the photographs. They have nothing to add.']); } });

  W.herHome2 = s => !s.gone && s.open;

  // Time with a side character: closeness first, and then whatever she has offered.
  function sideTime(s, id) {
    const w = s.women[id], d = W.SIDE[id], pull = W.attraction(d.weights, s.you);
    if (w.on) {
      const bare = w.bond >= d.tryAt || id === 'tess';
      if (bare && !w.preg) w.encounters.push({ by: 'you', day: s.day, v: W.virility(s) });
      w.bond = clamp(w.bond + 3); s.lastLove = s.day;
      const risk = s.open || w.blessed || s.gone ? 0 : d.risk;
      if (rnd(s) < risk && !w.found) { w.found = true; push(s, 'found_out', id); }
      if (w.preg && w.preg.known) return { tess: 'Tess puts your hand flat on her stomach, briefly, like somebody checking a joint for level. "Good work," she says.', noor: 'Noor is drinking ginger beer and winning at darts. "Friday," she says, patting herself. "I may have planned past Friday."', ines: 'Ines has already drafted three versions of how to say it. She rests her head on your shoulder. "None of them are any good," she says.' }[id];
      return { tess: 'It is friendly, slightly businesslike, and then for a moment not businesslike at all. Tess finds a wood shaving in your hair and keeps it.', noor: bare ? '"I didn\'t bring anything," says Noor, against your neck. "Do you mind?" The jukebox plays to an empty room.' : 'Noor is careful, and tells you so. The jukebox plays to an empty room.', ines: bare ? 'Ines puts her watch on the bedside table, face down. "I don\'t want to be careful," she says. "Just once I would like not to be careful."' : 'Ines puts her watch on the bedside table, face up. She is careful about everything, even this.' }[id];
    }
    const g = clamp(2.6 + (pull - 40) / 6, 1, 6); w.bond = clamp(w.bond + g);
    if (w.bond >= d.intimateAt && pull >= 44) { push(s, 'offer_' + id); return null; }
    return pick(s, { tess: ['You hold things while Tess glues them. She talks about her divorce as if it were a badly built chair.', 'Tess teaches you to cut a dovetail. Yours looks like a bite mark. She keeps it on the shelf.', 'She shows you the cot she is making. "It\'s a commission," she says. It is not a commission.'],
      noor: ['Noor slides you something green. "It hasn\'t got a name," she says. "Neither will you, after two."', 'You make Noor laugh in the middle of a pour. She charges you for the spillage.', 'She does her impressions of the regulars. Then she does you. It is devastating.'],
      ines: ['Ines cross-examines you about your week and finds two inconsistencies.', 'You talk about work, and then about why she really left her husband. She looks surprised that she has told you.', 'She insists on paying. "Conflict of interest," she says, not looking at you.'] }[id])
      + (w.bond >= 40 && pull < 44 ? ' She likes you. You have a feeling that she is waiting to be impressed.' : '');
  }

  W.actions = function (s) {
    if (s.over || s.queue.length) return [];
    return A.filter(a => a.on.includes(s.phase) && a.if(s)).map(a => {
      const why = s.energy < a.cost ? 'Too tired' : s.money < a.money ? 'You need $' + a.money : null;
      let label = a.label, hint = a.hint;
      if (a.side && s.women[a.side].on) label = 'Spend the ' + W.PHASES[s.phase].toLowerCase() + ' with ' + W.SIDE[a.side].name;
      if (a.id === 'watch' && s.plan[s.phase].place !== 'home') label = 'Go with her, and watch';
      if (a.odds) hint = Math.round(clamp(a.odds(s), 0, 1) * 100) + '% chance to make him back off';
      return { id: a.id, where: a.where, label, hint, cost: a.cost, money: a.money, why };
    });
  };
  W.act = function (s, id) {
    const ok = W.actions(s).find(a => a.id === id); if (!ok || ok.why) return false;
    const a = A.find(x => x.id === id);
    s.energy -= a.cost; s.money -= a.money; s.last = null;
    if (!['wait', 'rest', 'shift'].includes(id)) s.effort++;
    const t = a.side ? sideTime(s, a.side) : a.run(s);
    if (t) { s.last = { id: 'act.' + id, title: null, text: W.say(s, t) }; note(s, s.last.text); }
    if (!a.free) s.hold = true;
    settle(s); return true;
  };
  W.skipDay = function (s) {
    const d = s.day; let g = 0;
    while (s.day === d && !s.queue.length && !s.over && g++ < 4) W.act(s, 'wait');
  };

  // ----- Scenes -----
  W.scene = function (s) {
    const q = s.queue[0]; if (!q) return null; const d = W.SCENES[q.id];
    return { id: q.id, arg: q.arg, title: W.say(s, d.title, q.arg), text: (q.text || d.text || []).map(t => W.say(s, t, q.arg)),
      choices: d.choices.map((c, i) => ({ i, c })).filter(({ c }) => !c.if || c.if(s, q.arg)).map(({ i, c }) => ({ i, label: W.say(s, c.label, q.arg), hint: c.check ? W.TRAITS[c.check.trait].name + ', ' + Math.round(W.odds(s, c.check) * 100) + '%' : c.hint || null })) };
  };
  W.choose = function (s, i) {
    const q = s.queue[0]; if (!q) return false; const c = W.SCENES[q.id].choices[i];
    if (!c || (c.if && !c.if(s, q.arg))) return false;
    s.queue.shift();
    let o = c; if (c.check) o = rnd(s) < W.odds(s, c.check) ? c.ok : c.fail;
    W.fx(s, o.fx); const t = (o.run && o.run(s, q.arg)); const text = typeof t === 'string' ? t : o.text;
    s.last = { id: 'scene.' + q.id, title: null, text: W.say(s, text || '', q.arg) }; note(s, s.last.text);
    if (q.id !== 'opening') s.effort += .5;
    settle(s); return true;
  };
  function settle(s) { if (!s.queue.length && s.hold) { s.hold = false; endPhase(s); } }

  // ----- Time -----
  function endPhase(s) {
    const p = s.plan[s.phase]; if (p && p.r) meet(s, p);
    s.phase++; if (s.phase > 2) night(s);
  }
  function night(s) {
    s.phase = 2;
    resolveCycle(s, s.her, by => .85 + (by === 'you' ? W.yourPull(s) + s.bond / 6 : W.rivalPull(s, by) + s.rivals[by].heat / 8) / 260);
    for (const id of WID) {
      const w = s.women[id];
      // The other women are being courted too, whether or not you are looking.
      if (s.day === w.ov && !w.preg && rnd(s) < .2 * W.PRESSURE[s.pressure].k * (1 - w.bond / 110)) {
        const r = RID.slice().sort((a, b) => W.attraction(W.SIDE[id].weights, s.rivals[b].traits) - W.attraction(W.SIDE[id].weights, s.rivals[a].traits))[rnd(s) < .65 ? 0 : 1];
        w.encounters.push({ by: r, day: s.day - 1, v: 2.6 });
      }
      resolveCycle(s, w, () => .55);
      if (w.preg && !w.preg.known && s.day >= w.preg.day + 14) {
        w.preg.known = true;
        report(s, w.preg.by === 'you' ? W.SIDE[id].name + ' is pregnant. She tells you quietly, and only you. It is yours.' : W.SIDE[id].name + ' is pregnant. Nobody has to tell you whose it is. ' + W.RIVALS[w.preg.by].name + ' has bought the whole Lantern a drink.');
      }
    }
    // Wear and tear
    for (const r of RID) { const x = s.rivals[r]; if (x.deter > 0) { x.deter--; x.heat = clamp(x.heat - .6); } else x.heat = clamp(x.heat - .15); x.traits[W.RIVALS[r].trait] = clamp(x.traits[W.RIVALS[r].trait] + .06); }
    s.bond = clamp(s.bond - .7 - (s.day - s.lastTouch >= 3 ? .7 : 0)); s.suspicion = clamp(s.suspicion - 3);
    if (s.boost) s.boost--; if (s.vitamins) s.vitamins--;
    const top = W.topRival(s), h = s.rivals[top].heat;
    if (!s.gone && !s.queue.length && ((s.bond < 14 && rnd(s) < .1) || (h >= 82 && s.bond < 34 && !s.open && rnd(s) < .06))) push(s, 'leaves');
    const pr = s.her.preg;
    if (pr && !pr.known && s.day >= pr.day + 14) { pr.known = true; if (s.gone) report(s, '{her} rings you. She wants you to hear it from her: she is pregnant.'); else push(s, 'positive'); }
    if (W.weekday(s) === 6) {
      const rent = 210;
      if (s.money >= rent) { s.money -= rent; report(s, 'Rent paid: $' + rent + '.'); }
      else { s.money = 0; W.fx(s, { bond: -8, status: -4 }); report(s, 'You are short on the rent. {her} makes up the difference and says nothing, which is loud.'); }
    }
    // Clues
    if (!s.gone && !s.open && !s.queue.length) {
      const c = RID.filter(r => s.rivals[r].known < W.stage(s.rivals[r].heat));
      if (c.length && rnd(s) < .17) { const r = pick(s, c); s.rivals[r].known++; report(s, pick(s, W.CLUES[r])); }
    }
    if (s.day >= s.length) return finish(s);
    s.day++; s.phase = 0; s.energy = clamp(s.energy + 42);
    makePlan(s);
    // Fixed dates first, then a random event on some nights.
    if (!s.queue.length) {
      const dated = Object.keys(W.SCENES).find(id => !s.seen[id] && !s.gone && (W.SCENES[id].day === s.day || (W.SCENES[id].fromEnd && s.day === s.length - W.SCENES[id].fromEnd)));
      const pool = Object.keys(W.SCENES).filter(id => W.SCENES[id].random && !s.seen[id] && !s.gone && (!W.SCENES[id].when || W.SCENES[id].when(s)));
      const id = dated || (pool.length && rnd(s) < .24 ? pick(s, pool) : null);
      if (id) { s.seen[id] = 1; push(s, id); }
    }
  }
  function report(s, t) { t = W.say(s, t); note(s, t); s.news = (s.news || []).filter(n => n.d >= s.day - 1).concat({ d: s.day, t }); }

  // ----- Endings -----
  W.ENDINGS = {
    dynasty: { title: 'The founder', text: 'More than one cradle, in more than one house. Selection has no opinion about how you managed it. It only counts, and it has counted you more than once.' },
    chose_you: { title: 'She chose you', text: 'In the spring there is a baby with your father\'s ridiculous ears. {her} finds you in the hall at five in the morning, holding it up to the photographs one by one. "This is everybody," you are saying. "Everybody, look."' },
    watched_won: { title: 'Watched, and won', text: 'You opened the door, you saw everything, and when the counting was done the child was yours. {her} says she always knew it would be. She did not, and neither did you, and neither of you has ever felt so awake.' },
    elsewhere: { title: 'Your blood, his house', text: 'The child is yours. The house it grows up in is not. On alternate Sundays somebody small with your eyes shows you a drawing of a family, and you count the people in it.' },
    branch: { title: 'A branch off the trunk', text: 'It was not the way the men in the photographs did it, as far as they ever admitted. But there is a child, and the line goes on, by a side door.' },
    gift: { title: 'You chose him', text: 'You had the chance and you gave it away, with your eyes open. The child has {r}\'s mouth. {her} watches you warm the bottle at three in the morning, and has never loved anyone so much or understood them so little. The line of {line} ends with a man who is, against all biology, content.' },
    accepted: { title: 'The willing nest', text: 'It is {r}\'s, and everybody at the table knows it. The child has your surname, your bad jokes, and none of your blood. The photographs in the hall have nothing to say about that, so you hang a new one.' },
    cuckoo: { title: 'The cuckoo', text: 'It is a beautiful baby. Everyone says so. Ines says so and then looks at the floor. In a certain light it looks just like {r}. You get up at three, and at five. You work harder than any of them.' },
    replaced: { title: 'Selected against', text: 'She left with {r}, and by spring there are three of them. You see the pram outside the café. There is nothing wrong with you. There was only somebody else.' },
    content: { title: 'The last of the line', text: 'You let it end. No accident, no failure: you were handed three hundred years, and you put them down. You take the photographs out of the hall and there is much more light.' },
    passive: { title: 'The edge of the sand', text: 'The season happened, and you were near it. Most males of most species end exactly like this, and nobody writes about them. The boats go out. You have a biscuit.' },
    tried: { title: 'So close', text: 'You did nearly everything right, and it did not take. That is most of natural selection: not a judgement, only a coin, thrown a great many times. {her} takes your hand. The calendar in the cupboard has another month in it.' },
    alone: { title: 'Two suitcases', text: 'There is no child, and there is no {her}. In the hall, the photographs stop where they stopped. You make eggs in the good pan, for one.' }
  };
  function finish(s) {
    // Settle whatever the calendar still holds: conception inside the season counts.
    const p = s.her.preg, sideKids = WID.filter(w => s.women[w].preg && s.women[w].preg.by === 'you').length;
    const mine = (p && p.by === 'you' ? 1 : 0) + sideKids, his = p && p.by !== 'you' ? p.by : null;
    let id;
    if (mine >= 2) id = 'dynasty';
    else if (p && p.by === 'you') id = s.gone ? 'elsewhere' : s.open || (s.watched >= 4 && s.taste >= 50) ? 'watched_won' : 'chose_you';
    else if (sideKids) id = 'branch';
    else if (his) id = s.gone ? 'replaced' : s.yielded ? 'gift' : (s.open || p.tested || s.taste >= 50) ? 'accepted' : 'cuckoo';
    else if (s.flags.content) id = 'content';
    else if (s.gone) id = 'alone';
    else if (s.effort < s.length * .45) id = 'passive';
    else id = 'tried';
    const e = W.ENDINGS[id], tally = { you: mine }; for (const r of RID) tally[r] = 0;
    for (const w of [s.her, ...WID.map(x => s.women[x])]) if (w.preg && w.preg.by !== 'you') tally[w.preg.by]++;
    const extra = [];
    if (p && !p.known) extra.push('The test came three weeks after the last day of summer. It had already been decided by then.');
    if (id === 'dynasty' && his) extra.push('{her}\'s child is ' + W.RIVALS[his].name + '\'s. You are godfather, which was somebody\'s idea of tact.');
    if (id === 'dynasty' && p && p.by === 'you') extra.push(s.gone ? '{her} raises hers without you.' : '{her} is raising hers with you.');
    if (id === 'branch') { extra.push({ tess: 'Tess\'s cot is finished. It was never a commission. You are allowed to visit on Sundays, and bring wood.', noor: 'Noor has put a high chair at the end of the bar. The regulars are learning to swear quietly.', ines: 'Ines tells people the truth in one sentence and lets them deal with it. The baby has your frown, and wins every argument.' }[WID.find(w => s.women[w].preg && s.women[w].preg.by === 'you')]);
      extra.push(his ? '{her}\'s child is ' + W.RIVALS[his].name + '\'s.' : s.gone ? '{her} sends a card. She means it.' : 'You and {her} have a lot to talk about, and you have started.'); }
    if (s.watched && !['watched_won', 'gift'].includes(id)) extra.push(s.taste >= 50 ? 'Some nights you still walk past his window, and slow down.' : 'You never told anyone what you saw through that window, or how long you stayed.');
    s.over = { id, title: e.title, text: [e.text, ...extra].map(t => W.say(s, t, his)), success: mine > 0, tally };
    s.queue = []; s.hold = false;
  }
  W.finish = finish;

  // ----- Images, optional. media/manifest.js fills W.MEDIA. -----
  // Every screen has an id with a fallback chain, and an empty slot simply shows nothing.
  W.mediaFor = function (id, arg) {
    const m = W.MEDIA || {};
    return (arg && m[id + '.' + arg]) || m[id] || null;
  };
  W.sceneIds = () => ['start', ...Object.keys(W.SCENES).map(k => 'scene.' + k), ...A.map(a => 'act.' + a.id), ...Object.keys(W.ENDINGS).map(k => 'ending.' + k),
    'portrait.her', ...RID.map(r => 'portrait.' + r), ...WID.map(w => 'portrait.' + w)];
})(globalThis.WSC = globalThis.WSC || {});
