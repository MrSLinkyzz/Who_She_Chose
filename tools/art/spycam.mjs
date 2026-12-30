// What the spycam sees: her with each rival, at his place or at hers. 768 x 576 drawing units.
// Everyone stays clothed. The order of the frames is global.wsc_cam_ids in scr_spycam.
import {bust,mix} from './portraits.mjs';

const W=768,H=576;
let sd=1;const rnd=()=>(sd=sd*16807%2147483647)/2147483647;
const n1=v=>+v.toFixed(1);

// One room for each home
const ROOMS={
 dorian:{wall:'#b97a62',wall2:'#7e4a48',floor:'#6a4440',wood:'#7a4a3c',bed:'#e8d6c0',cover:'#c8703e',lamp:'#ffc070',curtain:'#f0dcc0'},
 victor:{wall:'#7d8aa8',wall2:'#4a5474',floor:'#4a4c62',wood:'#c8c0bc',bed:'#eef0f4',cover:'#4e6090',lamp:'#ffe0a8',curtain:'#a8b4cc'},
 eli:{wall:'#8a6a9a',wall2:'#4e3a6a',floor:'#5a3e4a',wood:'#8a5a48',bed:'#e6d4e0',cover:'#7a4bb8',lamp:'#ffb878',curtain:'#e8c8d8'},
 jonah:{wall:'#c8b48a',wall2:'#7e8a6a',floor:'#7a5a44',wood:'#9a6a48',bed:'#f4e6c8',cover:'#5e9a78',lamp:'#ffc878',curtain:'#e8d8b0'},
 her:{wall:'#e0b0a8',wall2:'#a86a78',floor:'#7a5058',wood:'#b07a68',bed:'#fff0e8',cover:'#e0808a',lamp:'#ffd0a0',curtain:'#f8d8d0'}
};

function painter(){
 const o=[];
 const ink=c=>mix(c,'#2a1618',.68);
 const P=(d,f,ex='')=>o.push(`<path d="${d}" fill="${f}" ${ex}/>`);
 const S=(d,f,w=1.8,ex='')=>o.push(`<path d="${d}" fill="${f}" stroke="${ink(f)}" stroke-width="${w}" stroke-linejoin="round" stroke-linecap="round" ${ex}/>`);
 const R=(x,y,w,h,f,r=0,ex='',line=1.8)=>o.push(`<rect x="${n1(x)}" y="${n1(y)}" width="${n1(w)}" height="${n1(h)}" rx="${r}" fill="${f}" ${line?`stroke="${ink(f)}" stroke-width="${line}"`:''} ${ex}/>`);
 const E=(x,y,rx,ry,f,ex='')=>o.push(`<ellipse cx="${n1(x)}" cy="${n1(y)}" rx="${n1(rx)}" ry="${n1(ry)}" fill="${f}" ${ex}/>`);
 const Ln=(d,c,w=1.6,ex='')=>o.push(`<path d="${d}" fill="none" stroke="${c}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round" ${ex}/>`);
 const G=(t,fn)=>{o.push(`<g ${t}>`);fn();o.push('</g>')};
 return{o,ink,P,S,R,E,Ln,G};
}

