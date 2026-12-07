"""Build the reader from complete canonical cards; generated files are outputs."""

import argparse
import collections
import datetime
import fcntl
import hashlib
import json
import re
import shutil
from pathlib import Path
from string import Template

from paths import ROOT, DATA, WEB, BUILD
from card_schema import reader_record
from public_catalog import public_card
from public_files import WEB_ASSETS, RETIRED_EXPORTS
from benchmark_reader import benchmark, write_benchmark
from categories import BY_KEY
from catalog_exports import atomic, jsdump, write_catalog_exports, write_live_updates
from importance import apply_importance, validate_importance
from taxonomy import apply_taxonomy
from card_activity import BENCHMARK_CUTOFF, CUTOFF_LABEL, read_inactive, active_card_paths, eligible_candidate, retained_historical_card
from related_problems import apply_related_problems
from final_selection import apply_final_selection
from shared_definitions import attach_shared_definitions
from solution_assessments import attach_solution_assessments

BASE, SITE, CARDS = ROOT, BUILD, DATA / 'cards'


def validate_card(card, path, criteria):
    for field in [
        'title', 'area', 'formal', 'context', 'why', 'progress', 'references',
        'criterion', 'question_type', 'answer_criterion',
    ]:
        if not card.get(field):
            raise ValueError(f'{path.name}: missing {field}')
    if card['question_type'] not in {'yes_no', 'asymptotic_complexity', 'exact_value',
                                    'numerical_value', 'function'}:
        raise ValueError(f'{path.name}: unsupported question type; see docs/RULES.md')
    if not isinstance(card['answer_criterion'], str):
        raise ValueError(f'{path.name}: answer criterion must be text')
    if 'answer_parts' in card:
        parts = card['answer_parts']
        if (card['question_type'] != 'yes_no' or not isinstance(parts, list)
                or len(parts) < 2 or any(not isinstance(p, str) or not p.strip() for p in parts)
                or len(set(parts)) != len(parts)):
            raise ValueError(f'{path.name}: answer_parts requires distinct, named yes/no questions')
    statement_review = card.get('statement_review')
    if statement_review:
        if statement_review.get('status') not in {'revised', 'needs_specification'}:
            raise ValueError(f'{path.name}: unknown statement review status')
        if not card.get('definitions'):
            raise ValueError(f'{path.name}: statement review requires definitions')
        if statement_review['status'] == 'needs_specification' and not statement_review.get('remaining_issue'):
            raise ValueError(f'{path.name}: unfinished formulation must identify its gap')
    if card['area'] not in BY_KEY:
        raise ValueError('Unknown area ' + card['area'])
    if card['criterion'] not in criteria:
        raise ValueError('Unknown criterion')
    validate_importance(card.get('importance'))
    refs = {ref['id'] for ref in card['references']}
    for ref in card['references']:
        if not ref.get('title') or not ref.get('url', '').startswith(('https://', 'http://')):
            raise ValueError('Invalid reference')
    for step in card['progress']:
        if step['citation'] not in refs:
            raise ValueError('Unknown progress citation')
    for block in card.get('context_blocks', []):
        if block.get('citation') and block['citation'] not in refs:
            raise ValueError('Unknown context citation')
    if card.get('context_blocks') and card['context'] != '\n\n'.join(
        block['text'] for block in card['context_blocks']
    ):
        raise ValueError('Context paragraphs and search text differ')


