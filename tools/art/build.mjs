// Draws the portraits and the town, and writes them into the GameMaker sprites.
//   node build.mjs            everything
//   node build.mjs her town   only these (a person's name, an icon's name, town, spycam or one spycam scene)
//   node build.mjs --preview  images in tools/art/out only, sprites untouched
import fs from 'fs';import path from 'path';import {fileURLToPath} from 'url';import {createRequire} from 'module';
import {C,portrait} from './portraits.mjs';import {town} from './town.mjs';import {ICONS} from './icons.mjs';import {CAMS,spycam} from './spycam.mjs';
const need=createRequire(import.meta.url);let pw;try{pw=need('playwright')}catch{pw=createRequire('/opt/')('playwright')}
const here=path.dirname(fileURLToPath(import.meta.url)),root=path.join(here,'../..'),out=path.join(here,'out');
const args=process.argv.slice(2),preview=args.includes('--preview'),only=args.filter(a=>a[0]!=='-');
const kit=fs.readFileSync(path.join(root,'scripts/scr_ui_kit/scr_ui_kit.gml'),'utf8'),order=n=>JSON.parse(kit.match(new RegExp(n+'\\s*=\\s*(\\[[^\\]]*\\])'))[1]);
const faces=order('ui_faces'),icons=order('ui_icons');
const cams=JSON.parse(fs.readFileSync(path.join(root,'scripts/scr_spycam/scr_spycam.gml'),'utf8').match(/wsc_cam_ids\s*=\s*(\[[^\]]*\])/)[1]);
for(const n of only)if(n!=='town'&&n!=='spycam'&&!CAMS.includes(n)&&!C[n]&&!ICONS[n])throw Error(`There is no ${n} in portraits.mjs, icons.mjs or spycam.mjs`);
const want=n=>!only.length||only.includes(n);
const jobs=[];
for(const k of Object.keys(C))if(want(k))jobs.push({name:`face_${k}`,svg:portrait(k),w:512,h:512,scale:1,over:3,sprite:'spr_face',frame:faces.indexOf(k)});
for(const k of Object.keys(ICONS))if(want(k))jobs.push({name:`icon_${k}`,svg:ICONS[k],w:96,h:96,scale:1,over:2,sprite:'spr_icon',frame:icons.indexOf(k)});
if(want('town'))for(let k=0;k<3;k++)jobs.push({name:`town_${k}`,svg:town(k),w:1366,h:768,scale:1.4,over:2,sprite:'spr_town',frame:k});
for(const k of CAMS)if(want(k)||only.includes('spycam'))jobs.push({name:`cam_${k}`,svg:spycam(k),w:768,h:576,scale:1,over:2,sprite:'spr_spycam',frame:cams.indexOf(k)});
fs.mkdirSync(out,{recursive:true});const browser=await pw.chromium.launch();
await Promise.all(jobs.map(async j=>{
	// drawn larger and then shrunk, so the wobbly hand-drawn lines stay smooth
	const big=await browser.newPage({viewport:{width:j.w,height:j.h},deviceScaleFactor:j.scale*j.over});
	await big.setContent(`<style>body{margin:0}svg{display:block}</style>${j.svg}`);
	const shot=(await big.screenshot({omitBackground:true})).toString('base64');await big.close();
	const page=await browser.newPage({viewport:{width:j.w,height:j.h},deviceScaleFactor:j.scale});
	await page.setContent(`<style>body{margin:0}img{display:block;width:${j.w}px}</style><img src="data:image/png;base64,${shot}">`);await page.evaluate(()=>document.images[0].decode());
	const file=path.join(out,j.name+'.png');await page.screenshot({path:file,omitBackground:true});await page.close();
	if(preview)return;
	const dir=path.join(root,'sprites',j.sprite),yy=fs.readFileSync(path.join(dir,j.sprite+'.yy'),'utf8');
	const frame=[...yy.matchAll(/"\$GMSpriteFrame":"v1","%Name":"([^"]+)"/g)].map(m=>m[1])[j.frame],layer=yy.match(/"\$GMImageLayer":"","%Name":"([^"]+)"/)[1];
	if(!frame){console.log(`${j.name}: ${j.sprite} has no frame for it yet. Add one in GameMaker first.`);return}
	// GameMaker keeps two copies of every frame, and both must match
	fs.copyFileSync(file,path.join(dir,frame+'.png'));fs.copyFileSync(file,path.join(dir,'layers',frame,layer+'.png'));
}));
await browser.close();console.log(`${jobs.length} images drawn${preview?' to tools/art/out':' and written to the sprites'}`);
