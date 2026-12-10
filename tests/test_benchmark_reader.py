"""Check the public projection against independent editorial membership, including migration."""
import collections
import csv
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from lean_targets import MANIFEST, attach_targets
from logistic_fit import raw_logistic_fit
from public_files import EXPORT_FILES, RETIRED_EXPORTS
from publish import publish
from solution_progress import progress_page

site = ROOT / 'build'
load = lambda name: json.loads((site / name).read_text())
selection = json.loads((ROOT / 'data/final_selection.json').read_text())['cards']
ids = {key for key, entry in selection.items() if entry['color'] == 'green'}
previous = load('catalog.json')
expected_edges = {tuple(sorted((c['id'], other))) for c in previous['cards'] if c['id'] in ids
                  for other in c['related_problem_ids'] if other in ids}
assert (site / 'selected-yellow.json').is_file(), 'Exercise migration from the editorial build'
publish(site)
data = load('catalog.json')
assert data['meta']['scope'] == 'TCS500' and data['meta']['total'] == len(ids)
assert data['meta']['cutoff'] == '2026-01-01'
assert {c['id'] for c in data['cards']} == ids and len(data['cards']) == len(ids)
numbers = json.loads((ROOT / 'data/problem_numbers.json').read_text())
assert sorted(numbers.values()) == list(range(1, 501))
assert {c['id']: c['number'] for c in data['cards']} == numbers
assert numbers['TCS-0001'] == 1 and numbers['TCS-6508'] == 269 and numbers['TCS-4894'] == 500
assert 'TCS-0427' in ids and 'TCS-6527' not in ids
assert 'historical_card_ids' not in data['meta']
assert all(c['selection']['color'] == 'green' and c['area'] == c['selection']['area'] for c in data['cards'])
assert all(set(c['related_problem_ids']) <= ids for c in data['cards'])
aliases = {old: c['id'] for c in data['cards'] for old in c.get('permalink_aliases', [])}
assert not aliases.keys() & ids
assert all(aliases[old] == entry['covered_by'] for old, entry in selection.items() if 'covered_by' in entry)
assert {tuple(sorted((c['id'], other))) for c in data['cards'] for other in c['related_problem_ids']} == expected_edges
assert collections.Counter(c['area'] for c in data['cards']) == {a['area']:a['count'] for a in data['areas']}
assert all(not (site / name).exists() for name in RETIRED_EXPORTS) and all((site / name).is_file() for name in EXPORT_FILES)
assert not {'taxonomy','final_selection','benchmarks'} & data['meta'].keys()
assert json.loads((site/'data.js').read_text().removeprefix('window.TCS_ATLAS=').strip().removesuffix(';')) == data
assert {c['id'] for c in load('selected-green.json')['cards']} == ids
assert {c['id'] for c in load('solution-assessments.json')} == ids
for card in data['cards']:
    record = card.get('benchmark_eligibility', {})
    if 'open_at_cutoff' in record and record['open_at_cutoff'] is None:
        assert record['cutoff'] <= record['open_as_of'] < record['resolution_first_public_on']
        assert record['open_source_url'].startswith(('https://', 'http://'))
for name in ['catalog.csv', 'solution-assessments.csv']:
    with (site/name).open(encoding='utf-8-sig',newline='') as f:
        assert {r['id'] for r in csv.DictReader(f)} == ids
release = json.loads(MANIFEST.read_text())
revision = release['revision']
assert data['meta']['lean']['revision'] == revision
hosted = {key: entry['prove2me_url'] for key, entry in release['targets'].items()}
assert set(hosted) == ids and len(set(hosted.values())) == len(ids)
with (site/'catalog.csv').open(encoding='utf-8-sig', newline='') as f:
    csv_rows = {row['id']: row for row in csv.DictReader(f)}
for card in data['cards']:
    lean = card.get('lean', {})
    assert int(csv_rows[card['id']]['number']) == card['number']
    assert csv_rows[card['id']]['lean_url'] == lean.get('url', '')
    assert csv_rows[card['id']]['lean_declaration'] == lean.get('declaration', '')
    assert csv_rows[card['id']]['prove2me_url'] == lean['prove2me_url'] == hosted[card['id']]
    if lean:
        assert f'/blob/{revision}/' in lean['url'] and '#L' in lean['url']
former = data['meta']['former_card_sources']
assert former.keys().isdisjoint(ids | aliases.keys())
for key, value in former.items():
    assert key in value['url']
    if value['disposition'] == 'archived':
        assert key not in ids and value['replacement'] in ids and value['reason'].strip()
    else:
        assert value['disposition'] == 'reserve' and selection[key]['color'] == 'yellow'
assert former['TCS-6359']['disposition'] == 'archived'
assert 'TCS-6359' not in selection
assert former['TCS-6527']['disposition'] == 'archived'
assert former['TCS-6527']['replacement'] == 'TCS-0427'

