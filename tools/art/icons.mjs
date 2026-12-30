// Icons drawn for this game, white on nothing, 96 x 96. The rest of spr_icon comes from Lucide.
const strand=side=>{let d='';for(let y=-42;y<=42;y+=2)d+=`${d?'L':'M'}${(side*21*Math.cos(Math.PI*y/42)).toFixed(2)} ${y}`;return d};
const rung=y=>{const x=21*Math.abs(Math.cos(Math.PI*y/42));return`M${-x} ${y}H${x}`};
// A solid double helix. The back strand is cut where the front one passes over it
export const ICONS={
	// A camera on a wall bracket
	cctv:`<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 96 96"><g fill="#fff"><g transform="rotate(16 48 40)"><path fill-rule="evenodd" d="M18 22H66Q74 22 74 30V48Q74 56 66 56H18Q10 56 10 48V30Q10 22 18 22ZM26 33A6 6 0 1 0 26.1 33Z"/><path d="M78 30H88V48H78Z"/></g><path d="M36 58H46V76H20V86H46Q56 86 56 76V62Z" transform="translate(-8 0)"/><rect x="8" y="66" width="10" height="26" rx="3"/></g></svg>`,
	dna:`<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="-48 -48 96 96"><defs><mask id="m" maskUnits="userSpaceOnUse" x="-60" y="-60" width="120" height="120"><rect x="-60" y="-60" width="120" height="120" fill="#fff"/><path d="${strand(1)}" fill="none" stroke="#000" stroke-width="14.5"/></mask></defs><g transform="rotate(32) scale(.88)" fill="none" stroke="#fff" stroke-linecap="round" stroke-linejoin="round"><path d="${[-36,-7,7,36].map(rung).join('')}" stroke-width="5"/><path d="${strand(-1)}" stroke-width="8.6" mask="url(#m)"/><path d="${strand(1)}" stroke-width="8.6"/></g></svg>`
};
