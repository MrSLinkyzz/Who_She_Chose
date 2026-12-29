const test = require('node:test'), assert = require('node:assert');
const W = require('./load.js'), bots = require('./bots.js');
const names = ['passive', 'worker', 'random', 'devoted', 'watcher', 'neighbour'];

test('every character is an adult', () => {
  for (const c of [...Object.values(W.RIVALS), ...Object.values(W.SIDE)]) assert.ok(c.age >= 25, c.name);
  assert.ok(W.HER_AGE >= 25 && W.YOU_AGE >= 25);
});
test('every kind of player can finish every length, with sane state throughout', () => {
  for (const length of [28, 56, 84]) for (const n of names) for (let i = 0; i < 25; i++) {
    const s = bots.play(bots[n], { length, seed: i * 977 + length, pressure: ['gentle', 'standard', 'ruthless'][i % 3] }, s => {
      for (const v of [s.bond, s.trust, s.taste, s.energy, s.suspicion, ...Object.values(s.you), ...Object.values(s.rivals).map(r => r.heat)]) assert.ok(v >= 0 && v <= 100, 'stat out of range: ' + v);
      assert.ok(s.money >= 0);
      if (!s.over) assert.ok(s.queue.length ? W.scene(s).choices.length : W.actions(s).some(a => !a.why), 'dead end');
      const shown = (s.last ? s.last.text : '') + (s.queue.length ? JSON.stringify(W.scene(s)) : '') + (s.over ? s.over.text.join() : '');
      assert.ok(!/undefined|null[^"]|NaN|\{(her|you|line|r|w)\}/.test(shown.replace(/"hint":null|"arg":null/g, '')), shown);
    });
    assert.equal(s.day, length); assert.ok(W.ENDINGS[s.over.id]);
  }
});
test('the same seed and choices give the same game, also through a save', () => {
  const run = reload => { let s = W.newGame({ seed: 5, length: 28 }); while (!s.over) { if (s.queue.length) W.choose(s, W.scene(s).choices[0].i); else W.act(s, bots.devoted.act(s)); if (reload) s = JSON.parse(JSON.stringify(s)); } return JSON.stringify(s); };
  const seedy = Math.random; Math.random = () => .5; try { assert.equal(run(false), run(true)); } finally { Math.random = seedy; }
});
test('she cannot conceive by a man who was not with her in her fertile days', () => {
  for (let i = 0; i < 60; i++) { const s = bots.play(bots.passive, { seed: i }); for (const w of [s.her, ...Object.values(s.women)]) assert.notEqual(w.preg && w.preg.by, 'you'); }
});
test('endings follow the facts', () => {
  const end = f => { const s = W.newGame({ seed: 1 }); s.queue = []; s.effort = 99; f(s); W.finish(s); return s.over; };
  const preg = by => ({ by, day: 20, known: true, men: [by] });
  const cases = {
    chose_you: s => { s.her.preg = preg('you'); }, watched_won: s => { s.her.preg = preg('you'); s.open = true; },
    elsewhere: s => { s.her.preg = preg('you'); s.gone = 'eli'; }, branch: s => { s.women.tess.preg = preg('you'); },
    dynasty: s => { s.women.tess.preg = preg('you'); s.her.preg = preg('you'); }, gift: s => { s.her.preg = preg('eli'); s.yielded = 'eli'; s.open = true; },
    accepted: s => { s.her.preg = preg('eli'); s.open = true; }, cuckoo: s => { s.her.preg = preg('eli'); }, replaced: s => { s.her.preg = preg('eli'); s.gone = 'eli'; },
    content: s => { s.flags.content = true; }, passive: s => { s.effort = 0; }, alone: s => { s.gone = 'alone'; }, tried: () => {}
  };
  assert.deepEqual(Object.keys(cases).sort(), Object.keys(W.ENDINGS).sort());
  for (const k in cases) { const o = end(cases[k]); assert.equal(o.id, k); assert.equal(o.success, o.tally.you > 0); }
});
test('pictures are optional and fall back from person to scene', () => {
  assert.equal(W.mediaFor('scene.spy', 'eli'), null);
  W.MEDIA = { 'scene.spy': { src: 'a' }, 'scene.spy.eli': { src: 'b' } };
  assert.equal(W.mediaFor('scene.spy', 'eli').src, 'b'); assert.equal(W.mediaFor('scene.spy', 'jonah').src, 'a'); W.MEDIA = {};
});
