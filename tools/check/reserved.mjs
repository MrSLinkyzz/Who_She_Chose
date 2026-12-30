// Finds names that GameMaker reserves (x, y, score, room...) used for local variables, arguments or functions.
import { parse } from '@bscotch/gml-syntax';
import fs from 'fs';
const spec = fs.readFileSync('node_modules/@bscotch/gml-parser/assets/GmlSpec.xml', 'utf8');
const taken = new Map([...spec.matchAll(/<(Function|Variable|Constant)\b[^>]*?\sName="(\w+)"/g)].map(m => [m[2], m[1]]));
for (const w of 'self other all noone global begin end mod div and or xor not exit with repeat until switch case default enum constructor static function new delete'.split(' ')) taken.set(w, 'Keyword');
if (!taken.has('x')) throw Error('the list of reserved names did not load');
let count = 0;
// A script function is itself a global, so global.name must never match a function's name.
const sources = fs.readdirSync('../../scripts').map(d => [d, fs.readFileSync(`../../scripts/${d}/${d}.gml`, 'utf8')]);
const functions = new Set(sources.flatMap(([, t]) => [...t.matchAll(/^function (\w+)/gm)].map(m => m[1])));
for (const [d, t] of sources) for (const m of t.matchAll(/global\.(\w+)/g)) if (functions.has(m[1])) { count++; console.log(`${d}:${t.slice(0, m.index).split('\n').length} global.${m[1]} is also a function`); }
for (const dir of fs.readdirSync('../../scripts')) {
  const file = `../../scripts/${dir}/${dir}.gml`, text = fs.readFileSync(file, 'utf8');
  const check = (id, what) => { if (id && taken.has(id.name)) { count++; console.log(`${dir}:${text.slice(0, id.start).split('\n').length} ${what} "${id.name}" is a GameMaker ${taken.get(id.name)}`); } };
  (function walk(n) {
    if (!n || typeof n !== 'object') return;
    if (Array.isArray(n)) return n.forEach(walk);
    if (n.kind === 'VariableDeclarator') check(n.name, 'variable');
    if (n.kind === 'Parameter') check(n.name, 'argument');
    if (n.kind === 'CatchClause') check(n.param, 'variable');
    if (n.kind === 'FunctionDeclaration' || n.kind === 'MacroDeclaration') check(n.name, 'name');
    if (n.kind === 'StructProperty') check(n.key, 'struct key');
    for (const k in n) walk(n[k]);
  })(parse(text).ast);
}
console.log(count + ' reserved names'); process.exit(count ? 1 : 0);