function defs(r){
 return `<defs>
 <linearGradient id="wall" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="${mix(r.wall,'#ffe0b8',.18)}"/><stop offset=".55" stop-color="${r.wall}"/><stop offset="1" stop-color="${r.wall2}"/></linearGradient>
 <linearGradient id="night" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#181d3f"/><stop offset=".6" stop-color="#3d4572"/><stop offset="1" stop-color="#b27c87"/></linearGradient>
 <radialGradient id="glow"><stop offset="0" stop-color="${r.lamp}" stop-opacity=".85"/><stop offset=".4" stop-color="${r.lamp}" stop-opacity=".3"/><stop offset="1" stop-color="${r.lamp}" stop-opacity="0"/></radialGradient>
 <radialGradient id="vig" cx=".5" cy=".45" r=".75"><stop offset=".55" stop-color="#2a1020" stop-opacity="0"/><stop offset="1" stop-color="#2a1020" stop-opacity=".6"/></radialGradient>
 <linearGradient id="shade" x1="0" y1="0" x2="1" y2="0"><stop offset=".45" stop-color="#2a1020" stop-opacity="0"/><stop offset="1" stop-color="#2a1020" stop-opacity=".35"/></linearGradient>
 <linearGradient id="down" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2a1020" stop-opacity="0"/><stop offset="1" stop-color="#2a1020" stop-opacity=".4"/></linearGradient>
 <filter id="f2" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="2"/></filter>
 <filter id="f6" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="6"/></filter>
 <filter id="f14" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="14"/></filter>
 </defs>`;
}

// The night town, seen through glass
function outside(g,x,y,w,h,id){
 const{o,P,R,E}=g;
 o.push(`<clipPath id="${id}"><rect x="${x}" y="${y}" width="${w}" height="${h}"/></clipPath><g clip-path="url(#${id})"><rect x="${x}" y="${y}" width="${w}" height="${h}" fill="url(#night)"/>`);
 for(let i=0;i<w/8;i++)E(x+rnd()*w,y+rnd()*h*.5,1,1,'#fff4dc','opacity=".7"');
 E(x+w*.72,y+h*.24,40,40,'#e5d7be','opacity=".25" filter="url(#f14)"');E(x+w*.72,y+h*.24,13,13,'#e5d7be');
 P(`M${x} ${y+h*.62}Q${x+w*.3} ${y+h*.45} ${x+w*.55} ${y+h*.6}T${x+w} ${y+h*.55}V${y+h}H${x}Z`,'#3d4165');
 P(`M${x} ${y+h*.74}Q${x+w*.4} ${y+h*.62} ${x+w} ${y+h*.72}V${y+h}H${x}Z`,'#283949');
 for(let bx=x-10;bx<x+w;bx+=26+rnd()*20){const bh=30+rnd()*50,bw=24+rnd()*16;R(bx,y+h-bh,bw,bh+2,mix('#63647d','#283949',rnd()*.6),0,'',0);for(let i=0;i<3;i++)if(rnd()<.6)R(bx+5+rnd()*(bw-12),y+h-bh+8+rnd()*(bh-16),5,6,'#ffd08a',1,'',0)}
 o.push('</g>');
}
function windowAt(g,r,x,y,w,h,id,open=0){
 const{R,P,Ln}=g;const fr=mix(r.wood,'#fff0dc',.45);
 R(x-10,y-10,w+20,h+20,fr,3);outside(g,x,y,w,h,id);
 P(`M${x+w*.08} ${y+h*.8}L${x+w*.45} ${y+4}H${x+w*.62}L${x+w*.08} ${y+h}Z`,'#fff','opacity=".1"');
 R(x+w/2-3,y,6,h,fr,0,'',1);R(x,y+h*.45,w,5,fr,0,'',1);R(x-16,y+h+8,w+32,10,fr,2);
 if(open)Ln(`M${x+w/2+3} ${y}L${x+w+40} ${y-20}V${y+h+20}L${x+w/2+3} ${y+h}`,fr,6);
}
function curtain(g,x,y,w,h,c,flip=1){
 const{S,Ln,P}=g;
 const d=`M${x} ${y}H${x+w}C${x+w-10*flip} ${y+h*.4} ${x+w+12*flip} ${y+h*.7} ${x+w+6*flip} ${y+h}Q${x+w*.5} ${y+h+12} ${x-4*flip} ${y+h}C${x+8*flip} ${y+h*.6} ${x-6*flip} ${y+h*.3} ${x} ${y}Z`;
 S(d,c,1.6,'fill-opacity=".92"');
 for(let i=1;i<4;i++){const cx=x+w*i/4;Ln(`M${cx} ${y+4}C${cx-6} ${y+h*.4} ${cx+8} ${y+h*.7} ${cx+2} ${y+h}`,mix(c,'#4a2a38',.3),5,'opacity=".45" filter="url(#f2)"')}
 P(`M${x+w*.7} ${y}H${x+w}V${y+h}H${x+w*.7}Z`,'#2a1020','opacity=".12"');
}
function lamp(g,r,x,y){
 const{S,R,E}=g;
 E(x,y,230,200,'url(#glow)');
 R(x-4,y+20,8,50,mix(r.wood,'#2a1618',.3),2);E(x,y+72,22,7,mix(r.wood,'#2a1618',.3));
 S(`M${x-22} ${y-24}H${x+22}L${x+34} ${y+22}H${x-34}Z`,mix(r.lamp,'#fff8e8',.4));
 E(x,y,60,50,'url(#glow)');
}
function plant(g,x,y,s=1){
 const{S,P}=g;
 for(let i=0;i<9;i++){const a=-1.3+i*.32,l=(50+rnd()*40)*s,tx=x+Math.sin(a)*l,ty=y-Math.cos(a)*l;const c=mix('#4f8a58','#2c4a3c',rnd()*.6);S(`M${x} ${y}Q${x+(tx-x)*.3-12*s} ${y+(ty-y)*.6} ${tx} ${ty}Q${x+(tx-x)*.7+10*s} ${y+(ty-y)*.5} ${x} ${y}Z`,c,1.3)}
 S(`M${x-20*s} ${y}H${x+20*s}L${x+15*s} ${y+36*s}H${x-15*s}Z`,'#c07050');P(`M${x+6*s} ${y}H${x+20*s}L${x+15*s} ${y+36*s}H${x+5*s}Z`,'#2a1020','opacity=".2"');
}
function frame(g,x,y,w,h,c){const{R,P}=g;R(x,y,w,h,'#8a5a48',2);R(x+7,y+7,w-14,h-14,c,1,'',1);P(`M${x+8} ${y+h-8}Q${x+w*.4} ${y+h*.4} ${x+w-8} ${y+h*.7}V${y+h-8}Z`,mix(c,'#3a2a40',.4))}
function books(g,x,y,w){const{R}=g;R(x-6,y,w+12,8,'#8a5a48',1);let bx=x;while(bx<x+w-10){const bw=9+rnd()*8,bh=34+rnd()*20;R(bx,y-bh,bw,bh,['#a85a4a','#5e7a8a','#c8a060','#6a8a5a','#8a5a7a'][Math.floor(rnd()*5)],1,'',1);bx+=bw+1}}
function lights(g,x0,x1,y){const{Ln,E}=g;Ln(`M${x0} ${y}Q${(x0+x1)/2} ${y+60} ${x1} ${y}`,'#3a2028',1.4);for(let i=1;i<14;i++){const t=i/14,x=x0+(x1-x0)*t,yy=y+4*t*(1-t)*30;E(x,yy+4,14,14,'url(#glow)');E(x,yy+4,3.4,4,'#fff0c0')}}

