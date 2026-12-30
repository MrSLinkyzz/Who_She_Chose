// Plays whole games of the GameMaker version with simple bots, without GameMaker.
// Usage: node sim.mjs [games per bot] [upgrade level of every trait and Watching, 0 to 5]
import {compile,natives} from './emu.mjs';import fs from 'fs';
const spec=fs.readFileSync('node_modules/@bscotch/gml-parser/assets/GmlSpec.xml','utf8');const nat=new Set([...spec.matchAll(/<(?:Function|Variable|Constant)[^>]*? ?Name="(\w+)"/g)].map(m=>m[1]));for(const k of['sprites','sounds'])for(const d of fs.readdirSync('../../'+k))nat.add(d);
const R='../../';const src=['scr_actions','scr_data','scr_engine','scr_her_texts','scr_history','scr_outcomes','scr_phone','scr_scenes','scr_spycam','scr_store','scr_texts','scr_ui','scr_ui_kit','scr_ui_menus','scr_ui_phone','scr_ui_screens','scr_upgrades'].map(n=>[n,fs.readFileSync(R+'scripts/'+n+'/'+n+'.gml','utf8')]);src.push(['obj_create','ui_start();'],['obj_step','ui_step();'],['obj_draw','ui_draw();']);
const c=compile(src,nat);if(c.errs.length){console.log(c.errs.slice(0,30));process.exit(1);}
fs.writeFileSync('game.js','globalThis.GMRUN=function(N){'+natives+'\n'+c.code+'}');console.log('native calls used:',c.used.join(' '));
(0,eval)(fs.readFileSync('game.js','utf8'));
const {F,G}=GMRUN({});
const r=a=>a[Math.floor(Math.random()*a.length)];
const TRAIN={body:'lift',charm:'mingle',status:'push',care:'read'};
const can=(s,id)=>F.wsc_actions(s).some(a=>a.name===id&&a.why==='');const first=(s,ids)=>ids.find(i=>can(s,i))||'wait';
const best=s=>F.wsc_wants_order(s)[0];const work=s=>s.money<230&&s.phase<2&&can(s,'shift');const fert=s=>F.wsc_fertile(s,s.her);const c0=s=>F.wsc_scene(s).choices[0].index;
const bots={passive:{act:()=>'wait',ch:s=>F.wsc_scene(s).choices.at(-1).index},
random:{act:s=>r(F.wsc_actions(s).filter(a=>a.why==='')).name,ch:s=>r(F.wsc_scene(s).choices).index},
worker:{act:s=>s.energy<25?'rest':s.phase<2?first(s,['shift','rest']):first(s,r([['love'],['rest'],['cook']]).concat('rest')),ch:c0},
devoted:{act:s=>{if(s.energy<25)return'rest';const at=s.her.wants.length?s.her.wants[0]:'charm';
 if(s.gone)return first(s,[r(['winback',TRAIN[at]]),'rest']);
 if(can(s,'askout'))return'askout';if(can(s,'propose'))return'propose';if(can(s,'children'))return'children';
 const here=s.plan[s.phase],saving=s.stage===1&&s.bond>60;
 if(s.phase<2&&(s.money<230||saving&&Math.random()<.75)&&can(s,'shift'))return'shift';
 if(s.stage>0&&s.phase===2&&s.trying&&fert(s)&&s.her.preg.by===''&&can(s,'love'))return'love';
 if(s.her.wants.length<2&&can(s,'talk'))return'talk';
 return first(s,[r(['join','talk','cook',saving?'talk':'date',TRAIN[at]]),r(['join',TRAIN[at],'shift']),TRAIN[at],'lift','rest'])},ch:s=>{const c=F.wsc_scene(s).choices;return(c.find(x=>/saving/.test(x.label))||c[0]).index}},
watcher:{act:s=>s.energy<25?'rest':can(s,'askout')?'askout':can(s,'propose')?'propose':can(s,'children')?'children':s.stage===0&&Math.random()<.6?first(s,['join','cook','talk','follow','rest']):work(s)?'shift':s.phase===2&&s.boost>0&&fert(s)&&s.yielded===''?first(s,['love','watch','waitup','follow','rest']):first(s,[r(['invite','yield']),'yield','watch','waitup',s.taste>=30?'confront':'follow','follow','talk','rest']),ch:s=>{const c=F.wsc_scene(s);const f=t=>c.choices.find(x=>x.label.includes(t));return(f('Stay and watch')||f('know everything')||f('No rules')||f('Say it')||(c.name==='invite'?c.choices[0]:c.choices.at(-1))).index}},
neighbour:{act:s=>s.energy<25?'rest':work(s)?'shift':s.phase===2?first(s,[r(['noor','love','cook']),'noor','rest']):s.phase===1?first(s,[r(['tess','ines']),'tess','rest']):first(s,[r(['tess','read']),'rest']),ch:c0}};
const seenS=new Set,seenA=new Set,seenC=new Set;
const LV=10*(+process.argv[3]||0);const born=(v=LV)=>({body:v,charm:v,status:v,care:v,taste:v});
function play(b,days,pressure,start=born()){let s=F.wsc_new_game({you:'Adam',line:'Vale',her:'Mara',days,pressure,born:start,seed:1+Math.floor(Math.random()*2147483000)});let n=0,dd=0,dm=0;if(b.cam)s.phone.owned.spycam=1;
 while(!s.over){if(++n>5000)throw Error('stuck');if(s.queue.length){const c=F.wsc_scene(s);seenS.add(c.name);if(/\{\w+\}|undefined|NaN/.test(JSON.stringify(c)))throw Error(JSON.stringify(c));if(!c.choices.length)throw Error('dead scene');const i=b.ch(s);seenC.add(c.name+i);if(!F.wsc_choose(s,i))throw Error('choice')}else{if(b===bots.random||b.phone)texting(s);const a=b.act(s);seenA.add(a);if(!F.wsc_act(s,a))throw Error('act '+a);}
  if(s.stage===1&&!dd)dd=s.day;if(s.stage===2&&!dm)dm=s.day;
  for(const v of[s.bond,s.trust,s.taste,s.energy,s.suspicion,...Object.values(s.you),...Object.values(s.rivals).flatMap(x=>[x.heat,x.pal])])if(!(v>=0&&v<=100))throw Error('range');if(s.money<0)throw Error('money');if(/\{\w+\}|undefined|NaN/.test(s.last_text))throw Error(s.last_text);
  for(const w of G.wsc_girl_ids){const p=F.wsc_girl(s,w).past;if(p.inside>p.sex||(p.first==='')!==(p.sex===0)||Object.values(p).some(v=>v!==v||v<0))throw Error('past '+w+JSON.stringify(p));if(F.wsc_girl(s,w).preg.by!==''&&!p.inside&&F.wsc_girl(s,w).preg.by!=='you')throw Error('pregnant without sex '+w);good(F.wsc_past_first(p));good(F.wsc_scan_age(s,F.wsc_girl(s,w).preg))}
  if(n%40===0){F.wsc_save(s);s=F.wsc_load();}}
 if(s.day!==days)throw Error('day');s.dd=dd;s.dm=dm;return s;}