def validate_record(card, path, criteria):
    identifier = card.get('id', '')
    if not re.fullmatch(r'TCS-\d{4,}', identifier) or path.stem != identifier:
        raise ValueError(f'{path.name}: card ID must match its filename')
    for field in ['title', 'area', 'formal', 'context', 'why', 'references',
                  'criterion', 'evidence', 'status', 'importance']:
        if not card.get(field):
            raise ValueError(f'{identifier}: missing {field}')
    if card['area'] not in BY_KEY or card['criterion'] not in criteria:
        raise ValueError(f'{identifier}: unknown category or selection criterion')
    if card['evidence'] not in {'reviewed', 'source', 'index'}:
        raise ValueError(f'{identifier}: invalid evidence level')
    if card['status'] not in {'open', 'source_open', 'uncertain', 'resolved', 'excluded'}:
        raise ValueError(f'{identifier}: invalid status')
    if not eligible_candidate(card) and not retained_historical_card(card):
        raise ValueError(f'{identifier}: archive this inactive card with scripts/archive_cards.py')
    importance = card['importance']
    if importance.get('method') == 'editorial':
        validate_importance(importance)
    elif (importance.get('method') != 'unassessed' or importance.get('score') != 50
          or not importance.get('reason', '').strip()):
        raise ValueError(f'{identifier}: invalid saved importance assessment')
    refs = {ref['id'] for ref in card['references']}
    if len(refs) != len(card['references']):
        raise ValueError(f'{identifier}: duplicate reference ID')
    if card['evidence'] == 'reviewed':
        validate_card(card, path, criteria)
    reviews = card.get('community_reviews', [])
    if not isinstance(reviews, list):
        raise ValueError(f'{identifier}: community reviews must be a list')
    seen_reviews = set()
    for review in reviews:
        if not isinstance(review, dict) or review.get('source') not in {'direct', 'github'}:
            raise ValueError(f'{identifier}: invalid community review source')
        pattern = r'[0-9a-fA-F]{8}(?:-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}' if review['source'] == 'direct' else r'[1-9]\d*'
        if not isinstance(review.get('id'), str) or not re.fullmatch(pattern, review['id']):
            raise ValueError(f'{identifier}: invalid community review ID')
        if (review.get('status') not in {'solved', 'reviewed', 'added'} or
                any(not isinstance(review.get(key), str) or not review[key].strip()
                    for key in ['original_text', 'response', 'original_problem_id', 'reviewed_on']) or
                not re.fullmatch(r'(?:TCS-\d{4,}|GH-[1-9]\d*)', review['original_problem_id'])):
            raise ValueError(f'{identifier}: incomplete community review')
        datetime.date.fromisoformat(review['reviewed_on'])
        key = (review['source'], review['id'])
        if key in seen_reviews:
            raise ValueError(f'{identifier}: duplicate community review')
        seen_reviews.add(key)
    summary = card.get('working_summary')
    if summary:
        sentences = summary.get('sentences', [])
        if len(sentences) != 5 or any(not isinstance(s, str) or not s.strip() for s in sentences):
            raise ValueError(f'{identifier}: expected five summary sentences')
        if not set(summary.get('source_refs', [])) <= refs:
            raise ValueError(f'{identifier}: unknown summary reference')
        datetime.date.fromisoformat(summary['written_on'])


def load_catalog():
    inactive = read_inactive()
    merged_ids = set()
    data = dict(meta=json.loads((DATA / 'metadata.json').read_text()),
                criteria=json.loads((DATA / 'criteria.json').read_text()), cards=[])
    for path in active_card_paths():
        card = reader_record(json.loads(path.read_text()), data['criteria'])
        validate_record(card, path, data['criteria'])
        for old_id in card.get('merged_from', []):
            if old_id not in inactive or old_id in merged_ids:
                raise ValueError(f'{old_id}: a merged ID must be archived and have one successor')
            merged_ids.add(old_id)
        data['cards'].append(card)
    if not data['cards']:
        raise ValueError('No canonical cards found in data/cards/')
    apply_related_problems(data['cards'], inactive)
    return data


def textbook_report(data):
    """Derive the source-question index from annotations saved on the cards."""
    entries = {}
    new_ids = set()
    annotated = set()
    for card in data['cards']:
        for note in card.get('textbook_notes', []):
            annotated.add(card['id'])
            key = note['key']
            ref = note['reference']
            entry = entries.setdefault(key, dict(entry_key=key.split(':', 1)[-1], card_ids=[],
                disposition='existing_card', kind=note['kind'], summary=note['summary'],
                source=ref['title'], year=ref['year'], locator=ref['locator'],
                url=ref['url'], pdf_url=ref['pdf_url']))
            entry['card_ids'].append(card['id'])
            if card.get('key') == key:
                entry['disposition'] = 'new_draft'
                new_ids.add(card['id'])
    report = sorted(entries.values(), key=lambda entry: entry['entry_key'])
    for entry in report:
        entry['card_ids'].sort()
    metadata = dict(source_entries=len(report), new_cards=len(new_ids),
        existing_cards=len({i for e in report if e['disposition'] == 'existing_card' for i in e['card_ids']}),
        annotated_cards=len(annotated), sources=len({e['url'] for e in report}),
        kinds=dict(collections.Counter(e['kind'] for e in report)))
    data['meta']['textbook_questions'] = metadata
    return dict(meta=metadata, entries=report)


