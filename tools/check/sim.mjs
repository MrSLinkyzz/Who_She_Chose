// Plays whole games of the GameMaker version with simple bots, without GameMaker.
// Usage: node sim.mjs [games per bot] [upgrade level of every trait and Watching, 0 to 5]
import {compile,natives} from './emu.mjs';import fs from 'fs';
const spec=fs.readFileSync('node_modules/@bscotch/gml-parser/assets/GmlSpec.xml','utf8');const nat=new Set([...spec.matchAll(/<(?:Function|Variable|Constant)[^>]*? ?Name="(\w+)"/g)].map(m=>m[1]));for(const d of fs.readdirSync('../../sprites'))nat.add(d);
const R='../../';const src=['scr_actions','scr_data','scr_engine','scr_outcomes','scr_scenes','scr_ui','scr_ui_kit','scr_ui_menus','scr_ui_screens','scr_upgrades'].map(n=>[n,fs.readFileSync(R+'scripts/'+n+'/'+n+'.gml','utf8')]);src.push(['obj_create','ui_start();'],['obj_step','ui_step();'],['obj_draw','ui_draw();']);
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
function play(b,days,pressure,start=born()){let s=F.wsc_new_game({you:'Adam',line:'Vale',her:'Mara',days,pressure,born:start,seed:1+Math.floor(Math.random()*2147483000)});let n=0,dd=0,dm=0;
 while(!s.over){if(++n>5000)throw Error('stuck');if(s.queue.length){const c=F.wsc_scene(s);seenS.add(c.name);if(/\{\w+\}|undefined|NaN/.test(JSON.stringify(c)))throw Error(JSON.stringify(c));if(!c.choices.length)throw Error('dead scene');const i=b.ch(s);seenC.add(c.name+i);if(!F.wsc_choose(s,i))throw Error('choice')}else{const a=b.act(s);seenA.add(a);if(!F.wsc_act(s,a))throw Error('act '+a);}
  if(s.stage===1&&!dd)dd=s.day;if(s.stage===2&&!dm)dm=s.day;
  for(const v of[s.bond,s.trust,s.taste,s.energy,s.suspicion,...Object.values(s.you),...Object.values(s.rivals).map(x=>x.heat)])if(!(v>=0&&v<=100))throw Error('range');if(s.money<0)throw Error('money');if(/\{\w+\}|undefined|NaN/.test(s.last_text))throw Error(s.last_text);
  if(n%40===0){F.wsc_save(s);s=F.wsc_load();}}
 if(s.day!==days)throw Error('day');s.dd=dd;s.dm=dm;return s;}
const st={};const N=+process.argv[2]||150;
for(const[d,p]of[[56,'standard'],[112,'gentle'],[112,'standard'],[112,'ruthless'],[168,'standard']]){console.log(d,p);for(const k in bots){const c={};let h=0,rc=0,g=0;for(let i=0;i<N;i++){const s=play(bots[k],d,p);c[s.ending.name]=(c[s.ending.name]||0)+1;h+=s.ending.success;(st[k]||=[]).push([s.stage,s.dd||0,s.dm||0]);rc+=s.her.preg.by!==''&&s.her.preg.by!=='you';g+=s.gone!==''}const pc=x=>Math.round(100*x/N)+'%';const q=st[k].splice(0),md=a=>{a=a.filter(x=>x).sort((x,y)=>x-y);return a.length?a[a.length>>1]:'-'};console.log(' ',k.padEnd(10),'dated',pc(q.filter(x=>x[1]).length),'~day',md(q.map(x=>x[1])),'married',pc(q.filter(x=>x[2]).length),'~day',md(q.map(x=>x[2])),'heir',pc(h).padEnd(5),'rival child',pc(rc).padEnd(5),'left',pc(g).padEnd(5),Object.entries(c).sort((a,b)=>b[1]-a[1]).map(([a,b])=>a+' '+pc(b)).join(', '));}}
for(let i=0;i<150;i++)play(bots.random,112,'ruthless',born(20));for(let i=0;i<150;i++){play({act:bots.devoted.act,ch:bots.random.ch},168,'standard',born(20));play({act:s=>Math.random()<.5?bots.watcher.act(s):bots.devoted.act(s),ch:bots.random.ch},168,'standard',born(50));}
console.log('scenes never seen:',G.wsc_scene_ids.filter(x=>!seenS.has(x)),'actions never used:',G.wsc_action_ids.filter(x=>!seenA.has(x)),'choices never picked:',G.wsc_scene_ids.flatMap(n=>G.wsc_scenes[n].choices.map((_,i)=>n+i)).filter(x=>!seenC.has(x)));
