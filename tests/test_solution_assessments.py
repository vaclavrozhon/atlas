"""Check dated cohort coverage, threshold boundaries and the timeline exports."""

import csv
import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from solution_assessments import validate_assessment


def read(name):
    return json.loads((ROOT / name).read_text())


def main():
    review = read('data/solution_assessments.json')
    records = review['assessments']
    ids = sorted(records)
    assert hashlib.sha256(('\n'.join(ids) + '\n').encode()).hexdigest() == review['cohort_sha256']
    catalogue = read('build/catalog.json')
    green = read('build/selected-green.json')
    snapshot = green['selection_snapshot']
    if (green['meta']['final_selection']['version'], snapshot['version'], snapshot['captured_on']) == (
            review['selection_version'], review['shared_choices_version'], review['as_of']):
        yellow = read('build/selected-yellow.json')
        assert set(ids) == {c['id'] for c in green['cards'] + yellow['cards']}
        areas = {a['area'] for a in catalogue['areas']}
        assert all(v['area_at_review'] in areas for v in records.values())
    assert records == {c['id']: c['solution_assessment'] for c in catalogue['cards']
                       if 'solution_assessment' in c}
    rows = read('build/solution-assessments.json')
    assert len(rows) == len(ids)
    assert {r['id'] for r in rows} == set(ids)
    with (ROOT / 'build/solution-assessments.csv').open(encoding='utf-8-sig', newline='') as f:
        csv_rows = list(csv.DictReader(f))
    assert len(rows) == len(csv_rows)
    for row, flat in zip(rows, csv_rows):
        record = records[row['id']]
        assert all(row[key] == value for key, value in record.items())
        assert flat['id'] == row['id']
        assert flat['area_at_review'] == record['area_at_review']
        assert flat['solved'] == {True: 'true', False: 'false', None: 'uncertain'}[record['solved']]
        assert float(flat['probability_solved']) == record['probability_solved']
        assert flat['public_date'] == (record.get('public_date') or '')
        assert flat['solution_url'] == (record.get('solution_url') or '')
        assert flat['solver_group'] == record.get('attribution', {}).get('group', '')
        assert flat['attribution_source'] == record.get('attribution', {}).get('source_url', '')
        assert record['search_query'].strip()
    undecided = dict(next(iter(records.values())), solved=None)
    for key in ('solution_url', 'public_date', 'date_basis', 'date_source', 'attribution'):
        undecided.pop(key, None)
    for probability in (.10, .90):
        validate_assessment('boundary', dict(undecided, probability_solved=probability))
        try:
            validate_assessment('boundary', dict(undecided, probability_solved=probability, solved=False))
        except ValueError:
            pass
        else:
            raise AssertionError('The review interval includes both endpoints')


if __name__ == '__main__':
    main()