# The English acceptance criterion and shared definitions are part of the contract.
card = next(c for c in data['cards'] if c.get('lean') and c.get('definition_refs'))
changed = dict(card, answer_criterion=card['answer_criterion'] + ' (changed)')
attach_targets([changed], data['shared_definitions'], release)
assert 'lean' not in changed
changed_glossary = json.loads(json.dumps(data['shared_definitions']))
for entry in changed_glossary['entries']:
    if entry['id'] == card['definition_refs'][0]:
        entry['text'] += ' (changed)'
changed = dict(card)
attach_targets([changed], changed_glossary, release)
assert 'lean' not in changed
for size in [50, 100, 200]:
    export = load(f'selected-green-top{size}.json')
    frozen_ids = data['meta']['green_subsets']['member_ids'][str(size)]
    assert len(set(frozen_ids)) == size
    assert [c['id'] for c in export['cards']] == [i for i in frozen_ids if i in ids]
    assert export['subset']['missing_from_current_green'] == [i for i in frozen_ids if i not in ids]
same_paper = [c for c in data['cards'] if c['solution_assessment'].get('solution_url') == 'https://arxiv.org/abs/2607.09558']
assert [(c['id'], c['merged_from'], c['solution_assessment']['public_date']) for c in same_paper] == [
    ('TCS-7192', ['TCS-1649'], '2026-07-10')]
assert load('version.json')['version'] == data['meta']['version']
assert set(load('updates-delta.json')['changed_ids']) == ids and not load('updates-delta.json')['removed_ids']
assert all(c['id'] in ids for c in load('updates-delta.json')['cards'])
publish(site)
assert load('catalog.json') == data and not load('updates-delta.json')['changed_ids']


def progress(cards):
    fixture = dict(meta={'cutoff': data['meta']['cutoff']}, areas=[{'area': 'a', 'label': 'Area A'}], cards=cards)
    return progress_page(fixture)


def chart_data(html, identifier):
    marker = f'<script id="{identifier}" type="application/json">'
    return json.loads(html.split(marker, 1)[1].split('</script>', 1)[0])


def timeline_points(html):
    return chart_data(html, 'timeline-data')['points']


def solution(identifier, published, proved=None):
    assessment = dict(solved=True, reviewed_on='2026-01-03', public_date=published,
                      solution_url='https://example.org/paper', attribution={'credit': 'Author'})
    if proved:
        assessment['lean_proof'] = {'date': proved, 'url': 'https://example.org/proof'}
    return dict(id=identifier, title=identifier, area='a', solution_assessment=assessment)


sample = [solution('TCS-0001', '2026-01-02', '2026-01-03'),
          solution('TCS-0002', '2026-01-03', '2026-01-05'),
          solution('TCS-0003', '2026-01-03', '2026-01-03'),
          solution('TCS-0004', '2026-01-01')]
html = progress(sample)
# The timeline begins at the cutoff and counts solutions published on the same day together.
assert timeline_points(html) == [['2026-01-01', 1], ['2026-01-02', 2], ['2026-01-03', 4]]
# A later proof stays visible on its own date in the publication history and in the area totals.
lean_day = html.split('id="published-2026-01-05"', 1)[1].split('</section>', 1)[0]
assert '1 Lean proof' in lean_day and 'index.html#TCS-0002' in lean_day
assert 'Area A, 4 problems. Lean-verified 3 (75%) · Public solution likely 1 (25%)' in html
open_card = dict(id='TCS-0005', title='Open', area='a', solution_assessment=dict(solved=False, reviewed_on='2026-01-03'))
assert timeline_points(progress([open_card])) == [['2026-01-01', 0], ['2026-01-03', 0]]

published_page = (site / 'progress.html').read_text()
official_chart = chart_data(published_page, 'timeline-data')
assert official_chart['points'][0][0] == data['meta']['cutoff']
assert official_chart['total'] == len(ids)
assert official_chart['points'][-1][1] == sum(c['solution_assessment']['solved'] is True for c in data['cards'])
assert 'historical-timeline-data' not in published_page and 'id="historical"' not in published_page
# Daily least squares includes the flat intervals between publications up to the review.
irregular = [('2026-01-01', 0), ('2026-01-04', 4), ('2026-01-09', 5),
             ('2026-01-11', 7), ('2026-01-16', 14)]
fit = raw_logistic_fit(irregular, 100, '2026-01-21')
# Independently fitted by scipy.optimize.curve_fit on the 21 daily counts.
assert abs(fit['rate'] - 0.11298832) < 1e-7
assert abs(fit['midpoint'] - 34.2987531) < 1e-5
assert raw_logistic_fit(irregular[:1], 100, '2026-01-21') is None
assert raw_logistic_fit([('2026-01-01', 0), ('2026-01-03', 100)], 100, '2026-01-05') is None
print(f"Public benchmark: {len(ids)} problems, {len(expected_edges)} edges, {len(data['areas'])} categories.")
