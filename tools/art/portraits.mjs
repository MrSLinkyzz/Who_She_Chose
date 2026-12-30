// Portraits, 400 x 400 drawing units. C holds one entry per person: colours, hair shapes and clothes.
// To add a person, add an entry here, then see docs/ART_STYLE.md.
const L='#2e0f1c';
const bez=(V,T,k=.62)=>`Q${V[0]+(T[0]-V[0])*.12} ${V[1]+(T[1]-V[1])*k} ${T[0]} ${T[1]}`;
const back=(T,N,k=.3)=>`Q${T[0]+(N[0]-T[0])*.55} ${T[1]+(N[1]-T[1])*k} ${N[0]} ${N[1]}`;
// hair front: dome from l to r, then alternating tips and valleys back from right to left
function front(h){const{l,r,dome,pts}=h;let d=`M${l[0]} ${l[1]}${dome}`;let p=r;for(let i=0;i<pts.length;i++){d+=i%2?back(p,pts[i]):bez(p,pts[i]);p=pts[i]}return d+'Z'}
const DOME={round:'C114 150 122 112 146 92C140 88 134 88 128 90C142 78 158 74 172 74C180 66 190 60 206 54C202 60 202 64 204 68C222 66 244 74 256 88C264 86 272 88 278 94C270 94 268 98 268 102C284 126 286 176 278 ',tall:'C110 170 104 146 112 120C106 122 100 126 96 132C100 108 116 90 136 84C134 78 130 74 124 72C146 64 166 64 180 68C188 58 202 52 218 52C212 58 212 62 216 66C236 64 250 72 258 84C268 82 278 86 286 94C278 96 276 100 276 106C286 116 294 128 298 144C292 140 288 140 286 142C290 176 288 206 280 ',flat:'C120 118 146 80 200 78C254 78 280 118 274 '};
export const C={
 her:{es:.95,slim:1,tilt:-6.5,part:211,soft:1,smile:1,bg:['#ffb0a8','#ff7f8a'],skin:'#ffdcc6',sh:'#f0a996',hair:'#8a4e3a',hl:'#d49a58',hd:'#50281f',eye:['#54241a','#a8604a'],lip:'#e08a80',f:1,
  backH:'M124 170C96 70 304 70 276 170C294 210 300 250 298 280C286 298 262 300 246 292H154C138 300 114 298 102 280C100 250 104 210 124 170Z',
  hf:{d:'M106 250C100 218 102 184 115 154C133 108 170 85 206 85C212 79 222 79 229 85C264 92 286 120 292 160C296 186 298 204 294 226C286 214 279 200 273 184C271 198 268 212 260 222C259 206 258 196 252 182C243 158 226 142 213 116C212 148 204 174 187 193C189 185 189 179 188 173C179 187 167 194 154 199C156 194 157 190 157 185C151 195 146 202 142 212C138 230 128 246 106 250Z',pts:[],
   lines:['M213 116C214 104 212 94 206 86','M210 112C196 98 168 104 146 132','M211 122C200 146 196 158 188 173','M206 106C176 112 146 142 128 186','M200 128C186 154 172 172 157 185','M217 112C236 104 262 122 278 160','M220 124C240 138 258 160 268 186','M122 176C114 200 114 222 116 240','M136 192C130 210 128 226 120 240']},
  side:['M114 194C98 222 91 250 92 272C93 288 90 300 80 309C90 310 98 308 105 303C105 311 102 318 97 323C109 322 119 317 126 309C127 315 126 320 123 325C134 321 142 312 146 301C153 301 161 297 168 289C155 289 144 277 145 256C148 238 143 216 140 198Z','M279 190C298 216 307 246 306 270C306 286 311 297 322 304C312 307 303 304 295 299C297 308 301 315 308 320C295 321 284 315 276 305C275 311 276 317 279 322C268 318 260 309 257 298C249 298 241 294 235 286C248 287 260 276 259 258C260 242 266 232 274 222Z'],
  sideLines:['M108 224C98 252 107 280 101 308','M122 240C112 268 128 288 120 314','M136 232C130 262 141 284 138 308','M286 220C300 248 291 278 301 306','M276 238C286 266 272 288 284 312','M266 250C270 272 260 286 268 308'],
  sideCuts:['M105 303C108 294 107 284 104 274','M126 309C130 298 128 286 124 276','M146 301C147 293 144 286 141 279','M295 299C291 290 292 280 294 272','M276 305C272 294 274 284 277 275','M257 298C256 291 259 285 262 279'],top:'her'},
 dorian:{bg:['#ffd27a','#f0943a'],skin:'#a8683f',sh:'#7d4429',hair:'#1c0f12',hl:'#5a3a3a',hd:'#0c0507',eye:['#4a2208','#d98a2c'],m:1,wide:16,beard:1,
  hf:{l:[135,190],r:[265,190],dome:'C126 116 150 84 200 82C250 84 274 116 265 190',pts:[[255,152],[252,134],[200,126],[148,134],[145,152]]},flat:1,top:'tank'},
 victor:{bg:['#93a9cf','#4e6090'],skin:'#f8d3b8',sh:'#dba085',hair:'#33272d',hl:'#61505a',hd:'#1c1218',eye:['#26324e','#7d9cd0'],m:1,narrow:1,
  hf:{l:[133,200],r:[267,200],dome:'C112 128 138 78 190 72C196 66 210 62 226 64C222 68 224 72 230 74C268 82 288 128 267 200',pts:[[256,176],[254,152],[230,156],[186,132],[158,172],[145,174]]},temples:'#a9a0a6',swept:1,top:'suit'},
 eli:{bg:['#c3a0ef','#7a4bb8'],skin:'#fbdcc6',sh:'#e2a794',hair:'#3b2530',hl:'#8a6076',hd:'#22121b',eye:['#3a1a5e','#a878e0'],m:1,stud:1,
  backH:'M124 160C92 66 308 62 278 160C292 210 296 250 306 284C286 280 280 292 268 300H132C120 290 112 280 94 286C108 250 110 210 124 160Z',
  hf:{l:[122,240],r:[282,236],dome:DOME.tall+'236',pts:[[266,272],[258,176],[240,194],[230,146],[208,200],[192,138],[162,190],[148,166],[135,258]]},top:'open'},
 jonah:{bg:['#a5dfb4','#4b9a78'],skin:'#f9d2b2',sh:'#dc9d7a',hair:'#b8602c',hl:'#f0a060',hd:'#7d3a18',eye:['#2c4a1c','#84b04a'],m:1,beard:1,glasses:1,
  hf:{l:[126,206],r:[278,204],dome:DOME.tall+'204',pts:[[266,214],[260,160],[240,184],[230,142],[204,180],[192,134],[166,178],[158,148],[138,212]]},top:'knit'},
 tess:{es:.86,slim:1,bg:['#ffd9a0','#d98a52'],skin:'#f6c9a4',sh:'#d8946e',hair:'#e2ae54',hl:'#fff0b8',hd:'#a87428',eye:['#1e4468','#5fa8dc'],lip:'#c4604e',f:1,freckles:1,bun:1,
  hf:{l:[126,214],r:[274,214],dome:DOME.round+'214',pts:[[259,254],[255,172],[234,180],[214,130],[176,186],[170,142],[149,190],[148,168],[141,256]]},top:'dung'},
 noor:{es:.95,bg:['#8fe0dc','#2f8a98'],skin:'#b87a52',sh:'#8a5134',hair:'#21131c',hl:'#6a4a68',hd:'#0f070c',eye:['#3c1a08','#b8702c'],lip:'#b83a4c',f:1,hoops:1,
  backH:'M122 168C78 60 322 60 278 168C318 190 304 226 316 252C304 274 312 296 288 302C270 320 250 300 236 300H164C150 300 130 320 112 302C88 296 96 274 84 252C96 226 82 190 122 168Z',
  hf:{l:[120,224],r:[281,224],dome:'C106 200 96 190 104 172C94 160 96 142 108 134C106 112 122 96 140 94C150 76 174 68 192 74C212 62 240 70 252 86C274 88 290 106 288 128C304 140 304 160 294 172C303 190 294 204 281 224',pts:[[266,250],[260,178],[246,192],[222,132],[190,182],[170,140],[150,196],[142,176],[135,250]]},top:'noor'},
 ines:{es:.92,bg:['#e9ff8c','#a8cf3a'],skin:'#eebd94',sh:'#c58660',hair:'#241a30',hl:'#6b5c94',hd:'#120b1a',eye:['#3a2018','#a06840'],lip:'#b02c48',f:1,glasses:1,
  backH:'M122 160C100 62 300 62 278 160C290 210 294 260 290 296C270 304 252 300 244 292H156C148 300 130 304 110 296C106 260 110 210 122 160Z',
  hf:{l:[118,268],r:[282,268],dome:'C106 130 140 72 200 72C260 72 294 130 282 268',pts:[[262,284],[260,184],[246,190],[240,176],[218,192],[212,176],[190,192],[184,176],[162,190],[142,184],[138,284]]},top:'blazer'},
 you:{bg:['#ff9aa8','#a83a5c'],skin:'#fbd3b6',sh:'#dfa083',hair:'#5e3528',hl:'#b0765a',hd:'#3a1c16',eye:['#4a2410','#c08040'],m:1,
  hf:{l:[124,210],r:[280,208],dome:'C98 150 112 120 122 98C126 104 130 106 134 106C146 74 164 62 178 54C180 62 184 66 190 66C206 50 228 50 246 56C242 64 244 70 248 74C268 84 280 100 290 118C284 118 280 122 280 128C288 150 288 180 280 208',pts:[[268,206],[262,160],[238,190],[232,140],[204,188],[198,136],[172,190],[160,146],[138,208]]},top:'hoodie'}
};
// Head proportions. The shapes above are drawn with tall hair and low eyes, and these settle them:
// HAIR moves a height on the hair (left) to where it belongs (right), and UPS lifts each feature.
const HAIR=[[50,72],[190,178],[225,218],[262,262]];
const RISE=14; // how far the head then moves up in the circle
const UPS={w:{none:0,eyes:12,ears:10,hoops:3,cheeks:8,nose:6,mouth:3},m:{none:0,eyes:11,ears:9,cheeks:7,nose:7,mouth:6}};
const JAW=.89; // the men's faces are this much shorter below the eyes
const hy=y=>{y=+y;if(y<=HAIR[0][0])return y+HAIR[0][1]-HAIR[0][0];for(let i=1;i<HAIR.length;i++){const[a,A]=HAIR[i-1],[b,B]=HAIR[i];if(y<=b)return A+(y-a)*(B-A)/(b-a)}return y};
// the same for a whole path. Only capital commands hold real positions
const settle=d=>d.replace(/([A-Za-z])([^A-Za-z]*)/g,(m,k,v)=>{if(!/[MLCQV]/.test(k))return m;let i=0;return k+v.replace(/-?[\d.]+/g,n=>(k==='V'||i++%2)?+hy(n).toFixed(1):n)});
const hx=h=>[1,3,5].map(i=>parseInt(h.slice(i,i+2),16));
export const mix=(a,b,q)=>{const A=hx(a),B=hx(b);return'#'+A.map((v,i)=>Math.round(v+(B[i]-v)*q).toString(16).padStart(2,'0')).join('')};
// bust(k, look) gives the same person without the circle, for use in a scene. look: { shut, tilt, smile, blush }
export const bust=(k,look={})=>portrait(k,look);
export function portrait(k,look){const c={...C[k]};if(look){c.tilt=look.tilt??0;c.smile=look.smile??0}c.sh=mix(c.skin,'#9a4a40',.4);const warm=k==='dorian'||k==='tess';
 if(c.backH)c.backH=settle(c.backH);if(c.side)c.side=c.side.map(settle);const o=[],f=c.f,UP=UPS[f?'w':'m'];let sd=k.length*977+k.charCodeAt(0);const rnd=()=>(sd=sd*16807%2147483647)/2147483647;
 const L=mix(c.sh,'#2a0e14',.78),HL=mix(c.hd,'#120608',.45),dk=mix(c.sh,'#5a1c20',.35);const edge=q=>q[0]==='#'&&q.length===7?mix(q,'#2a1618',.7):q.startsWith('url(#h')||q===c.hair?HL:mix(c.sh,'#2c1214',.72);const S=(d,fill,w=3,ex='')=>o.push(`<path d="${d}" fill="${fill}" stroke="${edge(fill)}" stroke-width="${w*.56}" stroke-linejoin="round" stroke-linecap="round" ${ex}/>`);const P=(d,fill,ex='')=>o.push(`<path d="${d}" fill="${fill}" ${ex}/>`);const Ln=(d,w=2.5,col=L,ex='')=>o.push(`<path d="${d}" fill="none" stroke="${col}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round" ${ex}/>`);
 const HD=(c.tilt?`<g transform="rotate(${c.tilt} 200 270)">`:'<g>')+(f?'<g transform="translate(-2 4) scale(1.01 .995)">':'<g transform="translate(-1 -5) scale(1.005 1.005)">');const W=c.wide||0;
 const curly=k==='noor';
 const strand=(x0,y0,cx,cy,x1,y1,col,w,op)=>{let d;if(curly){d=`M${x0} ${y0}`;const n=9,ph=x1*.07+rnd()*.7;for(let i=1;i<=n;i++){const q=i/n,a=(1-q)*(1-q),b=2*q*(1-q),e=q*q;d+=`L${(a*x0+b*cx+e*x1+Math.sin(q*15+ph)*4.2).toFixed(1)} ${(a*y0+b*cy+e*y1).toFixed(1)}`}}else d=`M${x0.toFixed(1)} ${y0.toFixed(1)}Q${cx.toFixed(1)} ${cy.toFixed(1)} ${x1.toFixed(1)} ${y1.toFixed(1)}`;o.push(`<path d="${d}" fill="none" stroke="${col}" stroke-width="${w.toFixed(2)}" stroke-linecap="round" stroke-linejoin="round" opacity="${op.toFixed(2)}"/>`)};
 const down=(id,d,x0,x1,n)=>{o.push(`<clipPath id="${id}"><path d="${d}"/></clipPath><g clip-path="url(#${id})">`);for(let i=0;i<n;i++){const u=rnd(),x=x0+(x1-x0)*u,q=(x-200);strand(200+q*.55,90,200+q*.98,190,200+q*1.05+rnd()*8-4,380,rnd()<.6?mix(c.hd,'#080204',.3):mix(c.hair,c.hl,.35),.5+rnd()*1.7,.25+rnd()*.4)}o.push('</g>')};
 const face0=c.slim?'M137 178C136 206 138 224 148 239C161 258 186 284 200 284C214 284 239 258 252 239C262 224 264 206 263 178C261 128 240 106 200 106C160 106 139 128 137 178Z':f?'M134 178C132 216 135 238 150 254C166 270 186 283 200 283C214 283 234 270 250 254C265 238 268 216 266 178C264 128 240 106 200 106C160 106 136 128 134 178Z':'M133 176C131 214 135 238 143 256C151 273 174 294 189 296H211C226 294 249 273 257 256C265 238 269 214 267 176C264 126 242 104 200 104C158 104 136 126 133 176Z';
 const face=f?face0:face0.replace(/ (\d+)/g,(m,y)=>' '+(y>230?(230+(y-230)*JAW).toFixed(1):y));
 const hf=c.hf.d||settle(front(c.hf));
 const lift=n=>o.push(`<g transform="translate(0 ${-UP[n]})">`),end=()=>o.push('</g>');
 o.push(`<defs><clipPath id="c"><circle cx="200" cy="200" r="190"/></clipPath><clipPath id="fc"><path d="${face}"/></clipPath><clipPath id="hc"><path d="${hf}"/></clipPath><filter id="b1" filterUnits="userSpaceOnUse" x="-100" y="-100" width="600" height="640"><feGaussianBlur stdDeviation=".9"/></filter><filter id="b2" filterUnits="userSpaceOnUse" x="-100" y="-100" width="600" height="640"><feGaussianBlur stdDeviation="2"/></filter><filter id="b4" filterUnits="userSpaceOnUse" x="-100" y="-100" width="600" height="640"><feGaussianBlur stdDeviation="4.5"/></filter><filter id="b9" filterUnits="userSpaceOnUse" x="-100" y="-100" width="600" height="640"><feGaussianBlur stdDeviation="10"/></filter><mask id="sh"><path d="M104 150Q200 82 296 150" fill="none" stroke="#fff" stroke-width="24" filter="url(#b9)"/><path d="M112 148Q200 88 288 148" fill="none" stroke="#fff" stroke-width="10" filter="url(#b4)"/></mask><linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="${c.bg[0]}"/><stop offset="1" stop-color="${c.bg[1]}"/></linearGradient><linearGradient id="ey" x1="0" y1="0" x2="0" y2="1"><stop offset=".15" stop-color="${c.eye[0]}"/><stop offset="1" stop-color="${c.eye[1]}"/></linearGradient><linearGradient id="hg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${c.hair}"/><stop offset="1" stop-color="${c.hd}"/></linearGradient></defs>`);
 // the backdrop, far out of focus: gold under a dusty blue, thin pink clouds, far hills, a sea of mist and dark treetops
 const tint=(q,a=.16)=>mix(mix(q,c.bg[0],.2),c.bg[1],warm?a*.4:a);
 o.push(`<linearGradient id="wg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${tint('#6c8cb4',.3)}"/><stop offset=".28" stop-color="${tint('#a8b4bc',.2)}"/><stop offset=".48" stop-color="${tint('#f0d498',.1)}"/><stop offset=".6" stop-color="${tint('#f4b888',.1)}"/></linearGradient><filter id="mist" filterUnits="userSpaceOnUse" x="-20" y="180" width="440" height="230"><feTurbulence type="fractalNoise" baseFrequency=".03 .05" numOctaves="4" seed="${k.length+2}"/><feDisplacementMap in="SourceGraphic" scale="16" xChannelSelector="R" yChannelSelector="G"/></filter>`);
 const before=o.length;
 o.push(`<circle cx="200" cy="200" r="198" fill="#fff3e0"/><g clip-path="url(#c)"><g filter="url(#b9)"><rect x="-40" y="-40" width="480" height="480" fill="url(#wg)"/>`);
 for(let i=0;i<16;i++){const X=rnd()*400,Y=62+rnd()*92,w=9+rnd()*24;o.push(`<path d="M${(X-w).toFixed(0)} ${Y.toFixed(0)}q${(w*.7).toFixed(0)} -4 ${w.toFixed(0)} -1q${(w*.5).toFixed(0)} -4 ${w.toFixed(0)} -2q${(-w*.6).toFixed(0)} 5 ${(-w).toFixed(0)} 4q${(-w*.6).toFixed(0)} 2 ${(-w).toFixed(0)} -1Z" fill="${rnd()<.6?'#f0a898':'#fbe0c0'}" opacity="${(.45+rnd()*.35).toFixed(2)}"/>`)}
 o.push(`<path d="M-10 238Q40 226 84 234T170 230T262 234T330 226T420 236V290H-10Z" fill="${tint('#8a7c8c')}"/>`);
 const bank=(y,n,h,a,b)=>{let u='',v='';for(let i=0;i<n;i++){const X=rnd()*420-10,Y=y+rnd()*h,R=5+rnd()*9;u+=`<ellipse cx="${X.toFixed(0)}" cy="${Y.toFixed(0)}" rx="${(R*1.7).toFixed(1)}" ry="${(R*.75).toFixed(1)}"/>`;v+=`<ellipse cx="${(X-3).toFixed(0)}" cy="${(Y-R*.36).toFixed(0)}" rx="${(R*1.2).toFixed(1)}" ry="${(R*.36).toFixed(1)}"/>`}o.push(`<g filter="url(#mist)"><g fill="${a}">${u}</g><g fill="${b}">${v}</g></g>`)};
 bank(246,90,22,tint('#b49ca4',.12),tint('#f6d4bc',.06));
 o.push(`<path d="M-10 286Q30 262 76 274T150 282T262 276T334 262T420 278V340H-10Z" fill="${tint('#58625c')}"/><path d="M-10 296Q46 280 96 290T220 296T340 280T420 294V340H-10Z" fill="${tint('#465248')}"/>`);
 bank(300,70,22,tint('#c89c98',.12),tint('#f8ccb0',.06));
 {let d='';for(let i=0;i<150;i++){const X=rnd()*420-10,Y=338+Math.sin(X*.05)*7+rnd()*66-Math.abs(X-200)*.09,R=4+rnd()*8;d+=`<circle cx="${X.toFixed(0)}" cy="${Y.toFixed(0)}" r="${R.toFixed(1)}"/>`}o.push(`<g filter="url(#mist)" fill="${tint('#37433a',.12)}">${d}</g>`);let e='';for(let i=0;i<80;i++){const X=rnd()*420-10,Y=340+Math.sin(X*.05)*7+rnd()*50-Math.abs(X-200)*.09;e+=`<ellipse cx="${X.toFixed(0)}" cy="${Y.toFixed(0)}" rx="4.5" ry="2"/>`}o.push(`<g filter="url(#mist)" fill="${tint('#7c7a52',.1)}">${e}</g>`)}
 o.push('</g><g>');
 o.push('</g><g>');
 if(look){o.length=before;o.push('<g><g>')}
if(look)o.push('<g>');else{const z=k==='tess'?1.32:k==='noor'?1.36:k==='her'?1.33:f?1.42:1.4,top=k==='tess'?8:k==='noor'?18:15;const y0={tess:23,dorian:80,noor:78,ines:79,victor:60,her:61}[k]||48;o.push(`<g transform="translate(${200-200*z} ${top+(k==='dorian'?14:0)-y0*z-(f?RISE:RISE-8)}) scale(${z})">`)};o.push(HD);if(c.bun){o.push(`<g transform="translate(0 ${hy(40)-40})">`);o.push('<clipPath id="bun"><path d="M206 20C246 8 282 36 270 72C258 104 206 100 192 72C182 48 188 28 206 20Z"/></clipPath>');S('M206 20C246 8 282 36 270 72C258 104 206 100 192 72C182 48 188 28 206 20Z','url(#hg)');Ln('M204 40C226 30 252 42 254 66M212 78C230 88 252 82 262 62',2.5,c.hd);P('M210 34C228 24 248 32 254 44C240 38 222 38 210 34Z',c.hl,'opacity=".7" filter="url(#b2)"');Ln('M204 52Q230 22 262 54M208 74Q236 50 266 66',1.6,HL,'opacity=".6"');end()}
 if(c.backH){S(c.backH,mix(c.hair,c.hd,.85));o.push(`<clipPath id="bk"><path d="${c.backH}"/></clipPath><g clip-path="url(#bk)"><path d="${c.backH}" fill="${mix(c.hair,c.hd,.6)}" transform="translate(-10 -8)"/><ellipse cx="200" cy="272" rx="70" ry="62" fill="#1a0806" opacity=".45" filter="url(#b9)"/></g>`);for(const s of[-1,1])Ln(`M${200+s*74} 250Q${200+s*80} 300 ${200+s*92} 350`,1.6,HL,`opacity=".6" clip-path="url(#bk)"`)}
 o.push('</g></g>');
 // neck and shoulders
const up=({her:44,tess:37,noor:26,ines:26,victor:38}[k]||40)+RISE,ds=up-18; const nw=f?25:36+W*.4,ny=f?330:326;const low=look?760:470;const skinTop=`M${200-nw} 262V${ny-14}C${200-nw-4} ${ny+6} ${150-W} ${ny+10} ${f?112:92-W} ${ny+26}C${f?88:62-W} ${ny+36} ${f?76:44-W} 372 ${f?70:36-W} ${low}H${f?330:364+W}C${f?324:356+W} 372 ${f?312:338+W} ${ny+36} ${f?288:308+W} ${ny+26}C${250+W} ${ny+10} ${200+nw+4} ${ny+6} ${200+nw} ${ny-14}V262Z`;
 const cloth=(col)=>S(skinTop,col);
 const neck=()=>{S(`M${200-nw} 262V${ny-10}C${200-nw-4} ${ny+6} ${170-nw} ${ny+16} ${160-nw} ${ny+20}L200 ${ny+62}L${240+nw} ${ny+20}C${230+nw} ${ny+16} ${200+nw+4} ${ny+6} ${200+nw} ${ny-10}V262Z`,c.skin);P(`M${200-nw+1.5} 262V${(f?300:308)+ds}C${200-nw*.4} ${(f?322:336)+ds} ${200+nw*.6} ${(f?318:330)+ds} ${200+nw-1.5} ${(f?300:302)+ds}V262Z`,c.sh);Ln(`M${186-nw*.2} ${ny+22}Q194 ${ny+30} 198 ${ny+40}M${214+nw*.2} ${ny+22}Q206 ${ny+30} 202 ${ny+40}`,1.4,c.sh)};
 const fold=(d,col)=>Ln(d,2.5,col);
 o.push('<g transform="translate(0 ${-up})">'.replace('${-up}',-up));const top0=o.length;switch(c.top){
 case'her':cloth('#33313c');neck();S('M130 345L147 339Q200 398 253 339L270 345L300 480H100Z','#33313c',2.5);Ln('M143 341Q200 408 257 341',1.4,'#5c5868');break;
 case'tank':S(skinTop,c.skin);P(`M${200-nw+1.5} 262V${312+ds}C186 ${340+ds} 218 ${334+ds} ${200+nw-1.5} ${304+ds}V262Z`,c.sh,'filter="url(#b2)"');P('M20 470C24 372 40 352 70 346C52 372 56 398 62 470ZM380 470C376 372 360 352 330 346C346 372 344 398 338 470Z',c.sh);Ln('M150 350Q176 356 192 366M250 350Q224 356 208 366',3.5,c.sh,'filter="url(#b2)"');S('M94 470C100 384 104 362 108 344L134 338C140 372 168 388 200 388C232 388 260 372 266 338L292 344C296 362 300 384 306 470Z','#3a1020');Ln('M134 338C140 372 168 388 200 388C232 388 260 372 266 338',4,'#f0943a');break;
 case'suit':cloth('#27304a');neck();S('M160 326L200 392L240 326L254 340L222 470H178L146 340Z','#fff');P('M160 326L200 392L186 406L146 340Z','#d9dcea');S('M190 378H210L216 392L208 470H192L184 392Z','#a82c48',2.5);P('M190 378H210L214 388H186Z','#c84a62');S('M146 334L120 352L136 384L128 392L176 424L182 416Z','#323e60');S('M254 334L280 352L264 384L272 392L224 424L218 416Z','#323e60');break;
 case'open':cloth('#6a2f8e');neck();P(look?'M170 344L200 440L230 344L224 430L200 450L176 430Z':'M170 344L200 470L230 344L224 470H176Z',c.skin);S('M158 328L200 424H150L128 346Z','#8a45b4');S('M242 328L200 424H250L272 346Z','#8a45b4');Ln('M176 352Q200 392 224 352',2.5,'#ffd36b');S('M196 372L204 372L200 386Z','#ffd36b',1.5);break;
 case'knit':cloth('#f2dcb0');neck();S('M150 330Q200 376 250 330L264 350Q200 408 136 350Z','#fff0d0');for(let i=0;i<9;i++)Ln(`M${152+i*12} ${346+Math.sin(i/8*3.14)*22}l0 13`,2,'#cfae78');for(const x of[90,120,280,310])Ln(`M${x} 366q6 8 0 16q-6 8 0 16q6 8 0 16`,2.5,'#cfae78');break;
 case'dung':cloth('#fff6e6');neck();S('M146 339Q200 394 254 339L265 347Q200 410 135 347Z','#ffe6c4',2.5);S('M112 352L136 346L152 400H248L264 346L288 352L276 424H124Z','#3a6494');Ln('M156 408H244',2,'#ffd36b','stroke-dasharray="5 5"');for(const x of[150,250])o.push(`<circle cx="${x}" cy="398" r="6" fill="#ffd36b" stroke="${L}" stroke-width="2"/>`);break;
 case'noor':cloth('#f07a8c');neck();P('M176 408L200 378L224 408Z','#f07a8c');S('M150 337L200 381L183 409L131 351Z','#ffc0c4',2.5);S('M250 337L200 381L217 409L269 351Z','#ffc0c4',2.5);break;
 case'blazer':cloth('#3a3258');neck();S('M164 330L200 384L236 330L252 344L220 424H180L148 344Z','#fff');S('M164 330L200 384L180 402L146 346Z','#f2f0fa',2.5);S('M236 330L200 384L220 402L254 346Z','#f2f0fa',2.5);S('M146 340L118 356L138 390L176 424L184 470Z','#4c4274');S('M254 340L282 356L262 390L224 424L216 470Z','#4c4274');break;
 case'hoodie':cloth('#c8e83c');neck();S('M146 326C120 336 116 360 128 374C150 392 176 388 200 404C224 388 250 392 272 374C284 360 280 336 254 326C250 356 226 372 200 386C174 372 150 356 146 326Z','#dcf768');P('M128 374C150 392 176 388 200 404L200 396C176 382 146 384 128 364Z','#98b820');Ln('M180 394V470M220 394V416',4,'#fff6e6');P('M40 470C44 384 54 366 76 356C66 380 70 400 74 470Z','#98b820');P('M360 470C356 384 346 366 324 356C334 380 330 400 326 470Z','#98b820');break;}
 if(look)for(let i=top0;i<o.length;i++)o[i]=o[i].replace(/d="([^"]*)"/g,(m,d)=>'d="'+d.replace(/([A-Za-z])([^A-Za-z]*)/g,(q,cmd,v)=>{if(!/[MLCQV]/.test(cmd))return q;let j=0;return cmd+v.replace(/-?[\d.]+/g,n=>(cmd==='V'||j++%2)&&+n>=470?String(low+20):n)})+'"');
 o.push(`<clipPath id="ct"><path d="${skinTop}"/></clipPath><g clip-path="url(#ct)"><path d="M250 300C270 366 262 420 280 480H420V300Z" fill="#6a5058" style="mix-blend-mode:multiply" opacity=".6" filter="url(#b9)"/><path d="M20 480C40 380 90 350 150 345C110 380 100 420 96 480Z" fill="#ffffff" opacity=".12" filter="url(#b9)"/><path d="M104 366C112 392 112 420 106 470M92 380Q98 400 96 430M292 372Q286 400 292 440" fill="none" stroke="#1c1014" stroke-width="1.2" opacity=".55" stroke-linecap="round"/></g>`);
 o.push('</g>'+HD);
 const T=(q,m=.5)=>mix(c.skin,c.sh,m);
 lift('ears');
 for(const s of[-1,1]){const x=200+s*(c.slim?62:f?65:68);S(`M${x} 198C${x+s*13} 188 ${x+s*15} 212 ${x+s*8} 226C${x+s*4} 234 ${x} 232 ${x-s*2} 226Z`,s>0?mix(c.skin,c.sh,.8):c.skin,2.8);Ln(`M${x+s*3} 203Q${x+s*9} 204 ${x+s*5} 217`,1.4,mix(c.sh,'#5a1c20',.3))}
 end();lift(c.hoops?'hoops':'none');
 if(c.hoops)for(const x of[137,263])o.push(`<circle cx="${x}" cy="243" r="10.5" fill="none" stroke="#5a3418" stroke-width="3.4"/><circle cx="${x}" cy="243" r="10.5" fill="none" stroke="#e8b850" stroke-width="2.4"/>`);
 if(c.stud)o.push(`<circle cx="274" cy="229" r="3.4" fill="#e8b850" stroke="#7a4a1c" stroke-width="1"/>`);
 end();
 S(face,c.skin,3);
 o.push('<g clip-path="url(#fc)">');
 o.push(`<ellipse cx="184" cy="196" rx="46" ry="52" fill="${k==='dorian'||k==='noor'?mix(c.skin,'#f0b080',.35):mix(c.skin,'#fff6ea',.55)}" opacity=".7" filter="url(#b9)"/><path d="${face}" fill="none" stroke="${mix(c.skin,'#c8604c',.45)}" stroke-width="12" opacity=".42" filter="url(#b4)"/>`);
 lift('cheeks');
 for(const s of[-1,1])o.push(`<ellipse cx="${200+s*(c.slim?39:43)}" cy="243" rx="${c.slim?15:f?17:14}" ry="${f?9.5:7}" fill="#ee6a58" opacity="${(f?.42:.18)+(look?.blush||0)}" filter="url(#b4)"/>`);if(f)for(const s of[-1,1])for(let i=0;i<4;i++)Ln(`M${200+s*(c.slim?39:43)-7+i*4.4} 246l2.6 -6`,.9,"#c8503f",'opacity=".5"');
 if(c.freckles)for(const[x,y]of[[156,237],[163,234],[168,240],[161,243],[232,240],[238,234],[244,238],[239,244],[193,234],[207,235]])o.push(`<circle cx="${x}" cy="${y}" r="1.4" fill="#b06a48" opacity=".7"/>`);
 end();
 if(c.beard){const br=c.hd==='#0c0507'?'#2e1a16':'#a5592e';
  P('M126 208C138 232 146 250 160 257C174 252 186 249 200 251C214 249 226 252 240 257C254 250 262 232 274 208V320H126Z',br);P('M206 320C240 300 256 272 262 232L276 208V320Z','#1c0808','opacity=".2" filter="url(#b1)"');
  P('M182 263Q200 256 218 263Q214 273 200 273Q186 273 182 263Z',c.skin);
  for(const[x,y]of[[158,268],[170,279],[184,285],[200,287],[216,285],[230,279],[242,268]])Ln(`M${x} ${y-4}q${(200-x)*.03} 5 ${(200-x)*.09} 8`,1.4,mix(br,'#140606',.45),'opacity=".55"')}
 if(k==='you'||k==='victor'){P('M134 244C150 262 162 262 174 260C188 254 212 254 226 260C238 262 250 262 266 244V320H134Z',mix(c.hair,c.skin,.45),'opacity=".16"')}
 // nose: a small stroke and a touch of shade
 const n0=(f?241:245)-UP.nose; Ln(f?`M197 ${n0}Q200.5 ${n0+2.4} 204 ${n0-.6}`:`M193.5 ${n0}Q200 ${n0+3.6} 207.5 ${n0-1}`,f?1.4:1.6,mix(c.sh,'#2c1214',.6));
 o.push(`<ellipse cx="${f?199.5:199}" cy="${n0-(f?5.5:7)}" rx="${f?1.7:2.2}" ry="${f?2.4:3.4}" fill="#fffaf2" opacity="${k==='dorian'||k==='noor'?.35:.8}" filter="url(#b1)"/><path d="M${f?201:203} ${n0-12}Q${f?208:213} ${n0-3} ${f?204:208} ${n0}Q200 ${n0+2} 197 ${n0}Q204 ${n0-3} ${f?201:203} ${n0-12}Z" fill="${c.sh}" opacity=".55" filter="url(#b1)"/>`);
 if(!f)Ln(`M203 ${n0-26}Q209 ${n0-12} 209 ${n0-6}`,1.5,mix(c.sh,'#5a2420',.3),'opacity=".7"');
 if(k==='victor')for(const s of[-1,1])Ln(`M${200+s*17} ${n0+3}Q${200+s*24} ${n0+8} ${200+s*25} ${n0+15}`,1.5,mix(c.sh,'#5a2420',.25));
 o.push('</g>');
 // eyes: an iris in many tones, two lights, a heavy upper lash
 const LC=mix(c.hd,'#2a1410',.55);
 lift('eyes');
 for(const s of[-1,1]){const x=200+s*(f?33:32),y=f?214:211,e=c.es||1,w=f?17.5*e:15.5,h=c.soft?10.6*e:f?13.4*e:(c.narrow?7.6:8.8);const X=a=>x+s*a;
  if(look?.shut){const by=y-h-(f?15:12.5);Ln(`M${X(-w)} ${y+1}Q${x} ${y+h*1.05} ${X(w+1)} ${y-1}`,f?3.4:2.6,LC);if(f)for(const[a,b]of[[.55,.42],[.8,.22],[1,-.05]])Ln(`M${X(w*a)} ${y+h*b}l${s*4} 2.6`,1.8,LC);Ln(`M${X(-w*.5)} ${y-h*.7}Q${x} ${y-h*1.1} ${X(w*.8)} ${y-h*.6}`,1.3,mix(c.sh,'#5a2420',.35),'opacity=".7"');Ln(`M${X(-w+1)} ${by+2.5}Q${X(3)} ${by-(f?5:4)} ${X(w+4)} ${by+3}`,f?2.2:3.6,mix(c.hd,c.hair,.35));continue}
 const eye=`M${X(-w)} ${y+2}C${X(-w*.75)} ${y-h*1.05} ${X(w*.5)} ${y-h*1.3} ${X(w)} ${y-h*.1}C${X(w*.8)} ${y+h*.85} ${X(-w*.6)} ${y+h*1.05} ${X(-w)} ${y+2}Z`;
  o.push(`<clipPath id="e${s+1}"><path d="${eye}"/></clipPath>`);P(eye,'#fbf3e6');o.push(`<g clip-path="url(#e${s+1})">`);
  const rx=f?9.8*e:7.7,ry=f?12.2*e:8.8,iy=y-(f?.8:1);
  const pick=mix(c.eye[1],'#fff0d8',.3);o.push(`<linearGradient id="ir${s+1}" x1="0" y1="0" x2="0" y2="1"><stop offset=".1" stop-color="${mix(c.eye[0],'#1c0c10',.45)}"/><stop offset=".55" stop-color="${mix(c.eye[0],c.eye[1],.45)}"/><stop offset="1" stop-color="${pick}"/></linearGradient><ellipse cx="${x}" cy="${iy}" rx="${rx}" ry="${ry}" fill="url(#ir${s+1})" stroke="${mix(c.eye[0],'#140a0a',.6)}" stroke-width="1.4"/>`);for(let i=-3;i<=3;i++)Ln(`M${x+i*rx*.16} ${iy+ry*.3}L${x+i*rx*.27} ${iy+ry*.86}`,.7,i%2?pick:mix(c.eye[0],'#1c0c10',.2),'opacity=".55"');o.push(`<ellipse cx="${x}" cy="${iy-ry*.04}" rx="${rx*.42}" ry="${ry*.46}" fill="#160a0e"/><ellipse cx="${x+rx*.4}" cy="${iy+ry*.42}" rx="${rx*.2}" ry="${ry*.15}" fill="#fff4e4" opacity=".8"/>`);
  P(`M${x-24} ${y-20}H${x+24}V${y-h*.3}Q${x} ${y-h*.75} ${x-24} ${y-h*.3}Z`,mix(c.sh,'#6a4a5a',.3),'opacity=".5" filter="url(#b1)"');
  o.push(`<ellipse cx="${x-rx*.36}" cy="${iy-ry*.36}" rx="${f?3:2.1}" ry="${f?3.1:2.2}" fill="#ffffff"/></g>`);
  const t=c.soft?4.6:f?3.9:2.7;P(`M${X(-w-1)} ${y+3}C${X(-w*.75)} ${y-h*1.05-t*.7} ${X(w*.5)} ${y-h*1.3-t} ${X(w+(f?4:2))} ${y-h*.2}L${X(w-1)} ${y+(f?1.5:0)}C${X(w*.5)} ${y-h*1.12} ${X(-w*.7)} ${y-h*.88} ${X(-w-1)} ${y+3}Z`,LC);
  if(f)for(const[a,b,d]of[[.62,-1.02,4.5],[.84,-.72,6.5],[.98,-.3,6]])P(`M${X(w*a-2)} ${y+h*b-1}Q${X(w*a+3)} ${y+h*b-2} ${X(w*a+d)} ${y+h*b-5}Q${X(w*a+4)} ${y+h*b+1} ${X(w*a+1)} ${y+h*b+2.5}Z`,LC);
  Ln(`M${X(-w*.15)} ${y+h*.92}Q${X(w*.5)} ${y+h*.92} ${X(w*.82)} ${y+h*.36}`,1.4,LC,'opacity=".75"');
  Ln(`M${X(-w*.55)} ${y-h-(f?5:4.5)}Q${X(w*.25)} ${y-h-(f?8.5:7)} ${X(w*.9)} ${y-h*.75-3}`,1.3,mix(c.sh,'#5a2420',.35),'opacity=".8"');
  const by=y-h-(f?15:12.5),hard=k==='victor'||k==='dorian';Ln(`M${X(-w+1)} ${by+(hard?5:2.5)}Q${X(3)} ${by-(f?5:4)} ${X(w+4)} ${by+3}`,f?2.2:3.6,mix(c.hd,c.hair,.35))}
 end();
 // mouth: a line and a hint of colour
 lift(c.beard?'none':'mouth');
 o.push(f?'<g transform="translate(0 33.6) scale(1 .84)">':'<g transform="translate(-6 21) scale(1.03 .93)">');const MC=mix(c.sh,'#5a1418',.72);
 if(k==='noor'){S('M184 262Q200 267 216 262Q213 281 200 281Q187 281 184 262Z','#93303a',2.6);P('M187 264.6Q200 268.6 213 264.6L212 268.6Q200 271.6 188 268.6Z','#fffaf0');P('M192 279Q200 272.5 208 279Q200 282 192 279Z','#e8887e')}
 else if(c.smile){S('M178 258Q201 266.5 223 255.5Q216 275 202 276.5Q187 276.5 178 258Z','#fffaf2',3.2);Ln('M175.5 257q2 -.5 3 2M225.5 254q-2.5 0 -3 2',1.4,MC);Ln('M191 281.5Q201 286 212 280',3.6,c.lip,'opacity=".75" filter="url(#b1)"');Ln('M198 283.5h6',1.1,'#fff2ec','opacity=".8"')}
 else if(f){P('M188 264Q200 270.5 212 264Q207 274.5 200 274.5Q193 274.5 188 264Z',mix(c.lip,c.skin,.15),'opacity=".8" filter="url(#b1)"');Ln('M196 271.5h7',1.3,'#fff2ec','opacity=".75"');Ln('M183 262Q200 272.5 218 260.5',1.9,MC)}
 else{Ln(k==='victor'?'M184 266Q201 271.5 217 264':'M181 263.5Q200 274.5 219 262.5',1.8,MC);if(!c.beard)Ln('M193 279.5Q200 282 207 279.5',1.5,c.sh)}
 o.push('</g>');end();
 if(c.glasses){lift('eyes');const g=k==='ines'?'#9c3a48':'#4a3430';for(const x of[167,233])o.push(`<rect x="${x-25}" y="193" width="50" height="41" rx="${k==='ines'?15:20}" fill="#fff" fill-opacity=".1" stroke="${g}" stroke-width="2.8"/><path d="M${x-13} 198L${x-19} 209" stroke="#fff" stroke-width="2.4" stroke-linecap="round" opacity=".6"/>`);Ln('M192 208Q200 203 208 208M142 207L131 203M258 207L269 203',2.8,g);end()}
 // shadows with hard edges, over the eyes and all: under the fringe, and down the side turned from the sun
 o.push(`<g clip-path="url(#fc)" style="mix-blend-mode:multiply"><path d="${hf}" fill="${mix(c.sh,'#ffffff',.12)}" ${c.hf.d?'transform="translate(2 7)"':'transform="translate(2 8)"'} opacity=".75" filter="url(#b2)"/><path d="M290 100V320H200C244 290 252 250 250 200C249 160 246 130 240 100Z" fill="${mix(c.sh,'#ffffff',.2)}" opacity=".6" filter="url(#b9)"/></g>`);
 // hair: large locks, then fine strands and a broken band of gold
 const HS=mix(c.hair,c.hd,.8),HT=mix(c.hair,c.hl,.3);
 if(c.side){c.side.forEach((d,i)=>S(d,i?mix(c.hair,c.hd,.55):mix(c.hair,c.hd,.1),3));c.side.forEach((d,i)=>{o.push(`<clipPath id="sd${i}"><path d="${d}"/></clipPath><g clip-path="url(#sd${i})"><path d="M60 268H340V350H60Z" fill="${c.hd}" opacity=".45" filter="url(#b9)"/>`);for(const q of c.sideLines)for(const dx of[-7,-4,-1.5,2,5,8])Ln(q,.7,(dx+7)%3?HL:mix(c.hair,c.hl,.5),`opacity=".4" transform="translate(${dx} 0)"`);o.push('</g>')});for(const d of c.sideLines)Ln(d,1.1,HL,'opacity=".6"');for(const d of c.sideCuts)Ln(d,2,HL,'opacity=".85"')}
 S(hf,c.hair,3.2);o.push('<g clip-path="url(#hc)">');
 P(hf,HS);o.push(`<path d="${hf}" fill="${c.hair}" transform="translate(-7 -5)"/>`);
 if(!c.flat){const pt=c.hf.pts;
  for(let i=1;i<pt.length;i+=2){const[x,y]=pt[i];Ln(settle(`M${x} ${y}Q${x+(x-206)*.1} ${y-26} ${206+(x-206)*.62} ${y-52}`),1.9,HL,'opacity=".75"');P(settle(`M${x} ${y+3}Q${x+(x-206)*.12+3} ${y-24} ${206+(x-206)*.66} ${y-46}Q${x+(x-206)*.1-7} ${y-18} ${x-5} ${y+8}Z`),HS,'opacity=".75"')}
  if(c.hf.lines)for(const d of c.hf.lines)Ln(d,1.3,HL,'opacity=".8"');else for(const[a,b2,q]of[[-46,128,.5],[-24,108,.5],[18,104,.5],[44,120,.5]])Ln(settle(`M${206+a*q} ${80+Math.abs(a)*.16}Q${206+a*.95} ${92+Math.abs(a)*.1} ${206+a*1.2} ${b2}`),1.4,HS,'opacity=".8"');
 }else P(settle('M150 112Q186 82 236 98Q196 92 150 112Z'),mix(c.hl,'#f0a050',.2),'opacity=".45"');
 if(c.temples)for(const s of[-1,1])for(let i=0;i<4;i++)Ln(settle(`M${200+s*(56+i*3)} ${146+i*3}Q${200+s*(68+i)} 164 ${200+s*(63+i*2)} ${182+i*4}`),2,'#b9b0b2','opacity=".85"');
 o.push(`<g style="mix-blend-mode:multiply"><path d="M262 60C282 130 282 220 270 330H420V60Z" fill="#7a5058" opacity=".7" filter="url(#b9)"/><path d="M90 190H320V330H90Z" fill="#8a5c58" opacity=".5" filter="url(#b9)"/></g><ellipse cx="176" cy="118" rx="52" ry="26" fill="${mix(c.hair,c.hl,.7)}" opacity=".4" filter="url(#b9)"/>`);
 if(!c.flat){
  const px=c.part||206;for(let i=0;i<70;i++){const u=rnd()*2-1,a=Math.sign(u)*Math.pow(Math.abs(u),.8),y1=130+rnd()*150;strand(px+a*26,85+Math.abs(a)*4,px+a*78,92+Math.abs(a)*14,px+a*(84+rnd()*14),y1,rnd()<.55?HL:mix(c.hair,c.hl,.55),.45+rnd()*.6,.16+rnd()*.24)}
  const gold=mix(c.hl,'#e8b85c',.4);for(const[a0,n]of[[-50,9],[17,5]])for(let i=0;i<n;i++){const a=a0+i*4.6,x=px+a,y=hy(116)+a*a*.0075+rnd()*3,h=7+Math.sin((i+.5)/n*3.14)*9+rnd()*3,l=a*.1;P(`M${x} ${y}L${x+3.6} ${y+rnd()*2}L${x+3+l} ${y+h}Q${x+1.8+l} ${y+h-3} ${x+.6+l} ${y+h-1}Z`,gold,`opacity="${k==='her'||k==='tess'||k==='jonah'?.72:.42}"`)}
 }
 o.push('</g>');Ln(hf,1.8,HL);
 if(k==='tess')Ln(settle('M139 178Q128 214 133 246M263 180Q274 212 268 244M196 74Q188 58 176 56'),2.2,c.hair);
 if(k==='her')P('M0 0','none');
 if(look){const pre=k+'_';return(o.join('')+'</g></g></g></g></g>').replace(/id="/g,'id="'+pre).replace(/url\(#/g,'url(#'+pre)}
 return`<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 400 400">${o.join('')}</g></g></g></g><radialGradient id="lt" cx=".28" cy=".2" r="1"><stop offset="0" stop-color="#fff2dc" stop-opacity=".13"/><stop offset=".45" stop-color="#fff2dc" stop-opacity="0"/><stop offset="1" stop-color="#4a2a30" stop-opacity=".16"/></radialGradient><rect width="400" height="400" fill="url(#lt)"/><path d="M-20 60L60 -20L430 300L380 420Z" fill="#ffd9a0" opacity=".08" filter="url(#b9)"/></g></svg>`;}
