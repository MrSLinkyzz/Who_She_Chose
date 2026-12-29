// Simple players used for tests and for `npm run balance`.
const W = require('./load.js');
const r = a => a[Math.floor(Math.random() * a.length)];
const can = (s, id) => W.actions(s).some(a => a.id === id && !a.why);
const best = s => Object.entries(s.her.weights).sort((a, b) => b[1] - a[1])[0][0];
const TRAIN = { body: 'lift', charm: 'mingle', status: 'push', care: 'read' };
const first = (s, ids) => ids.find(i => can(s, i)) || 'wait';
const work = s => s.money < 230 && s.phase < 2 && can(s, 'shift');
function devoted(s) {
  if (s.energy < 25) return first(s, ['rest']);
  if (work(s)) return 'shift';
  if (s.phase === 2) return s.her.wants.length < 2 || !s.her.cycleKnown ? first(s, ['talk', TRAIN[best(s)], 'rest']) : W.fertile(s, s.her) && !s.her.preg ? first(s, ['love', TRAIN[best(s)], 'rest']) : first(s, [r(['cook', 'date', 'talk']), 'cook', 'mingle', 'rest']);
  return first(s, [TRAIN[best(s)], 'lift', 'rest']);
}
module.exports = {
  passive: { act: () => 'wait', choose: s => W.scene(s).choices.at(-1).i },
  random: { act: s => r(W.actions(s).filter(a => !a.why)).id, choose: s => r(W.scene(s).choices).i },
  devoted: { act: devoted, choose: s => W.scene(s).choices[0].i },
  worker: { act: s => s.energy < 25 ? 'rest' : s.phase < 2 ? first(s, ['shift', 'rest']) : first(s, r([['love'], ['rest'], ['cook']]).concat('rest')), choose: s => W.scene(s).choices[0].i },
  watcher: { act: s => s.energy < 25 ? first(s, ['rest']) : work(s) ? 'shift' : s.phase === 2 && s.boost && W.fertile(s, s.her) && !s.yielded ? first(s, ['love', 'watch', 'waitup', 'follow', 'rest']) : first(s, ['yield', 'watch', 'waitup', s.taste >= 30 ? 'confront' : 'follow', 'follow', 'talk', 'rest']),
    choose: s => { const c = W.scene(s), id = c.id; const f = t => c.choices.find(x => x.label.includes(t)); return (f('Stay and watch') || f('know everything') || f('No rules') || f('Say it') || c.choices.at(-1)).i; } },
  neighbour: { act: s => s.energy < 25 ? 'rest' : work(s) ? 'shift' : s.phase === 2 ? first(s, [r(['noor', 'love', 'cook']), 'noor', 'rest']) : s.phase === 1 ? first(s, [r(['tess', 'ines']), 'tess', 'rest']) : first(s, [r(['tess', 'read']), 'rest']), choose: s => W.scene(s).choices[0].i }
};
module.exports.play = function (bot, o, check) {
  const s = W.newGame(o); let n = 0;
  while (!s.over) { if (++n > 2000) throw new Error('stuck on day ' + s.day); if (s.queue.length) { if (!W.choose(s, bot.choose(s))) throw new Error('bad choice in ' + s.queue[0].id); } else { const id = bot.act(s); if (!W.act(s, id)) throw new Error('bad action ' + id); } if (check) check(s); }
  return s;
};
if (require.main === module) {
  const N = +process.argv[2] || 400;
  for (const len of [28, 56, 84]) for (const p of ['gentle', 'standard', 'ruthless']) { if (len !== 56 && p !== 'standard') continue;
    console.log(`\n${len} days, ${p}`);
    for (const k of ['passive', 'worker', 'random', 'devoted', 'watcher', 'neighbour']) {
      const c = {}; let ok = 0, h = 0, hp = 0, g = 0;
      for (let i = 0; i < N; i++) { const s = module.exports.play(module.exports[k], { length: len, pressure: p, origin: r(Object.keys(W.ORIGINS)) }); c[s.over.id] = (c[s.over.id] || 0) + 1; ok += s.over.success; h += s.rivals[W.topRival(s)].heat; hp += !!(s.her.preg && s.her.preg.by !== 'you'); g += !!s.gone; }
      const pc = x => Math.round(100 * x / N) + '%';
      console.log(k.padEnd(10), 'heir', pc(ok).padEnd(5), 'rival child', pc(hp).padEnd(5), 'she left', pc(g).padEnd(5), 'top heat', Math.round(h / N), ' ', Object.entries(c).sort((a, b) => b[1] - a[1]).map(([a, b]) => a + ' ' + pc(b)).join(', '));
    }
  }
}
