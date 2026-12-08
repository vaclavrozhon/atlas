"""Project the editorial catalogue onto the published TCS500 selection."""
import collections
import hashlib
import json
import re

from card_activity import BENCHMARK_CUTOFF
from catalog_exports import atomic, csvtext, jsdump
from green_subsets import write_green_subsets
from paths import DATA
from public_catalog import public_card
from lean_targets import MANIFEST as LEAN_RELEASE, attach_targets
from shared_definitions import write_glossary
from solution_assessments import write_solution_exports
from solution_progress import progress_page


def benchmark(data, now, historical):
    edition = data['meta']['green_subsets']
    covered = collections.defaultdict(list)
    for card in data['cards']:
        if parent := card['selection'].get('covered_by'):
            covered[parent].append(card['id'])
    cards = [public_card(c) for c in data['cards'] if c['selection']['color'] == 'green']
    ids = {c['id'] for c in cards}
    if not ids or len(cards) != len(ids):
        raise ValueError('The selection must contain distinct problems')
    for c in cards:
        c['area'] = c['selection']['area']
        aliases = c.get('merged_from', []) + covered[c['id']]
        if aliases:
            c['permalink_aliases'] = aliases
        c['related_problem_ids'] = [key for key in c.get('related_problem_ids', []) if key in ids]
        for key in ('original_area', 'importance_rank', 'importance_count', 'importance', 'category_assignment',
                    'selection_group', 'selection_target', 'benchmark_focus'):
            c.pop(key, None)
    counts = collections.Counter(c['area'] for c in cards)
    areas = [dict(id=a['id'], area=a['area'], label=a['label'], count=counts[a['area']])
             for a in data['areas'] if a['area'] in counts]
    if len(areas) != len(counts):
        raise ValueError('A selected category is missing its label')
    meta = dict(scope='TCS500', total=len(cards), cutoff=BENCHMARK_CUTOFF.isoformat(),
                edition=data['meta']['final_selection']['reviewed_on'], green_subsets=edition)
    former = json.loads((DATA / 'former_benchmark_cards.json').read_text())
    meta['former_card_sources'] = {}
    for identifier, record in former.items():
        revision = record['revision']
        if (identifier in ids or not re.fullmatch(r'TCS-\d{4,}', identifier)
                or not re.fullmatch('[0-9a-f]{40}', revision)
                or record['disposition'] not in {'reserve', 'archived'} or not record['title']):
            raise ValueError(f'Invalid former benchmark card: {identifier}')
        meta['former_card_sources'][identifier] = dict(
            title=record['title'], disposition=record['disposition'],
            url=f'https://github.com/vaclavrozhon/atlas/blob/{revision}/data/cards/{identifier}.json')
        if record['disposition'] == 'archived':
            replacement = record['replacement']
            if replacement not in ids or not record['reason'].strip():
                raise ValueError(f'Archived card {identifier} needs a reason and active replacement')
            meta['former_card_sources'][identifier].update(
                reason=record['reason'], replacement=replacement)
    release = json.loads(LEAN_RELEASE.read_text())
    meta['lean'] = attach_targets(cards, data['shared_definitions'], release)
    by_id = {c['id']: c for c in data['cards']}
    historical_ids = []
    for entry in historical['problems']:
        if entry['id'].startswith('TCS-'):
            previous = public_card(by_id[entry['id']])
            if snapshot := entry.get('lean_snapshot'):
                archived_release = {'revision': snapshot['revision'], 'targets': {entry['id']: snapshot}}
            else:
                archived_release = release
            attach_targets([previous], data['shared_definitions'], archived_release)
            entry['formal'] = previous['formal']
            if note := by_id[entry['id']].get('status_note'):
                entry['result'] = note
            if 'lean' in previous:
                entry['lean'] = previous['lean']
            historical_ids.append(entry['id'])
    meta['historical_card_ids'] = historical_ids
    result = dict(meta=meta, areas=areas, cards=cards, shared_definitions=data['shared_definitions'])
    meta['version'] = hashlib.sha256(jsdump([result, historical]).encode()).hexdigest()[:20]
    meta['updated_at'] = now
    return result


def write_benchmark(site, data, historical):
    cards, glossary = data['cards'], data['shared_definitions']
    atomic(site / 'catalog.json', jsdump(data))
    atomic(site / 'data.js', 'window.TCS_ATLAS=' + jsdump(data).replace('</', '<\\/') + ';\n')
    fields = ['id', 'title', 'area', 'summary', 'formal', 'definitions', 'answer_criterion',
              'lean_url', 'lean_declaration', 'prove2me_url', 'lean_proof_url', 'lean_proof_date', 'public_solution_likely', 'probability_solved', 'probability_solved_upper_bound',
              'reviewed_on', 'public_date', 'solution_url', 'references', 'related_problem_ids']
    rows = []
    for card in cards:
        a = card['solution_assessment']
        rows.append(dict(card, **{k: a.get(k) for k in fields if k in a},
                         lean_url=card.get('lean', {}).get('url', ''),
                         lean_declaration=card.get('lean', {}).get('declaration', ''),
                         prove2me_url=card.get('lean', {}).get('prove2me_url', ''),
                         lean_proof_url=a.get('lean_proof', {}).get('url', ''),
                         lean_proof_date=a.get('lean_proof', {}).get('date', ''),
                         public_solution_likely=a['solved'],
                         summary=' '.join(card.get('working_summary', {}).get('sentences', [])),
                         references=' | '.join(r['url'] for r in card['references']),
                         related_problem_ids=' | '.join(card['related_problem_ids'])))
    atomic(site / 'catalog.csv', csvtext(rows, fields))
    atomic(site / 'areas.csv', csvtext(data['areas'], ['id', 'area', 'label', 'count']))
    sources = {r['url']: r for c in cards for r in c['references']}
    atomic(site / 'sources.csv', csvtext(sources.values(), ['title', 'authors', 'year', 'url', 'pdf_url', 'locator']))
    atomic(site / 'coverage.json', jsdump(dict(meta=data['meta'], areas=data['areas'], sources=len(sources))))
    selected = [dict(c, effective_selection=c['selection']) for c in cards]
    atomic(site / 'selected-green.json', jsdump(dict(meta=data['meta'], shared_definitions=glossary, cards=selected)))
    write_green_subsets(site, data, selected, atomic)
    write_glossary(site, glossary, atomic, jsdump)
    write_solution_exports(site, cards, atomic, csvtext)
    atomic(site / 'progress.html', progress_page(data, historical))
