"""Active cards are editable inputs; inactive cards are preserved in the archive.

Ordinary consumers read only the small archive index and filenames, never the
archived card contents. Directory placement is the activity state; a card's
scientific status (open, uncertain, resolved, etc.) is a separate property.
"""

import json
import re
import datetime
from urllib.parse import urlsplit

from paths import CARDS, ARCHIVE, ARCHIVED_CARDS

INDEX = ARCHIVE / 'index.json'
BENCHMARK_CUTOFF = datetime.date(2023, 1, 1)
CUTOFF_LABEL = f'{BENCHMARK_CUTOFF:%B} {BENCHMARK_CUTOFF.day}, {BENCHMARK_CUTOFF.year}'


def eligible_candidate(card):
    """Scientific resolution after the benchmark cutoff does not retire a card."""
    if card.get('scope_exclusion') or card.get('status') == 'excluded':
        return False
    if card.get('status') != 'resolved':
        return True
    record = card.get('benchmark_eligibility', {})
    if not isinstance(record, dict) or record.get('cutoff') != BENCHMARK_CUTOFF.isoformat():
        return False
    try:
        resolved = datetime.date.fromisoformat(record.get('resolution_first_public_on', ''))
        if record.get('open_at_cutoff', False) is None:
            # Some retained questions have an open-status witness only from a later date.
            open_as_of = datetime.date.fromisoformat(record.get('open_as_of', ''))
            if not (BENCHMARK_CUTOFF <= open_as_of < resolved and evidence_url(record.get('open_source_url'))):
                return False
        elif record.get('open_at_cutoff') is not True:
            return False
    except (TypeError, ValueError):
        return False
    return (BENCHMARK_CUTOFF <= resolved <= datetime.date.today()
            and evidence_url(record.get('source_url'))
            and isinstance(record.get('reason'), str) and bool(record['reason'].strip()))


def evidence_url(value):
    if not isinstance(value, str):
        return False
    try:
        parts = urlsplit(value)
    except ValueError:
        return False
    return parts.scheme in {'https', 'http'} and bool(parts.netloc)


def read_inactive():
    records = json.loads(INDEX.read_text())
    if not isinstance(records, dict) or any(
        not re.fullmatch(r'TCS-\d{4,}', identifier)
        or not isinstance(reason, str) or not reason.strip()
        for identifier, reason in records.items()
    ):
        raise ValueError('Inactive records must map stable IDs to nonempty reasons')
    # An archived file also reserves its identity if an index entry is missing.
    # Do not open it: old content need not satisfy today's authoring schema.
    for path in ARCHIVED_CARDS.glob('TCS-*.json'):
        if not re.fullmatch(r'TCS-\d{4,}', path.stem):
            raise ValueError(f'Invalid archived card filename: {path.name}')
        records.setdefault(path.stem, 'Archived card; disposition not recorded in the index.')
    return records


def active_card_paths():
    inactive = read_inactive()
    return [path for path in sorted(CARDS.glob('*.json')) if path.stem not in inactive]