function room(g,home,r,view){
 const{o,P,S,R,E,Ln}=g;
 o.push(`<rect width="${W}" height="${H}" fill="url(#wall)"/>`);
 if(home==='dorian'){
  for(let y=0;y<420;y+=22)for(let x=(y/22%2)*-24;x<W;x+=48)R(x+1,y+1,46,20,mix(r.wall,rnd()<.5?'#e0a080':'#6a3a3a',rnd()*.35),2,'opacity=".55"',0);
  windowAt(g,r,view?470:70,60,220,250,'w1');
  curtain(g,view?440:40,44,90,320,r.curtain);curtain(g,view?630:230,44,90,320,r.curtain,-1);
  Ln(`M${view?430:30} 44H${view?730:330}`,'#3a2028',5);
  // gloves on a hook
  const gx=view?150:600;Ln(`M${gx} 90L${gx-18} 150M${gx} 90L${gx+18} 160`,'#3a2028',2);S(`M${gx-36} 150C${gx-40} 130 ${gx} 130 ${gx} 150V180H${gx-36}Z`,'#c04a3a');S(`M${gx+2} 160C${gx} 140 ${gx+38} 140 ${gx+36} 160V190H${gx+2}Z`,'#c04a3a');
  lamp(g,r,view?90:680,300);
 }
 if(home==='victor'){
  outside(g,0,0,W,400,'w1');
  for(let x=0;x<=W;x+=192)R(x-4,0,8,400,'#2e3248',0,'',1);
  R(0,396,W,12,'#2e3248',0,'',1);
  P('M60 400L260 0H330L130 400ZM420 400L620 0H650L450 400Z','#fff','opacity=".06"');
  curtain(g,-10,0,90,420,r.curtain);curtain(g,W-80,0,90,420,r.curtain,-1);
  R(0,408,W,200,r.wall2,0,'',0);
  lamp(g,r,view?120:650,320);
 }
 if(home==='eli'){
  windowAt(g,r,view?80:440,70,230,230,'w1',1);
  curtain(g,view?40:400,54,80,300,r.curtain);curtain(g,view?270:630,54,80,300,r.curtain,-1);
  // guitar on the wall
  const gx=view?620:150;
  g.G(`transform="rotate(-12 ${gx} 200)"`,()=>{R(gx-7,70,14,150,'#5a3a30',3);R(gx-11,50,22,30,'#4a2a24',4);S(`M${gx} 200C${gx+40} 200 ${gx+40} 240 ${gx+26} 256C${gx+60} 280 ${gx+50} 340 ${gx} 340C${gx-50} 340 ${gx-60} 280 ${gx-26} 256C${gx-40} 240 ${gx-40} 200 ${gx} 200Z`,'#d0904a');E(gx,262,12,12,'#3a2018');R(gx-16,300,32,7,'#4a2a24',2,'',1)});
  lights(g,0,W,24);
  // record player
  const rx=view?560:60;R(rx,380,150,60,r.wood,4);R(rx+10,366,130,16,'#3a2a30',3);E(rx+70,366,46,8,'#1e1418');E(rx+70,366,12,3,'#e0806a');
 }
 if(home==='jonah'){
  for(let x=0;x<W;x+=128)R(x,0,16,430,mix(r.wood,'#2a1618',.25),0,'opacity=".7"',1);
  R(0,0,W,22,mix(r.wood,'#2a1618',.25),0,'',1);
  windowAt(g,r,view?480:90,80,180,180,'w1');
  books(g,view?70:440,150,220);books(g,view?70:440,240,220);
  // kitchen counter and kettle
  const kx=view?420:40;R(kx,350,300,16,mix(r.wood,'#fff0dc',.3),3);R(kx+8,366,284,200,mix(r.cover,'#3a3a30',.3),2);
  S(`M${kx+60} 350C${kx+50} 310 ${kx+120} 310 ${kx+110} 350Z`,'#c86a4a');Ln(`M${kx+66} 320Q${kx+85} 296 ${kx+104} 320`,'#3a2028',4);Ln(`M${kx+108} 336L${kx+128} 318`,'#c86a4a',7);
  for(let i=0;i<3;i++)E(kx+132+i*8,300-i*22,10+i*5,12+i*5,'#fff8f0','opacity=".35" filter="url(#f6)"');
  lamp(g,r,kx+220,280);
 }
 if(home==='her'){
  windowAt(g,r,view?460:90,70,210,240,'w1');
  curtain(g,view?420:50,54,80,310,r.curtain);curtain(g,view?630:260,54,80,310,r.curtain,-1);
  frame(g,view?110:470,90,90,110,'#f0c890');frame(g,view?220:580,130,70,80,'#a8c8c0');
  lights(g,0,W,30);
  plant(g,view?690:80,380,1.2);
  lamp(g,r,view?110:660,320);
 }
 o.push(`<rect y="430" width="${W}" height="150" fill="${r.floor}"/><rect y="430" width="${W}" height="150" fill="url(#down)"/>`);
}

