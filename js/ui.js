// Draws the game. All rules live in engine.js.
(function (W) {
  const $ = document.getElementById('app'), KEY = 'who-she-chose';
  let s = null, tab = 'her', side = false, screen = 'start', ask = false;
  const esc = t => String(t ?? '').replace(/[&<>"']/g, c => '&#' + c.charCodeAt(0) + ';');
  const save = () => { try { s ? localStorage.setItem(KEY, JSON.stringify(s)) : localStorage.removeItem(KEY); } catch (e) { /* no storage: play on */ } };
  const load = () => { try { const x = JSON.parse(localStorage.getItem(KEY)); return x && x.v === 1 ? x : null; } catch (e) { return null; } };
  const paras = a => a.map(t => '<p>' + esc(t) + '</p>').join('');

  // An empty slot draws nothing at all, and a broken file removes itself.
  function media(id, arg) {
    const m = W.mediaFor(id, arg); if (!m) return '';
    return m.type === 'video' ? `<video class="media" src="${esc(m.src)}" aria-label="${esc(m.alt)}" autoplay muted loop playsinline></video>` : `<img class="media" src="${esc(m.src)}" alt="${esc(m.alt)}">`;
  }

  // The family pedigree: squares are men, circles are women, and it narrows to one square.
  function tree() {
    const W0 = 900, rows = [[8, 60], [6, 130], [4, 200], [2, 270]], o = [];
    const xs = rows.map(([n], k) => Array.from({ length: n }, (_, i) => W0 / 2 + (i - (n - 1) / 2) * (104 + k * 4)));
    const L = (d, c = '#dda9ac') => o.push(`<path d="${d}" fill="none" stroke="${c}" stroke-width="2"/>`);
    rows.forEach(([n, y], k) => {
      for (let i = 0; i < n; i += 2) {
        const a = xs[k][i], b = xs[k][i + 1], m = (a + b) / 2, next = xs[k + 1];
        L(`M${a} ${y}H${b}`);
        if (!next) L(`M${m} ${y}V342`);
        else L(`M${m} ${y}V${y + 35}H${next[[[0, 1, 4, 5], [0, 1, 3], [0, 1]][k][i / 2]]}V${y + 70}`);
      }
      xs[k].forEach((x, i) => o.push(i % 2 ? `<circle cx="${x}" cy="${y}" r="15" fill="#ff8f86"/>` : `<rect x="${x - 14}" y="${y - 14}" width="28" height="28" fill="#ffe6de"/>`));
    });
    o.push('<rect x="428" y="328" width="44" height="44" fill="#d9f24b"/><path d="M450 372V412" stroke="#d9f24b" stroke-width="2" stroke-dasharray="5 6"/><path d="M450 412l17 17-17 17-17-17z" fill="none" stroke="#d9f24b" stroke-width="2" stroke-dasharray="5 6"/>');
    o.push('<text x="488" y="356" fill="#ffe6de" font-family="Figtree,sans-serif" font-size="18">You</text>');
    return `<svg class="tree" viewBox="0 20 900 440" role="img" aria-label="A family tree that narrows over four generations to one square, you, with an empty place below">${o.join('')}</svg>`;
  }
  // Who fathered whose child, as far as you know (or in full, at the end).
  function pedigree(all) {
    const list = [['her', s.herName, s.her], ...Object.keys(W.SIDE).map(k => [k, W.SIDE[k].name, s.women[k]])];
    const o = list.map(([k, n, w], i) => {
      const x = 50 + i * 90, p = w.preg && (all || w.preg.known) ? w.preg : null;
      const sure = p && (all || k !== 'her' || p.tested || p.men.length === 1 && s.trust >= 55), mine = sure && p.by === 'you', c = mine ? '#d9f24b' : '#ff8f86';
      return `<circle cx="${x}" cy="30" r="15" fill="${k === 'her' ? '#ff8f86' : 'none'}" stroke="#ff8f86" stroke-width="2"/><text x="${x}" y="66" text-anchor="middle" fill="#ffe6de" font-size="15">${esc(n.slice(0, 11))}</text>`
        + `<path d="M${x} 74V92" stroke="#dda9ac" stroke-width="2" ${p ? '' : 'stroke-dasharray="3 4"'}/><path d="M${x} 92l13 13-13 13-13-13z" fill="${p && sure ? c : 'none'}" stroke="${p ? c : '#7c3049'}" stroke-width="2" ${p ? '' : 'stroke-dasharray="3 4"'}/>`
        + `<text x="${x}" y="138" text-anchor="middle" fill="${mine ? '#d9f24b' : '#dda9ac'}" font-size="14">${p ? sure ? mine ? 'Yours' : W.RIVALS[p.by].name + '\'s' : 'Whose?' : 'None'}</text>`;
    });
    return `<svg class="ped" viewBox="0 8 370 138" font-family="Figtree,sans-serif" role="img" aria-label="Children so far">${o.join('')}</svg>`;
  }

  const bar = (n, v, y) => `<div class="bar"><span>${n}</span><i><i class="${y ? 'y' : ''}" style="width:${Math.round(v)}%"></i></i><span>${Math.round(v)}</span></div>`;
  const word = (v, a) => a[Math.min(a.length - 1, Math.floor(v / 100 * a.length))];

  const PANELS = {
    her() {
      const w = s.her, wants = w.wants.map(t => W.TRAITS[t].name.toLowerCase());
      let h = media('portrait.her') + `<h2>${esc(s.herName)}</h2><p class="small">${W.HER_AGE}. ${s.gone ? s.gone === 'alone' ? 'Staying at her sister\'s.' : 'Living with ' + W.RIVALS[s.gone].name + '.' : s.open ? 'With you, openly not only with you.' : 'With you, three years.'}</p>`;
      h += bar('Closeness', s.bond) + bar('Trust', s.trust) + (s.suspicion > 8 ? bar('Wary', s.suspicion) : '');
      h += `<p>${wants.length ? 'Drawn to ' + wants.join(', then ') + '.' : 'You are not sure what she is drawn to. Talk with her.'}</p>`;
      if (!s.gone) h += '<h3>What she says she is doing</h3><ul class="plan">' + s.plan.map((p, i) => `<li class="${i === s.phase ? 'on' : i < s.phase ? 'past' : ''}"><span>${W.PHASES[i]}</span><span>${esc(p.said)}</span></li>`).join('') + '</ul>';
      h += '<h3>Her cycle</h3>';
      if (w.preg && w.preg.known) h += '<p>She is pregnant.</p>';
      else if (!w.cycleKnown) h += '<p>You do not know the days yet. Talk with her more, or ask the clinic.</p>';
      else { h += '<p class="small">The next two weeks. Bright days are fertile, the last of them most of all.</p><div class="cyc">' + Array.from({ length: 14 }, (_, i) => { const d = s.day + i, a = w.ov - d; return `<i class="${a >= 0 && a <= 5 ? 'f' : ''} ${i ? '' : 't'}" title="Day ${d}">${d}</i>`; }).join('') + '</div>'; }
      if (s.open) h += `<h3>The arrangement</h3><p>${{ careful: 'She is careful with them.', window: 'Her fertile days are yours.', none: 'No rules.' }[s.terms]}${s.yielded ? ' You have told her that you want it to be ' + W.RIVALS[s.yielded].name + '\'s.' : ''}</p>`;
      return h + '<h3>The next generation</h3>' + pedigree();
    },
    rivals() {
      return '<h2>Rivals</h2><p class="small">What you know, which may not be what is true.</p>' + Object.entries(W.RIVALS).map(([k, r]) => { const x = s.rivals[k];
        return `<div class="who">${media('portrait.' + k)}<h3>${r.name}</h3><small>${r.age}. ${r.job}</small><p>${r.bio}</p><p>Strong suit: ${W.TRAITS[r.trait].name.toLowerCase()}. <span class="${x.known ? 'mark' : ''}">${W.STAGES[x.known]}.</span>${x.deter > 0 ? ' Out of the way for ' + x.deter + (x.deter === 1 ? ' day.' : ' days.') : ''}</p></div>`; }).join('');
    },
    others() {
      return '<h2>Others</h2><p class="small">Other ways a line can go on.</p>' + Object.entries(W.SIDE).map(([k, r]) => { const w = s.women[k], likes = Object.entries(r.weights).sort((a, b) => b[1] - a[1])[0][0];
        return `<div class="who">${media('portrait.' + k)}<h3>${r.name}</h3><small>${r.age}. ${esc(W.say(s, r.job))}</small><p>${esc(W.say(s, r.bio))}</p>${bar('Closeness', w.bond)}<p>Likes ${W.TRAITS[likes].name.toLowerCase()}. ${w.preg && w.preg.known ? `<span class="${w.preg.by === 'you' ? 'mine' : 'mark'}">Pregnant, ${w.preg.by === 'you' ? 'and it is yours' : 'by ' + W.RIVALS[w.preg.by].name}.</span>` : w.on ? (w.bond >= r.tryAt || k === 'tess' ? 'It could happen.' : 'She is being careful.') : ''}</p></div>`; }).join('');
    },
    you() {
      let h = `<h2>${esc(s.name + ' ' + s.line)}</h2><p class="small">${W.YOU_AGE}. The last of them, so far.</p>` + Object.entries(W.TRAITS).map(([k, t]) => bar(t.name, s.you[k], 1)).join('');
      h += bar('Watching', s.taste) + '<p class="small">Watching is your taste for being the one who sees. It opens choices that other men do not get.</p>';
      h += `<p>Fertility tonight: ${word(W.virility(s) / 1.15 * 100, ['poor', 'poor', 'fair', 'good', 'very good'])}${s.vitamins ? ', with supplements for ' + s.vitamins + ' more days' : ''}${s.boost ? '. What you saw is still in your blood, and it helps' : ''}.</p>`;
      return h + '<h3>Journal</h3><div class="log">' + s.log.slice(-40).reverse().map((l, i, a) => (i === 0 || a[i - 1].d !== l.d ? '<b>Day ' + l.d + '</b>' : '') + '<p>' + esc(l.t) + '</p>').join('') + '</div>';
    }
  };

  function start() {
    const old = load();
    return `<div class="start">${media('start') || tree()}<div class="pitch"><div><h1>Who She Chose</h1><p class="small">A game about natural selection</p>
      <div class="row">${old ? `<button class="btn" id="continue">${old.over ? 'See your ending' : 'Continue, day ' + old.day}</button><button class="btn quiet" id="new">New game</button>` : '<button class="btn" id="new">I am 18 or older. Begin</button>'}</div></div>
      <div><p>You are the last of your family. The woman you live with wants a child this summer, and four other men have noticed her. Compete, spy, bargain, look elsewhere, or open the door and watch. You may also do nothing, and let it end with you.</p>
      <p class="small">For adults only. Contains infidelity, voyeurism, cuckolding and pregnancy. Everyone in it is an adult and makes their own choices. Nothing is shown graphically.</p></div></div></div>`;
  }
  function setup() {
    const opts = (name, o, d) => '<div class="opts">' + Object.entries(o).map(([k, v]) => `<label><input type="radio" id="${name}-${k}" name="${name}" value="${k}" ${k == d ? 'checked' : ''}><b>${v.name}</b><small>${v.note}</small></label>`).join('') + '</div>';
    return `<form class="setup" id="setup"><h1>Before the summer</h1>
      <fieldset class="names"><label>Your name<input id="n1" maxlength="16" value="Adam" autocomplete="off"></label><label>Your family name<input id="n2" maxlength="16" value="Vale" autocomplete="off"></label><label>Her name<input id="n3" maxlength="16" value="Mara" autocomplete="off"></label></fieldset>
      <fieldset><legend>What you were born with</legend>${opts('origin', W.ORIGINS, 'keeper')}</fieldset>
      <fieldset><legend>How long the summer is</legend>${opts('length', W.LENGTHS, 56)}</fieldset>
      <fieldset><legend>How hard the rivals push</legend>${opts('pressure', W.PRESSURE, 'standard')}</fieldset>
      <div class="row"><button class="btn">Start day one</button><button class="btn quiet" type="button" id="back">Back</button></div></form>`;
  }
  function story() {
    const q = W.scene(s), last = s.last;
    const said = last && last.text ? '<p>' + esc(last.text) + '</p>' : '';
    if (q) return (last && last.text && q.id !== 'opening' ? `<div class="story">${said}</div>` : '') + media('scene.' + q.id, q.arg)
      + `<div class="story"><h1>${esc(q.title)}</h1>${paras(q.text)}</div><div class="choices">${q.choices.map(c => `<button data-choice="${c.i}"><span>${esc(c.label)}</span>${c.hint ? `<small>${esc(c.hint)}</small>` : ''}</button>`).join('')}</div>`;
    const news = (s.news || []).filter(n => n.d === s.day || (n.d === s.day - 1 && s.phase === 0)).map(n => n.t);
    const intro = s.phase === 0 && W.weekday(s) === 0 ? `<p>${W.NOTES[(s.day - 1) / 7 | 0] || ''}</p>` : '';
    const acts = W.actions(s), by = {}; for (const a of acts) (by[a.where] = by[a.where] || []).push(a);
    const p = s.plan[s.phase], where = s.gone ? '' : W.herHome(s) ? s.herName + ' is here' : '';
    const nowline = s.gone ? '' : W.herHome(s) ? `${s.herName} is at home.` : p.secret && !s.open ? `${s.herName} is out. ${p.said}, she says.` : p.place === 'home' ? `${W.RIVALS[p.r].name} is here.` : `${s.herName}: ${p.said[0].toLowerCase() === 'w' ? p.said : 'at ' + p.said.replace(/^The /, 'the ')}.`;
    return (last ? media(last.id) : '') + `<div class="story"><h1>${W.DAYS[W.weekday(s)]} ${W.PHASES[s.phase].toLowerCase()}</h1>${said || intro || '<p>The day is yours.</p>'}${said && intro ? intro : ''}</div>`
      + (news.length ? `<div class="news">${paras(news)}</div>` : '') + `<p class="small">${esc(nowline)}</p>`
      + '<div class="places">' + Object.keys(by).map(k => `<section class="place"><h3>${W.PLACES[k]}${k === 'home' && where ? ` <small>${esc(where)}</small>` : ''}</h3>${by[k].map(a => `<button class="act ${a.id === 'love' ? 'hot' : ''}" data-act="${a.id}" ${a.why ? 'disabled' : ''}><b>${esc(a.label)}</b><small class="c">${a.why ? a.why : [a.money ? '$' + a.money : '', a.cost ? a.cost + ' energy' : ''].filter(Boolean).join(', ')}</small>${a.hint ? `<small style="width:100%">${esc(a.hint)}</small>` : ''}</button>`).join('')}</section>`).join('')
      + '</div><p style="margin-top:20px"><button class="btn quiet" id="skip">Let the rest of the day go by</button></p>';
  }
  function game() {
    const T = { her: esc(s.herName), rivals: 'Rivals', others: 'Others', you: 'You' };
    return `<div class="game ${side ? 'side' : ''}"><header class="top"><h2>Day ${s.day}<small>of ${s.length}, ${W.PHASES[s.phase].toLowerCase()}</small></h2><span class="stat"><b>${Math.round(s.energy)}</b><small>energy</small></span><span class="stat"><b>$${s.money}</b><small>rent $210 on Sunday</small></span><button class="link" id="quit">Menu</button></header>
      <main aria-live="polite">${story()}</main><aside><div class="tabs" role="tablist"><button class="now" role="tab" data-tab="now" aria-selected="${!side}">Today</button>${Object.entries(T).map(([k, n]) => `<button role="tab" data-tab="${k}" aria-selected="${tab === k && (side || innerWidth > 860)}">${n}</button>`).join('')}</div><div class="panel">${PANELS[tab]()}</div></aside></div>`;
  }
  function ending() {
    const o = s.over, men = [['you', s.name], ...Object.entries(W.RIVALS).map(([k, r]) => [k, r.name])].sort((a, b) => o.tally[b[0]] - o.tally[a[0]]);
    return `<div class="end">${media('ending.' + o.id)}<p class="small">After ${s.length} days</p><h1>${esc(o.title)}</h1><div class="story">${paras(o.text)}</div>
      <ul class="tally" aria-label="Children by father">${men.map(([k, n]) => `<li class="${k}"><b>${esc(n)}</b><span class="kids">${o.tally[k] ? '<i></i>'.repeat(o.tally[k]) + (o.tally[k] === 1 ? 'one child' : o.tally[k] + ' children') : 'no children'}</span></li>`).join('')}</ul>
      <div style="max-width:440px">${pedigree(true)}</div><p style="margin-top:22px">She was drawn to ${Object.entries(s.her.weights).sort((a, b) => b[1] - a[1]).slice(0, 2).map(x => W.TRAITS[x[0]].name.toLowerCase()).join(', then ')}. Next time she may not be.</p>
      <button class="btn" id="new">Play again</button></div>`;
  }
  function draw(top) {
    $.innerHTML = (screen === 'start' ? start() : screen === 'setup' ? setup() : s.over ? ending() : game())
      + (ask ? '<div class="ask" role="dialog" aria-modal="true" aria-labelledby="askt"><div><h2 id="askt">Start over?</h2><p>Your current game will be replaced.</p><div class="row"><button class="btn" id="yes">Start over</button><button class="btn quiet" id="no">Keep playing</button></div></div></div>' : '');
    if (ask) document.getElementById('no').focus();
    if (top) scrollTo(0, 0);
  }
  $.addEventListener('click', e => {
    const b = e.target.closest('button'); if (!b || b.disabled) return; const d = b.dataset;
    if (d.choice) { W.choose(s, +d.choice); save(); draw(1); }
    else if (d.act) { W.act(s, d.act); save(); draw(1); }
    else if (d.tab) { side = d.tab !== 'now'; if (side) tab = d.tab; draw(); const f = $.querySelector(`[data-tab="${d.tab}"]`); if (f) f.focus(); }
    else if (b.id === 'skip') { W.skipDay(s); save(); draw(1); }
    else if (b.id === 'continue') { s = load(); screen = 'game'; draw(1); }
    else if (b.id === 'new') { const o = load(); if (o && !o.over) ask = true; else screen = 'setup'; draw(!ask); }
    else if (b.id === 'yes') { ask = false; screen = 'setup'; draw(1); }
    else if (b.id === 'no') { ask = false; draw(); }
    else if (b.id === 'back' || b.id === 'quit') { screen = 'start'; draw(1); }
  });
  $.addEventListener('submit', e => {
    e.preventDefault(); const v = i => document.getElementById(i).value.trim(), r = n => e.target.elements[n].value;
    s = W.newGame({ name: v('n1'), line: v('n2'), her: v('n3'), origin: r('origin'), length: r('length'), pressure: r('pressure') });
    screen = 'game'; tab = 'her'; side = false; save(); draw(1);
  });
  $.addEventListener('error', e => { if (e.target.classList && e.target.classList.contains('media')) e.target.remove(); }, true);
  draw();
})(globalThis.WSC);
