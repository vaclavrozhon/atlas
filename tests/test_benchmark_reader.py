"""Check the public projection against independent editorial membership, including migration."""
import collections
import csv
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from public_files import EXPORT_FILES, RETIRED_EXPORTS
from publish import publish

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
assert data['meta']['scope'] == 'TCS500' and data['meta']['total'] == len(ids) == 500
assert {c['id'] for c in data['cards']} == ids and len(data['cards']) == len(ids)
assert all(c['selection']['color'] == 'green' and c['area'] == c['selection']['area'] for c in data['cards'])
assert all(set(c['related_problem_ids']) <= ids for c in data['cards'])
assert {tuple(sorted((c['id'], other))) for c in data['cards'] for other in c['related_problem_ids']} == expected_edges
assert collections.Counter(c['area'] for c in data['cards']) == {a['area']:a['count'] for a in data['areas']}
assert all(not (site / name).exists() for name in RETIRED_EXPORTS) and all((site / name).is_file() for name in EXPORT_FILES)
assert not {'taxonomy','final_selection','benchmarks'} & data['meta'].keys()
assert json.loads((site/'data.js').read_text().removeprefix('window.TCS_ATLAS=').strip().removesuffix(';')) == data
assert {c['id'] for c in load('selected-green.json')['cards']} == ids
assert {c['id'] for c in load('solution-assessments.json')} == ids
for name in ['catalog.csv', 'solution-assessments.csv']:
    with (site/name).open(encoding='utf-8-sig',newline='') as f:
        assert {r['id'] for r in csv.DictReader(f)} == ids
for size in [50, 100, 200]:
    cards = load(f'selected-green-top{size}.json')['cards']
    assert len(cards) == size and {c['id'] for c in cards} <= ids
assert load('version.json')['version'] == data['meta']['version']
assert set(load('updates-delta.json')['changed_ids']) == ids and not load('updates-delta.json')['removed_ids']
assert all(c['id'] in ids for c in load('updates-delta.json')['cards'])
publish(site)
assert load('catalog.json') == data and not load('updates-delta.json')['changed_ids']
print(f"Public benchmark: {len(ids)} problems, {len(expected_edges)} edges, {len(data['areas'])} categories.")