def update_metadata(data, now):
    levels = collections.Counter(card['evidence'] for card in data['cards'])
    completed = sum(
        card['evidence'] == 'reviewed' or card.get('review_outcome', {}).get('complete', False)
        for card in data['cards']
    )
    data['meta'].update(
        total=len(data['cards']), cutoff=BENCHMARK_CUTOFF.isoformat(), added=sum(card['is_new'] for card in data['cards']),
        evidence_counts=dict(levels), updated_at=now,
        completed_reviews=completed, remaining_reviews=len(data['cards']) - completed,
    )
    version_content = dict(cutoff=data['meta']['cutoff'], cards=data['cards'], areas=data['areas'], taxonomy=data['meta']['taxonomy'],
                           benchmarks=data['meta']['benchmarks'], methodology=data['meta']['methodology'])
    version_content['green_subsets'] = data['meta']['green_subsets']
    version_content['shared_definitions'] = data.get('shared_definitions')
    data['meta']['version'] = hashlib.sha256(jsdump(version_content).encode()).hexdigest()[:20]


def publish(site=SITE, *, editorial=False):
    with (BASE / '.publish.lock').open('a') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        return _publish(site, editorial)


def _publish(site, editorial):
    site = Path(site)
    if site.resolve() == WEB.resolve():
        raise ValueError('web/ contains source assets; publish into build/ or another output directory')
    data = load_catalog()
    previous_path = site / 'catalog.json'
    previous = json.loads(previous_path.read_text()) if previous_path.exists() else {'meta': {}, 'cards': []}
    if not editorial and previous['meta'].get('scope') != 'TCS500':
        previous = {'meta': {}, 'cards': []}
    previous_version = previous['meta'].get('version', '')
    previous_cards = {card['id']: jsdump(card) for card in previous['cards']}
    apply_taxonomy(data)
    apply_final_selection(data)
    apply_importance(data)
    attach_shared_definitions(data)
    attach_solution_assessments(data)
    now = datetime.datetime.now(datetime.timezone.utc).isoformat(timespec='seconds')
    if editorial:
        report = textbook_report(data)
        data['cards'] = [public_card(card) for card in data['cards']]
        data['meta'].pop('community_public', None)
        data['meta']['methodology'] = [p.replace(' Personal notes and saved cards are stored locally in your browser.', '') for p in data['meta']['methodology']]

        data['meta']['working_summary_count'] = sum(bool(c.get('working_summary')) for c in data['cards'])
        update_metadata(data, now)
    else:
        historical = json.loads((DATA / 'historical_solutions.json').read_text())
        data = benchmark(data, now, historical)
    changed = [c['id'] for c in data['cards'] if previous_cards.get(c['id']) != jsdump(c)]
    if not editorial and previous_version == data['meta']['version']:
        data['meta']['updated_at'] = previous['meta']['updated_at']
    site.mkdir(parents=True, exist_ok=True)
    # A complete build works offline and needs no previously generated files.
    for name in WEB_ASSETS:
        atomic(site / name, (WEB / name).read_text())
    homepage = Template((WEB / 'index.html').read_text())
    atomic(site / 'index.html', homepage.substitute(cutoff=BENCHMARK_CUTOFF.isoformat(), cutoff_label=CUTOFF_LABEL))
    shutil.copytree(WEB / 'vendor', site / 'vendor', dirs_exist_ok=True)
    if editorial:
        write_catalog_exports(site, data, report)
    else:
        write_benchmark(site, data, historical)
        for name in RETIRED_EXPORTS:
            (site / name).unlink(missing_ok=True)
    for name in ['updates.json', 'scope-excluded.json', 'README.md', 'community.js', 'votes.js', 'selection.js', 'benchmark-selection.md']:
        (site / name).unlink(missing_ok=True)
    payload = write_live_updates(site, data, changed, previous_version, previous_cards.keys())
    print(jsdump(dict(published=changed if len(changed) < 50 else f'{len(changed)} records',
        total=len(data['cards']),
        version=data['meta']['version'])))
    return payload


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path)
    parser.add_argument('--editorial', action='store_true', help='Build local editorial audit exports')
    args = parser.parse_args()
    publish(args.output or (BASE / 'build-editorial' if args.editorial else SITE), editorial=args.editorial)
