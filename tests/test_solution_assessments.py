"""Check dated cohort coverage, threshold boundaries and the timeline exports."""

import csv
import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from solution_assessments import attach_solution_assessments, validate_assessment


def read(name):
    return json.loads((ROOT / name).read_text())


def main():
    review = read('data/solution_assessments.json')
    records = review['assessments']
    proofs = read('data/lean_proofs.json')
    ids = sorted(records)
    assert hashlib.sha256(('\n'.join(ids) + '\n').encode()).hexdigest() == review['cohort_sha256']
    catalogue = read('build/catalog.json')
    green = read('build/selected-green.json')
    yellow = read('build/selected-yellow.json')
    assert set(ids) == {c['id'] for c in green['cards'] + yellow['cards']}
    selection = catalogue['meta']['final_selection']
    assert review['selection_version'] == selection['version']
    subsets = catalogue['meta']['green_subsets']
    if subsets['edition'] == selection['reviewed_on']:
        green_ids = sorted(c['id'] for c in green['cards'])
        cohort_hash = hashlib.sha256(('\n'.join(green_ids) + '\n').encode()).hexdigest()
        assert subsets['parent_cohort_sha256'] == cohort_hash
        assert subsets['selection_version'] == selection['version']
        assert all(set(members) <= set(green_ids) for members in subsets['member_ids'].values())
    areas = {a['area'] for a in catalogue['areas']}
    assert all(v['area_at_review'] in areas for v in records.values())
    published = {c['id']: c['solution_assessment'] for c in catalogue['cards'] if 'solution_assessment' in c}
    assert set(published) == set(records)
    rows = read('build/solution-assessments.json')
    assert len(rows) == len(ids)
    assert {r['id'] for r in rows} == set(ids)
    with (ROOT / 'build/solution-assessments.csv').open(encoding='utf-8-sig', newline='') as f:
        csv_rows = list(csv.DictReader(f))
    assert len(rows) == len(csv_rows)
    for row, flat in zip(rows, csv_rows):
        record = records[row['id']]
        assert {k: v for k,v in row.items() if k not in {'id','title'}} == published[row['id']]
        assert 'search_query' not in row and row['solved'] is record['solved'] and row['sources']
        assert flat['id'] == row['id']
        assert flat['area_at_review'] == record['area_at_review']
        assert flat['solved'] == {True: 'true', False: 'false', None: 'uncertain'}[record['solved']]
        if record['probability_solved'] == .05:
            assert row['probability_solved'] is None and row['probability_solved_upper_bound'] == .05
            assert flat['probability_solved'] == '' and float(flat['probability_solved_upper_bound']) == .05
        else:
            assert row['probability_solved'] == float(flat['probability_solved']) == record['probability_solved']
            assert not flat['probability_solved_upper_bound']
        assert flat['public_date'] == (record.get('public_date') or '')
        assert flat['solution_url'] == (record.get('solution_url') or '')
        proof = row.get('lean_proof', {})
        assert flat['lean_proof_date'] == proof.get('date', '')
        assert flat['lean_proof_url'] == proof.get('url', '')
        if proof:
            assert row['solved'] is True and proof['date'] >= row['public_date']
            saved = proofs[row['id']]
            assert proof == {k: saved[k] for k in ('date', 'url', 'date_source', 'note')}
        assert flat['solver_group'] == record.get('attribution', {}).get('group', '')
        assert flat['attribution_source'] == record.get('attribution', {}).get('source_url', '')
        assert record['search_query'].strip()
    # A reference for an older formulation cannot substantiate an edited question.
    example = next(c for c in green['cards'] if c['solution_assessment'].get('lean_proof'))
    changed = dict(example, formal=example['formal'] + ' Additional hypothesis.')
    attach_solution_assessments(dict(shared_definitions=catalogue['shared_definitions'], cards=[changed]))
    assert 'lean_proof' not in changed['solution_assessment']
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