// Every text must read well, and the store must sell and deliver
const said=new Set,came=new Set;const good=t=>{if(typeof t!=='string'||!t||/\{\w+\}|undefined|NaN/.test(t))throw Error('text '+t)};
const pairs=new Set;
function texting(s){for(const w of G.wsc_rival_ids){const c=s.phone.hers[w];for(const k in c.had)pairs.add(w+' '+k);for(const m of c.chat)good(m.text);if(c.number&&Math.random()<.1)F.wsc_hers_read(s,w)}for(const w of G.wsc_phone_ids){const p=s.phone.people[w];for(const k in p.had)came.add(w+' '+k);for(const m of p.chat)good(m.text);if(!p.number||Math.random()<.4)continue;const o=F.wsc_text_options(s,w);if(!o.list.length){good(o.note);continue}const x=r(o.list);good(x.text);const n=p.ask;if(!F.wsc_text_send(s,w,x.index))throw Error('send');said.add(w+' '+(n?n+x.index:'say'+x.index))}}
const st={};const N=+process.argv[2]||150;
for(const[d,p]of[[56,'standard'],[112,'gentle'],[112,'standard'],[112,'ruthless'],[168,'standard']]){console.log(d,p);for(const k in bots){const c={};let h=0,rc=0,g=0;for(let i=0;i<N;i++){const s=play(bots[k],d,p);c[s.ending.name]=(c[s.ending.name]||0)+1;h+=s.ending.success;(st[k]||=[]).push([s.stage,s.dd||0,s.dm||0]);rc+=s.her.preg.by!==''&&s.her.preg.by!=='you';g+=s.gone!==''}const pc=x=>Math.round(100*x/N)+'%';const q=st[k].splice(0),md=a=>{a=a.filter(x=>x).sort((x,y)=>x-y);return a.length?a[a.length>>1]:'-'};console.log(' ',k.padEnd(10),'dated',pc(q.filter(x=>x[1]).length),'~day',md(q.map(x=>x[1])),'married',pc(q.filter(x=>x[2]).length),'~day',md(q.map(x=>x[2])),'heir',pc(h).padEnd(5),'rival child',pc(rc).padEnd(5),'left',pc(g).padEnd(5),Object.entries(c).sort((a,b)=>b[1]-a[1]).map(([a,b])=>a+' '+pc(b)).join(', '));}}
for(let i=0;i<150;i++)play(bots.random,112,'ruthless',born(20));for(let i=0;i<150;i++){play({act:bots.devoted.act,ch:bots.random.ch},168,'standard',born(20));play({act:s=>Math.random()<.5?bots.watcher.act(s):bots.devoted.act(s),ch:bots.random.ch},168,'standard',born(50));}
console.log('scenes never seen:',G.wsc_scene_ids.filter(x=>!seenS.has(x)),'actions never used:',G.wsc_action_ids.filter(x=>!seenA.has(x)),'choices never picked:',G.wsc_scene_ids.flatMap(n=>G.wsc_scenes[n].choices.map((_,i)=>n+i)).filter(x=>!seenC.has(x)));

