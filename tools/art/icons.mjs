// Icons drawn for this game, white on nothing, 96 x 96. The rest of spr_icon comes from Lucide.
const strand=side=>{let d='';for(let y=-42;y<=42;y+=2)d+=`${d?'L':'M'}${(side*21*Math.cos(Math.PI*y/42)).toFixed(2)} ${y}`;return d};
const rung=y=>{const x=21*Math.abs(Math.cos(Math.PI*y/42));return`M${-x} ${y}H${x}`};
// A solid double helix. The back strand is cut where the front one passes over it
export const ICONS={
	dna:`<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="-48 -48 96 96"><defs><mask id="m" maskUnits="userSpaceOnUse" x="-60" y="-60" width="120" height="120"><rect x="-60" y="-60" width="120" height="120" fill="#fff"/><path d="${strand(1)}" fill="none" stroke="#000" stroke-width="14.5"/></mask></defs><g transform="rotate(32) scale(.88)" fill="none" stroke="#fff" stroke-linecap="round" stroke-linejoin="round"><path d="${[-36,-7,7,36].map(rung).join('')}" stroke-width="5"/><path d="${strand(-1)}" stroke-width="8.6" mask="url(#m)"/><path d="${strand(1)}" stroke-width="8.6"/></g></svg>`
};
