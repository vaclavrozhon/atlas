/* Invariants for the terminology pass: scope, exports, reference integrity and math. */
const fs=require('fs'),path=require('path'),cp=require('child_process'),assert=require('assert');
const root=path.resolve(__dirname,'..');process.chdir(root);
const read=p=>JSON.parse(fs.readFileSync(p.startsWith('editorial/')?p:path.join('build',p),'utf8'));
const manifest=read('editorial/definitions-2026-11-20/manifest.json');
const base=JSON.parse(cp.execFileSync('git',['show',manifest.base_commit+':catalog.json'],{maxBuffer:40*1024*1024}));
const data=read('catalog.json'),byId=new Map(data.cards.map(c=>[c.id,c]));
const selected=new Set(manifest.green_ids),terms=new Set(data.shared_definitions.entries.map(d=>d.id));
assert.equal(selected.size,518);assert.equal(data.cards.length,base.cards.length);
for(const c of base.cards){
 const current=byId.get(c.id);assert(current);
 if(!selected.has(c.id))assert.deepStrictEqual(current,c,'Unselected card changed: '+c.id);
 assert.deepStrictEqual(current.selection,c.selection,'Selection changed: '+c.id);
 for(const field of ['area','importance','importance_rank','benchmark_focus','status','source_formulation','textbook_notes','statement_review','quality_review'])assert.deepStrictEqual(current[field],c[field],`${c.id}: ${field} changed`);
 if(selected.has(c.id))for(const ref of current.definition_refs)assert(terms.has(ref),ref);
}
assert.deepStrictEqual(JSON.parse(fs.readFileSync('build/data.js','utf8').replace(/^window\.TCS_ATLAS=/,'').trim().replace(/;$/,'')),data);
for(const name of ['top100.json','top500.json','top1000.json','top100-statements.json']){
 const out=read(name);const old=JSON.parse(cp.execFileSync('git',['show',manifest.base_commit+':'+name],{maxBuffer:40*1024*1024}));
 assert.deepStrictEqual(out.cards.map(c=>c.id),old.cards.map(c=>c.id),name+' changed membership/order');
 assert.deepStrictEqual(out.shared_definitions,data.shared_definitions);
 for(const c of out.cards)if(selected.has(c.id))for(const k of Object.keys(c))assert.deepStrictEqual(c[k],byId.get(c.id)[k],`${name} ${c.id}.${k}`);
}
assert.equal(read('selected-green.json').cards.length,518);
for(const c of read('selected-green.json').cards)assert(selected.has(c.id));
assert.equal(read('version.json').version,data.meta.version);
assert.equal(read('updates-delta.json').version,data.meta.version);
const katex=require('../web/vendor/katex.min.js'),math=require('../web/math.js');
const checkedFields=['title','formal','definitions','answer_criterion','context','why','status_note'];
function strings(c){return [...checkedFields.map(f=>c[f]).filter(x=>typeof x==='string'),...(c.context_blocks||[]).map(x=>x.text),...(c.progress||[]).map(x=>x.text),...(c.working_summary?.sentences||[])].filter(x=>typeof x==='string');}
function errors(texts){const result=[];for(const s of texts)for(const p of math.parts(s))if(p.math){try{katex.renderToString(p.formula,{throwOnError:true,displayMode:p.display,strict:'ignore',trust:false});}catch(e){result.push({formula:p.formula,error:e.message});}}return result;}
let formulaCount=0,preexisting=[];
for(const old of base.cards){if(!selected.has(old.id))continue;const c=byId.get(old.id),before=new Set(errors(strings(old)).map(x=>x.formula));
 for(const e of errors(strings(c))){assert(before.has(e.formula),old.id+' new math error: '+JSON.stringify(e));preexisting.push({id:old.id,...e});}
 for(const s of strings(c)){
  formulaCount+=math.parts(s).filter(p=>p.math).length;
  for(const match of s.matchAll(/\]\(definitions\.html#([a-z-]+)\)/g))assert(terms.has(match[1]),old.id+' dangling reference '+match[1]);
 }
}
for(const e of data.shared_definitions.entries){const es=errors([e.text]);assert.deepStrictEqual(es,[],e.id+' glossary math error');}
// Critical distinctions that a terminology cleanup must not erase.
assert(byId.get('TCS-0015').formal.includes('CC}_{B_2}'));
assert(byId.get('TCS-0016').formal.includes('2^{cn}'));
assert(byId.get('TCS-0016').definitions.includes('N=M(n)'));
assert(byId.get('TCS-4786').definitions.includes('0\\le s\\le N'));
assert(byId.get('TCS-4786').definitions.includes('CC}_{\\mathrm{DM}}'));
assert(byId.get('TCS-7243').definitions.includes('Each such gate, including a constant gate, contributes one'));
assert(byId.get('TCS-7243').definitions.includes('DM+c'));
assert(byId.get('TCS-6595').formal.includes('2^{(1-\\varepsilon)n(F)}(N(F)+1)^d'));
assert(byId.get('TCS-7532').formal.includes('polynomial-time computable maps'));
assert(byId.get('TCS-7524').context.includes('NEXP/poly'));
fs.writeFileSync('editorial/definitions-2026-11-20/validation.json',JSON.stringify({green:518,redUnchanged:638,formulaCount,exportAgreement:true,selectionUnchanged:true,preexistingMathErrors:preexisting},null,2)+'\n');
console.log(JSON.stringify({green:518,redUnchanged:638,formulaCount,existingMathErrors:preexisting.length,checks:'passed'},null,2));