const every=G.wsc_phone_ids.flatMap(w=>G.wsc_texts[w].writes.map(e=>w+' '+e.key));console.log('texts that never came:',every.filter(x=>!came.has(x)),'never sent:',G.wsc_phone_ids.flatMap(w=>[...G.wsc_texts[w].says.map((_,i)=>w+' say'+i),...G.wsc_texts[w].writes.flatMap(e=>e.answers.map((_,i)=>w+' '+e.key+i))]).filter(x=>!said.has(x)));
for(const w of G.wsc_phone_ids)for(const e of[...G.wsc_texts[w].says,...G.wsc_texts[w].writes.flatMap(x=>x.answers)])for(const k in e.fx||{})if(!['bond','trust','taste','suspicion','energy','money','body','charm','status','care','heat','side','deter','pal'].includes(k))throw Error('fx '+k);
// Every single text, sent and answered in all kinds of games
for(const stage of[0,1,2])for(const open of[false,true])for(const w of G.wsc_phone_ids){const T=G.wsc_texts[w];const fresh=()=>{const s=F.wsc_new_game({you:'Adam',line:'Vale',her:'Mara',days:112,pressure:'standard',seed:1+Math.floor(Math.random()*1e9)});s.stage=stage;s.open=open;s.phone.people[w].number=true;s.plan[0]={place:'his',said:'Working late',r:'eli',secret:true,invited:false,kind:''};s.phone.people[w].about='eli';return s};
 const tell=(s,e)=>{F.wsc_fx(s,e.fx||{});for(const t of e.reply)good(F.wsc_say(s,t,w));if(e.run)good(e.run(s,w)||'kept')};
 good(F.wsc_say(fresh(),T.hello,w));for(const e of T.says){const s=fresh();if(e.cond&&typeof e.cond(s,w)!=='boolean')throw Error('cond');good(F.wsc_say(s,e.text,w));tell(s,e)}
 for(const e of T.writes)for(const a of e.answers){const s=fresh();if(e.cond&&typeof e.cond(s,w)!=='boolean')throw Error('cond '+e.key);good(F.wsc_say(s,e.text,w));if(e.on)e.on(s,w);good(F.wsc_say(s,a.text,w));tell(s,a)}}
