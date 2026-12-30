// Compiles the project's GML to JavaScript with GameMaker's stricter rules, to test it without GameMaker.
import {parse} from '@bscotch/gml-syntax';import fs from 'fs';import path from 'path';
export function compile(files,natives){
 const globals=new Set,macros={},errs=[];const asts=files.map(([n,t])=>{const p=parse(t);for(const d of p.diagnostics)errs.push(n+': '+JSON.stringify(d));return[n,t,p.ast]});
 for(const[n,t,a]of asts)for(const s of a.body){if(s.kind==='FunctionDeclaration')globals.add(s.name.name);if(s.kind==='MacroDeclaration')macros[s.name.name]=s;}
 let N,T;const used=new Set;const line=x=>N+':'+T.slice(0,x.start).split('\n').length;
 const locals=body=>{const o=new Set;const w=n=>{if(!n||typeof n!=='object')return;if(Array.isArray(n))return n.forEach(w);if(/^Function/.test(n.kind))return;if(n.kind==='VariableDeclaration')n.declarators.forEach(d=>o.add(d.name.name));if(n.kind==='CatchClause'&&n.param)o.add(n.param.name);for(const k in n)if(k!=='start')w(n[k])};w(body);return o};
 const id=(n,L)=>{const x=n.name;if(L.has(x))return'$'+x;if(macros[x])return'('+E(macros[x].body,new Set)+')';if(globals.has(x))return'F.'+x;if(x==='global')return'G';if(natives.has(x)){used.add(x);return'N.'+x;}errs.push(line(n)+' unknown name '+x);return'undefined'};
 const fn=(f)=>{const L=locals(f.body);f.params.forEach(p=>L.add(p.name.name));const ps=new Set(f.params.map(p=>p.name.name));const own=[...L].filter(v=>!ps.has(v));return'('+f.params.map(p=>'$'+p.name.name+(p.defaultValue?'='+E(p.defaultValue,new Set):'')).join(',')+'){'+(own.length?'let '+own.map(v=>'$'+v).join(',')+';':'')+f.body.body.map(s=>S(s,L)).join('\n')+'}'};
 const lit=n=>n.literalKind==='string'?n.raw:n.raw;
 function E(n,L){switch(n.kind){
  case'Identifier':return id(n,L);case'Literal':return lit(n);case'ParenthesizedExpression':return'('+E(n.expression,L)+')';
  case'ArrayLiteral':return'['+n.elements.map(e=>E(e,L)).join(',')+']';
  case'StructLiteral':return'({'+n.properties.map(p=>JSON.stringify(p.key.name??JSON.parse(p.key.raw))+':'+(p.value?E(p.value,L):id(p.key,L))).join(',')+'})';
  case'FunctionExpression':return'(function'+fn(n)+')';
  case'UnaryExpression':return n.operator==='!'?'!R.b('+E(n.argument,L)+')':n.operator+'R.n('+E(n.argument,L)+')';
  case'BinaryExpression':{const a=E(n.left,L),b=E(n.right,L),o=n.operator;if(o==='&&'||o==='||')return'(R.b('+a+')'+o+'R.b('+b+'))';if(o==='??')return'('+a+'??'+b+')';if(o==='+')return'R.add('+a+','+b+')';if(o==='=='||o==='!='||o==='=')return'('+(o==='!='?'!':'')+'R.eq('+a+','+b+'))';if('< > <= >='.split(' ').includes(o))return'R.cmp('+a+','+b+',"'+o+'")';if('-*/%'.includes(o))return'(R.n('+a+')'+o+'R.n('+b+'))';errs.push(line(n)+' op '+o);return'0';}
  case'ConditionalExpression':return'(R.b('+E(n.test,L)+')?'+E(n.consequent,L)+':'+E(n.alternate,L)+')';
  case'MemberExpression':return'R.get('+E(n.object,L)+','+JSON.stringify(n.property.name)+')';
  case'IndexExpression':return n.accessor==='struct'?'R.sget('+E(n.object,L)+','+E(n.indices[0],L)+')':'R.aget('+E(n.object,L)+','+E(n.indices[0],L)+')';
  case'CallExpression':{const as=n.args.map(a=>E(a,L)).join(',');if(n.callee.kind==='Identifier'&&!L.has(n.callee.name)&&!globals.has(n.callee.name)){id(n.callee,L);return'N.'+n.callee.name+'('+as+')';}if(n.callee.kind==='Identifier'&&globals.has(n.callee.name)&&!L.has(n.callee.name)){return'R.call('+[JSON.stringify(n.callee.name),as].filter(Boolean).join(',')+')';}return E(n.callee,L)+'('+as+')';}
  default:errs.push(line(n)+' expr '+n.kind);return'0';}}
 const set=(t,L,v)=>{if(t.kind==='Identifier'){if(L.has(t.name))return'$'+t.name+'='+v;if(natives.has(t.name))return'N.'+t.name+'='+v;errs.push(line(t)+' assign to '+t.name);return'';}if(t.kind==='MemberExpression')return t.object.name==='global'?'G['+JSON.stringify(t.property.name)+']='+v:'R.set('+E(t.object,L)+','+JSON.stringify(t.property.name)+','+v+')';if(t.accessor==='struct')return'R.sset('+E(t.object,L)+','+E(t.indices[0],L)+','+v+')';return'R.aset('+E(t.object,L)+','+E(t.indices[0],L)+','+v+')';};
 const asg=(n,L)=>{if(n.kind==='VariableDeclaration')return n.declarators.map(d=>'$'+d.name.name+'='+(d.init?E(d.init,L):'undefined')).join(',');if(n.kind==='Assignment'){const o=n.operator;const v=E(n.value,L);if(o==='='||o===':=')return set(n.target,L,v);const cur=E(n.target,L);const op=o[0];return set(n.target,L,op==='+'?'R.add('+cur+','+v+')':'(R.n('+cur+')'+op+'R.n('+v+'))');}if(n.expression.kind==='UpdateExpression'){const t=n.expression.argument;return set(t,L,'R.n('+E(t,L)+')'+n.expression.operator[0]+'1');}return E(n.expression,L)};
 function S(s,L){switch(s.kind){
  case'Block':return'{'+s.body.map(x=>S(x,L)).join('\n')+'}';case'VariableDeclaration':case'Assignment':case'ExpressionStatement':return asg(s,L)+';';
  case'IfStatement':return'if(R.b('+E(s.test,L)+')){'+S(s.consequent,L)+'}'+(s.alternate?'else{'+S(s.alternate,L)+'}':'');
  case'WhileStatement':return'while(R.b('+E(s.test,L)+')){'+S(s.body,L)+'}';
  case'RepeatStatement':return'for(let _q=R.n('+E(s.count,L)+');_q>0;_q--){'+S(s.body,L)+'}';
  case'ForStatement':return'for('+(s.init?asg(s.init,L):'')+';R.b('+E(s.test,L)+');'+(s.update?asg(s.update,L):'')+'){'+S(s.body,L)+'}';
  case'SwitchStatement':return'switch('+E(s.discriminant,L)+'){'+s.cases.map(c=>(c.test?'case '+E(c.test,L):'default')+':'+c.body.map(x=>S(x,L)).join('\n')).join('\n')+'}';
  case'TryStatement':return'try'+S(s.block,L)+(s.handler?'catch($'+(s.handler.param?.name||'_e')+')'+S(s.handler.body,L):'');
  case'ReturnStatement':return'return '+(s.argument?E(s.argument,L):'')+';';case'BreakStatement':return'break;';case'ContinueStatement':return'continue;';case'EmptyStatement':case'MacroDeclaration':return'';
  case'FunctionDeclaration':return'F.'+s.name.name+'=function '+s.name.name+fn(s)+';A.'+s.name.name+'=['+s.params.filter(p=>!p.defaultValue).length+','+s.params.length+'];';
  default:errs.push(line(s)+' stmt '+s.kind);return'';}}
 const fns=[],init=[],ev={};
 for(const[n,t,a]of asts){N=n;T=t;if(/^obj/.test(n)){ev[n]=a.body.map(s=>S(s,new Set)).join('\n');continue;}
  for(const s of a.body)(s.kind==='FunctionDeclaration'?fns:init).push('/*'+line(s)+'*/'+S(s,new Set));}
 const rt=`const F={},A={},G={},R={
 b(v){if(typeof v==='boolean')return v;if(typeof v==='number')return v>0.5;throw Error('GML: not a condition: '+JSON.stringify(v))},
 n(v){if(typeof v==='boolean')return+v;if(typeof v==='number'&&isFinite(v))return v;throw Error('GML: not a number: '+JSON.stringify(v))},
 add(a,b){if(typeof a==='string'||typeof b==='string'){if(typeof a!==typeof b)throw Error('GML: string + '+typeof b+': '+a+' | '+b);return a+b}return R.n(a)+R.n(b)},
 eq(a,b){const t=x=>typeof x==='boolean'?'number':typeof x;if(a!==undefined&&b!==undefined&&t(a)!==t(b))throw Error('GML: compares '+typeof a+' with '+typeof b+': '+a+' | '+b);return a==b},
 cmp(a,b,o){a=R.n(a);b=R.n(b);return o==='<'?a<b:o==='>'?a>b:o==='<='?a<=b:a>=b},
 st(o){if(!o||typeof o!=='object'||Array.isArray(o))throw Error('GML: not a struct: '+JSON.stringify(o))},
 get(o,k){if(o===G){if(k in F)throw Error('GML: global.'+k+' is a function');if(!(k in G))throw Error('GML: global.'+k+' not set');return G[k]}R.st(o);if(!Object.hasOwn(o,k))throw Error('GML: struct has no '+k+': '+Object.keys(o));return o[k]},
 sget(o,k){R.st(o);if(typeof k!=='string')throw Error('GML: key '+k);return Object.hasOwn(o,k)?o[k]:undefined},
 set(o,k,v){R.st(o);o[k]=v},sset(o,k,v){R.st(o);if(typeof k!=='string')throw Error('GML: key '+k);o[k]=v},
 aget(a,i){if(!Array.isArray(a))throw Error('GML: not an array');if(!Number.isInteger(i)||i<0||i>=a.length)throw Error('GML: index '+i+' of '+a.length);return a[i]},
 aset(a,i,v){if(!Array.isArray(a)||!Number.isInteger(i)||i<0)throw Error('GML: array set '+i);a[i]=v},
 call(n,...a){if(a.length<A[n][0]||a.length>A[n][1])throw Error('GML: '+n+' given '+a.length+' arguments');return F[n](...a)}};\n`;
 return{errs,used:[...used],code:rt+fns.join('\n')+'\n'+init.join('\n')+'\nconst EV={'+Object.entries(ev).map(([k,v])=>JSON.stringify(k)+'(){'+v+'}').join(',')+'};\nreturn{F,G,EV};'};}