// A person, placed by the middle of the face
function person(g,k,x,y,s,rot,look){
 g.o.push(`<g transform="translate(${x} ${y}) rotate(${rot}) scale(${s}) translate(-200 -200)" style="isolation:isolate">${bust(k,look)}</g>`);
}
function headboard(g,r,x,y,w){
 const{S,P}=g;const c=r.wood;
 const d=`M${x} ${y+300}V${y+50}Q${x} ${y} ${x+50} ${y}H${x+w-50}Q${x+w} ${y} ${x+w} ${y+50}V${y+300}Z`;
 S(d,c);P(d,'url(#shade)');
 for(const px of[x+28,x+w/2+8]){const pw=w/2-36;const pd=`M${px} ${y+70}Q${px+pw/2} ${y+52} ${px+pw} ${y+70}Q${px+pw+10} ${y+130} ${px+pw} ${y+190}Q${px+pw/2} ${y+204} ${px} ${y+190}Q${px-10} ${y+130} ${px} ${y+70}Z`;S(pd,r.bed);P(pd,'url(#down)')}
}
function covers(g,r,y,tilt=0,c=r.cover){
 const{S,P,Ln}=g;
 const top=`M-20 ${y+tilt}C140 ${y-34} 260 ${y+22} 384 ${y-8}C520 ${y-38} 620 ${y+20} 790 ${y-tilt}`;
 const d=top+'V600H-20Z';
 S(d,c,2.2);
 S(`${top}V${y-tilt+36}C620 ${y+56} 520 ${y-2} 384 ${y+28}C260 ${y+58} 140 ${y+2} -20 ${y+tilt+36}Z`,mix(r.bed,c,.12),1.6);
 for(let i=0;i<7;i++){const x=40+i*110+rnd()*30;Ln(`M${x} ${y+56}Q${x+30} ${y+110} ${x-10} 600`,mix(c,'#2a1020',.35),8,'opacity=".35" filter="url(#f6)"');Ln(`M${x+16} ${y+60}Q${x+46} ${y+110} ${x+8} 600`,mix(c,'#fff0e0',.3),4,'opacity=".3" filter="url(#f6)"')}
 P(d,'url(#down)');P(d,'url(#shade)');
}
function sofa(g,r,y){
 const{S,P}=g;const c=mix(r.cover,'#4a3a40',.35);
 const d=`M50 ${y+400}V${y+40}Q50 ${y} 100 ${y}H668Q718 ${y} 718 ${y+40}V${y+400}Z`;S(d,c);P(d,'url(#shade)');
 S(`M20 ${y+400}V${y+130}Q20 ${y+100} 60 ${y+100}Q100 ${y+100} 100 ${y+130}V${y+400}Z`,mix(c,'#fff0e0',.08));
 S(`M668 ${y+400}V${y+130}Q668 ${y+100} 708 ${y+100}Q748 ${y+100} 748 ${y+130}V${y+400}Z`,mix(c,'#2a1020',.15));
}

