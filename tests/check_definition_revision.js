/* Audit the two green-card terminology passes against the downloaded publication. */
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const {execFileSync} = require('node:child_process');
const katex = require('../web/vendor/katex.min.js');
const math = require('../web/math.js');

process.chdir(path.resolve(__dirname, '..'));
const read = file => JSON.parse(fs.readFileSync(file, 'utf8'));
const first = read('editorial/definitions-2026-11-20/manifest.json');
const baselineJSON = execFileSync('git', ['show', first.base_commit + ':catalog.json'], {
  encoding: 'utf8', maxBuffer: 40 * 1024 * 1024
});
// The downloaded snapshot predates the public rename. URLs and file paths keep their original slugs.
const baseline = JSON.parse(baselineJSON.replace(/ [Aa]tlas(?=[ ’'])/g, ' TCS500 benchmark'));
const data = read('build/catalog.json');
const selected = new Set(first.green_ids);
assert.equal(selected.size, 518);
const archived = 'TCS-6874';
assert.deepEqual(data.meta.definition_revision.followup.archived_ids, [archived]);
assert(selected.delete(archived));
const archive = read('data/archive/cards/' + archived + '.json');
assert.equal(archive.id, archived);
assert.equal(archive.status, 'resolved');
assert.equal(archive.benchmark_eligibility.open_at_cutoff, false);
assert(archive.benchmark_eligibility.resolution_first_public_on < archive.benchmark_eligibility.cutoff);
assert(archive.references.some(r => r.id === archive.benchmark_eligibility.reference));
assert(read('data/archive/index.json')[archived]);

const oldById = new Map(baseline.cards.map(c => [c.id, c]));
const byId = new Map(data.cards.map(c => [c.id, c]));
const surviving = baseline.cards.filter(c => c.id !== archived);
const ramsey = byId.get('TCS-7534');
assert(ramsey);
assert.deepEqual(data.cards.filter(c => c !== ramsey).map(c => c.id), surviving.map(c => c.id));
const editorial = read('data/final_selection.json').cards;
const terms = new Set(data.shared_definitions.entries.map(d => d.id));
assert.equal(terms.size, data.shared_definitions.entries.length);
const removed = oldById.get(archived);
let red = 0;
for (const source of surviving) {
  const card = byId.get(source.id);
  const expected = {...source};
  if (source.area === removed.area) {
    expected.importance_count--;
    if (source.importance_rank > removed.importance_rank) expected.importance_rank--;
  }
  if (source.area === ramsey.area) {
    expected.importance_count++;
    if (expected.importance_rank >= ramsey.importance_rank) expected.importance_rank++;
  }
  const entry = editorial[source.id];
  expected.selection = {color: entry.color, area: entry.selected_area || source.area,
    area_options: [source.area, ...(entry.alternate_area ? [entry.alternate_area] : [])]};
  for (const key of ['reserve_reason','upvoted_red_reason']) {
    if (entry[key]) expected.selection[key] = entry[key];
  }
  if (source.related_problem_ids) {
    expected.related_problem_ids = source.related_problem_ids.filter(id => id !== archived);
    if (ramsey.related_problem_ids.includes(source.id)) expected.related_problem_ids.push(ramsey.id);
  }
  if (!selected.has(card.id)) {
    assert.deepEqual(card, expected, 'Unselected content changed on ' + card.id);
    red++;
  }
  for (const field of ['selection', 'area', 'importance', 'importance_rank', 'importance_count',
                       'benchmark_focus', 'related_problem_ids', 'status', 'source_formulation',
                       'textbook_notes', 'statement_review', 'quality_review']) {
    assert.deepEqual(card[field], expected[field], card.id + ' ' + field);
  }
  if (selected.has(card.id)) {
    for (const field of ['formal', 'definitions', 'answer_criterion']) assert(card[field]?.trim(), card.id + ' ' + field);
    assert(card.definition_refs.length && card.definition_refs.every(id => terms.has(id)), card.id);
  }
}
assert.equal(red, 638);

const bundled = fs.readFileSync('build/data.js', 'utf8').replace(/^window\.TCS_ATLAS=/, '').trim().replace(/;$/, '');
assert.deepEqual(JSON.parse(bundled), data);
const green = read('build/selected-green.json');
const yellow = read('build/selected-yellow.json');
const reviewed = [...green.cards, ...yellow.cards];
assert.deepEqual(new Set(reviewed.map(c => c.id)), new Set([...selected, ramsey.id]));
assert.equal(green.cards.length, 500);
assert.equal(yellow.cards.length, 18);
assert.deepEqual(green.shared_definitions, data.shared_definitions);
assert.equal(new Set(green.cards.map(c => c.effective_selection.area)).size, 35);
assert.equal(data.selection_snapshot.catalog_version, data.meta.final_selection.version);
const choices = new Map(data.selection_snapshot.choices.map(c => [c.problem_id, c]));
for (const {effective_selection: choice, ...card} of reviewed) {
  assert.deepEqual(card, byId.get(card.id));
  const saved = choices.get(card.id) || card.selection;
  assert.deepEqual(choice, {color: saved.color, area: saved.area, revision: saved.revision || 0});
}
for (const name of ['top100', 'top500', 'top1000', 'top100-statements']) {
  const out = read('build/' + name + '.json');
  const quotas = out.subbenchmark.quotas;
  // The original relative ranking survives removal. Take its new category prefixes.
  const expected = data.cards.filter(c => c.importance_rank <= quotas[c.selection_group]);
  assert.deepEqual(out.cards.map(c => c.id), expected.map(c => c.id), name);
  assert.deepEqual(out.shared_definitions, data.shared_definitions);
  for (const card of out.cards) {
    for (const key of Object.keys(card)) assert.deepEqual(card[key], byId.get(card.id)[key], name + ' ' + card.id + '.' + key);
  }
}
assert.equal(read('build/version.json').version, data.meta.version);
assert.equal(read('build/updates-delta.json').version, data.meta.version);

function validateText(text, label, refs) {
  for (const match of text.matchAll(/\]\(definitions\.html#([a-z-]+)\)/g)) {
    assert(terms.has(match[1]) && refs.includes(match[1]), label + ' ' + match[1]);
  }
  const expressions = math.parts(text).filter(p => p.math);
  for (const expression of expressions) {
    assert.doesNotThrow(() => katex.renderToString(expression.formula, {
      throwOnError: true, displayMode: expression.display, strict: 'ignore', trust: false
    }), label + ' ' + expression.formula);
  }
  return expressions.length;
}
let formulas = 0;
for (const card of reviewed) {
  const texts = ['title','formal','definitions','answer_criterion','context','why','status_note'].map(k => card[k]);
  texts.push(...(card.context_blocks || []).map(x => x.text), ...(card.progress || []).map(x => x.text),
             ...(card.working_summary?.sentences || []));
  for (const text of texts) if (typeof text === 'string') formulas += validateText(text, card.id, card.definition_refs);
}
for (const entry of data.shared_definitions.entries) validateText(entry.text, entry.id, [...terms]);
for (const field of ['formal', 'definitions', 'answer_criterion']) validateText(archive[field], archive.id, archive.definition_refs);

// Distinctions that cannot be discarded by renaming notation or extracting definitions.
assert(byId.get('TCS-0015').formal.includes('CC}_{B_2}'));
assert(byId.get('TCS-0016').formal.includes('2^{cn}'));
assert(byId.get('TCS-0016').definitions.includes('N=M(n)'));
assert(byId.get('TCS-4786').definitions.includes('0\\le s\\le N'));
assert(byId.get('TCS-4786').definitions.includes('CC}_{\\mathrm{DM}}'));
assert(byId.get('TCS-7243').definitions.includes('Each such gate, including a constant gate, contributes one'));
assert(byId.get('TCS-7243').definitions.includes('DM+c'));
for (const id of ['TCS-6593', 'TCS-6595']) assert(byId.get(id).definitions.includes('definitions.html#sat-encoding'));
assert(byId.get('TCS-6595').formal.includes('2^{(1-\\varepsilon)n(F)}(N(F)+1)^d'));
assert(byId.get('TCS-7532').formal.includes('polynomial-time computable maps'));
assert(byId.get('TCS-7524').context.includes('NEXP/poly'));
assert(byId.get('TCS-6558').answer_criterion.includes('(n-1)^2'));
console.log(JSON.stringify({green: green.cards.length, yellow: yellow.cards.length, red, categories: 35, archived, terms: terms.size, formulas}));