export const natives=`const need=(v,t)=>{if(typeof v!==t)throw Error('GML: wanted '+t+', got '+JSON.stringify(v));return v};const S=v=>need(v,'string'),Nn=v=>need(v,'number');const files=globalThis.__files||={};
Object.assign(N,{max:(...a)=>Math.max(...a.map(Nn)),min:(...a)=>Math.min(...a.map(Nn)),ceil:v=>Math.ceil(Nn(v)),abs:v=>Math.abs(Nn(v)),sin:v=>Math.sin(Nn(v)),lerp:(a,b,k)=>Nn(a)+(Nn(b)-a)*Nn(k),string_split:(s,d)=>S(s).split(d),array_get_index:(a,v)=>a.indexOf(v),floor:v=>Math.floor(Nn(v)),round:v=>Math.round(Nn(v)),clamp:(v,a,b)=>Math.max(a,Math.min(b,Nn(v))),
string:v=>{if(v===undefined)throw Error('string(undefined)');return typeof v==='number'?(Number.isInteger(v)?''+v:v.toFixed(2)):typeof v==='boolean'?''+(+v):''+v},string_lower:s=>S(s).toLowerCase(),string_format:(v,t,d)=>Nn(v).toFixed(d),string_replace_all:(s,a,b)=>S(s).split(S(a)).join(S(b)),string_replace:(s,a,b)=>S(s).replace(S(a),()=>S(b)),string_trim:s=>S(s).trim(),string_length:s=>S(s).length,string_copy:(s,i,n)=>S(s).substr(i-1,n),
array_length:a=>{if(!Array.isArray(a))throw Error('array_length of '+a);return a.length},array_push:(a,...v)=>{a.push(...v)},array_delete:(a,i,n)=>{a.splice(i,n)},array_insert:(a,i,...v)=>{a.splice(i,0,...v)},array_contains:(a,v)=>a.includes(v),array_copy:(d,di,s,si,n)=>{for(let i=0;i<n;i++)d[di+i]=s[si+i]},
struct_exists:(o,k)=>Object.hasOwn(o,S(k)),struct_get:(o,k)=>o[k],struct_get_names:o=>Object.keys(o).reverse(),is_undefined:v=>v===undefined,is_string:v=>typeof v==='string',is_numeric:v=>typeof v==="number",is_struct:v=>!!v&&typeof v==='object'&&!Array.isArray(v),
json_stringify:v=>JSON.stringify(v,(k,x)=>{if(x===undefined||typeof x==='function')throw Error('unsaveable '+k);return x}),json_parse:JSON.parse,array_pop:a=>a.pop(),current_day:29,current_month:12,current_hour:15,current_minute:4,file_delete:f=>{delete files[f]},file_exists:f=>f in files,file_text_open_write:f=>{files[f]='';return N.__f=f,1},file_text_open_read:f=>(N.__f=f,1),file_text_write_string:(h,t)=>{files[N.__f]+=t},file_text_read_string:()=>files[N.__f],file_text_close(){},show_debug_message:m=>console.log(m),randomize(){},real:v=>Nn(+v),bool:v=>typeof v==='number'?v>0.5:need(v,'boolean'),gml_pragma(){},irandom:n=>Math.floor(Math.random()*(n+1))});`;