// Each scene: the room, and how the two are together
const SCENES={
 dorian_his_1:{home:'dorian',view:0,pose:'stand',flip:0},
 dorian_his_2:{home:'dorian',view:1,pose:'carry',flip:1},
 dorian_hers:{home:'her',view:0,pose:'bed',flip:0},
 victor_his_1:{home:'victor',view:0,pose:'behind',flip:0},
 victor_his_2:{home:'victor',view:1,pose:'lie',flip:1},
 victor_hers:{home:'her',view:1,pose:'bed',flip:1},
 eli_his_1:{home:'eli',view:0,pose:'lie',flip:0},
 eli_his_2:{home:'eli',view:1,pose:'door',flip:1},
 eli_hers:{home:'her',view:0,pose:'sofa',flip:0},
 jonah_his_1:{home:'jonah',view:0,pose:'stand',flip:1},
 jonah_his_2:{home:'jonah',view:1,pose:'bed',flip:1},
 jonah_hers:{home:'her',view:1,pose:'sofa',flip:1}
};
export const CAMS=Object.keys(SCENES);

export function spycam(id){
 const sc=SCENES[id],r=ROOMS[sc.home],who=id.split('_')[0];
 sd=[...id].reduce((a,c)=>(a*31+c.charCodeAt(0))%2147483647,7);rnd();
 const g=painter();const{o,P,E,R}=g;
 o.push(defs(r));
 g.G('transform="translate(-8 -6) scale(1.02)" filter="url(#f2)"',()=>room(g,sc.home,r,sc.view));
 const dir=sc.flip?-1:1,X=v=>384+v*dir;
 const her={shut:1,blush:.2},him={shut:1,blush:.08};
 const pair=(hx,hy,mx,my,s,lean)=>{
  person(g,who,X(mx),my,s*1.02,-lean*dir,{...him,tilt:-5*dir});
  person(g,'her',X(hx),hy,s,lean*dir,{...her,tilt:6*dir});
 };
 // Something near the camera, out of focus, hides where the two are cut off
 const near=(c,y)=>{const d=`M-20 ${y+30}C200 ${y-20} 560 ${y-20} 790 ${y+30}V600H-20Z`;g.G('filter="url(#f6)"',()=>{P(d,mix(c,'#2a1020',.45));P(d,'url(#down)')})};
 switch(sc.pose){
 case'bed':
  headboard(g,r,100,130,568);
  pair(-64,250,66,222,.95,12);
  covers(g,r,410,16*dir);break;
 case'lie':
  headboard(g,r,60,110,648);
  person(g,who,X(66),290,1,-22*dir,{...him,tilt:-4*dir});
  person(g,'her',X(-70),246,.98,20*dir,{...her,tilt:4*dir});
  covers(g,r,430,40*dir);break;
 case'sofa':
  sofa(g,r,230);
  pair(-66,250,68,220,.98,12);
  covers(g,r,440,-12,mix(r.cover,'#fff0e0',.35));break;
 case'stand':
  pair(-72,250,74,214,1.22,11);
  near(r.wood,540);break;
 case'behind':
  person(g,who,X(56),200,1.24,-12*dir,{...him,tilt:-6*dir});
  person(g,'her',X(-50),290,1.2,10*dir,{...her,tilt:6*dir});
  near(r.wood,545);break;
 case'carry':
  person(g,who,X(60),270,1.22,-6*dir,{...him,shut:0,tilt:-8*dir});
  person(g,'her',X(-100),200,1.12,16*dir,{...her,shut:0,smile:1,tilt:6*dir});
  near(r.wood,540);break;
 case'door':
  pair(-68,250,70,216,1.14,11);
  // seen through a door left ajar
  R(-10,-10,150,600,mix(r.wood,'#2a1020',.45),0);R(640,-10,140,600,mix(r.wood,'#2a1020',.55),0);
  P('M140 0H200V576H140Z','#2a1020','opacity=".3" filter="url(#f14)"');
  near(r.wood,545);break;
 }
 // the light of the room over both of them
 E(dir>0?200:568,160,420,320,'url(#glow)','opacity=".35"');
 o.push(`<rect width="${W}" height="${H}" fill="${r.lamp}" opacity=".12" style="mix-blend-mode:soft-light"/>`);
 o.push(`<rect width="${W}" height="${H}" fill="url(#vig)"/>`);
 return `<svg xmlns="http://www.w3.org/2000/svg" width="${W}" height="${H}" viewBox="0 0 ${W} ${H}">${o.join('')}</svg>`;
}