// Every exchange between her and the rivals, one after another
let lines=0;for(const w of G.wsc_rival_ids){const s=F.wsc_new_game({you:'Adam',line:'Vale',her:'Mara',days:112,pressure:'standard',seed:7});const T=G.wsc_her_texts[w];if(T.levels.length!==5)throw Error('levels '+w);for(const x of[T.hello,...T.levels.flat(),...T.tonight,...T.couple,...G.wsc_her_texts_behind,...G.wsc_her_texts_open,...G.wsc_her_texts_fertile,...G.wsc_her_texts_hers]){s.phone.hers[w].chat=[];F.wsc_hers_add(s,w,x,0);if(s.phone.hers[w].chat.length!==x.length)throw Error('lines');for(const m of s.phone.hers[w].chat){good(m.text);if(m.text[0]==='>')throw Error(m.text);lines++}}}
console.log('her texts checked:',lines,'kinds seen in play:',pairs.size);
console.log('every text checked');
// The spycam: bought, delivered, and recording every scene at his place and at hers
{const s=F.wsc_new_game({you:'Adam',line:'Vale',her:'Mara',days:112,pressure:'standard',seed:11});s.queue=[];
 const meet=(r,place,hers)=>{const p={place,said:'Working late',r,secret:true,invited:place!=='his',kind:'sex'};if(hers)p.at_hers=true;s.rivals[r].heat=90;F.wsc_meet_rival(s,p)};
 meet('eli','his');if(s.phone.cam.clips.length)throw Error('cam without a camera');
 if(!F.wsc_buy(s,'spycam'))throw Error('buy spycam');s.day++;F.wsc_deliver(s);if(!F.wsc_has_cam(s))throw Error('spycam never came');
 for(const r of G.wsc_rival_ids){meet(r,'his');meet(r,'his');meet(r,'his',true);meet(r,'hers');meet(r,'home')}
 const shots=new Set(s.phone.cam.clips.map(c=>c.shot));for(const k of G.wsc_cam_ids)if(!shots.has(k))throw Error('never recorded '+k);
 for(const c of s.phone.cam.clips){good(F.wsc_cam_text(s,c));good(F.wsc_cam_place(s,c))}
 const frames=(fs.readFileSync('../../sprites/spr_spycam/spr_spycam.yy','utf8').match(/"\$GMSpriteFrame"/g)||[]).length;if(frames!==G.wsc_cam_ids.length)throw Error('spr_spycam frames');
 const icons=(fs.readFileSync('../../sprites/spr_icon/spr_icon.yy','utf8').match(/"\$GMSpriteFrame"/g)||[]).length;if(icons!==G.ui_icons.length)throw Error('spr_icon frames');
 for(const it of G.wsc_store_items)if(!G.ui_icons.includes(it.icon))throw Error('icon '+it.icon);
 const before=F.wsc_cam_unseen(s);F.wsc_cam_watch(s,0);if(F.wsc_cam_unseen(s)!==before-1||s.rivals[s.phone.cam.clips[0].r].known!==3)throw Error('cam watch');
 for(let i=0;i<30;i++)meet('jonah','his');if(s.phone.cam.clips.length!==24)throw Error('cam max');
 F.wsc_save(s);const back=F.wsc_load();if(back.phone.cam.clips.length!==24)throw Error('cam save');
 delete back.phone.cam;if(!F.wsc_is_game(back)||!back.phone.cam)throw Error('old save without cam');
 // In real play, with the camera on from the start
 const seen=new Set;for(let i=0;i<20;i++){const g=play({act:bots.watcher.act,ch:bots.random.ch,cam:true},168,'ruthless',born(50));for(const k in g.phone.cam.seen)seen.add(k)}
 console.log('spycam scenes seen in play:',seen.size,'of',G.wsc_cam_ids.length)}
