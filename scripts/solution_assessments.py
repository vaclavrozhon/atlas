"""Attach dated editorial judgments about whether a card's exact question is settled."""

import datetime
import json
from urllib.parse import urlsplit

from paths import DATA


def validate_assessment(card_id, record):
    def require(condition, message):
        if not condition:
            raise ValueError(f'{card_id}: {message}')

    def http(url):
        parts = urlsplit(url or '')
        return parts.scheme in {'http', 'https'} and bool(parts.netloc)

    probability = record['probability_solved']
    require(type(probability) in (int, float) and 0 <= probability <= 1, 'invalid probability')
    expected = True if probability > .90 else False if probability < .10 else None
    require(record['solved'] is expected, 'probability and solved flag disagree')
    reviewed = datetime.date.fromisoformat(record['reviewed_on'])
    require(bool(record['reason'].strip()), 'missing assessment reason')
    require(bool(record['area_at_review'].strip()), 'missing selected area')
    sources = record['sources']
    require(sources and all(s['title'] and http(s['url']) for s in sources), 'missing evidence')
    if record['solved'] is True:
        credit = record.get('attribution') or {}
        require(credit.get('group') in {'ai_lab', 'academic'} and credit.get('credit')
                and credit.get('basis') and http(credit.get('source_url')), 'missing solver provenance')
        require(record['solution_url'] in {s['url'] for s in sources}, 'missing solution reference')
        require(datetime.date.fromisoformat(record['public_date']) <= reviewed, 'invalid solution date')
        require(record['date_basis'] and http(record['date_source']), 'missing date provenance')
    else:
        require(all(record.get(key) is None for key in ('solution_url', 'public_date', 'date_basis', 'date_source', 'attribution')),
                'unconfirmed solution on the timeline')


def attach_solution_assessments(data):
    records = json.loads((DATA / 'solution_assessments.json').read_text())['assessments']
    for card_id, record in records.items():
        validate_assessment(card_id, record)
    for card in data['cards']:
        if card['id'] in records:
            card['solution_assessment'] = records[card['id']]


def write_solution_exports(site, cards, atomic, csvtext):
    rows = []
    for card in cards:
        if 'solution_assessment' in card:
            a = card['solution_assessment']
            rows.append(dict(id=card['id'], title=card['title'], **a))
    rows.sort(key=lambda row: (row.get('public_date') or '9999', row['id']))
    atomic(site / 'solution-assessments.json', json.dumps(rows, ensure_ascii=False, indent=2) + '\n')
    fields = ['id', 'title', 'area_at_review', 'solved', 'probability_solved', 'probability_solved_upper_bound', 'reviewed_on', 'public_date',
              'date_basis', 'date_source', 'solution_url', 'solver_group', 'solver_credit', 'attribution_source',
              'attribution_basis', 'reason', 'sources']
    export = [dict(row, solved={True: 'true', False: 'false', None: 'uncertain'}[row['solved']],
                   solver_group=row.get('attribution', {}).get('group', ''),
                   solver_credit=row.get('attribution', {}).get('credit', ''),
                   attribution_source=row.get('attribution', {}).get('source_url', ''),
                   attribution_basis=row.get('attribution', {}).get('basis', ''),
                   sources=' | '.join(s['url'] for s in row['sources'])) for row in rows]
    atomic(site / 'solution-assessments.csv', csvtext(export, fields))
