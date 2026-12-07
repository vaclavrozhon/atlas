"""Build reader records from publishable fields. Editorial inputs stay in the source tree."""
import re
from urllib.parse import urlsplit


def keep(record, names):
    return {key: record[key] for key in names.split() if key in record}


def public_url(url):
    parts = urlsplit(url or '')
    host = (parts.hostname or '').lower()
    if host in {'chatgpt.com', 'chat.openai.com'} and parts.path.startswith(('/c/', '/share/', '/g/')):
        return False
    return not (host in {'github.com', 'api.github.com'} and
                re.search(r'/vaclavrozhon/atlas/(?:issues|discussions|pull)(?:/|$)', parts.path, re.I))


def references(items):
    result = []
    for ref in items:
        if not isinstance(ref, dict) or not public_url(ref.get('url')):
            continue
        item = keep(ref, 'id title authors year url pdf_url locator license')
        if 'locator' in item:
            item['locator'] = public_wording(item['locator'])
        result.append(item)
    return result


# Some early cards describe who picked a convention inside the mathematical prose.
# Preserve the convention and its quantifiers. A protocol's user/owner is a mathematical role.
EDITOR = re.compile(r"\b(?:user[- ](?:approved|authorized|requested|selected|confirmed|retained|explicitly)|"
                    r"(?:the )?(?:owner|user)(?:['’]s)? (?:explicit|deliberate|request|instruction|decision|approval|choice|"
                    r"scope|selected|selects|chose|approved|authorized|retains|has specialized|confirme)|"
                    r"(?:by the user|user confirmation)|(?:community|reader|editorial) feedback|"
                    r"GitHub (?:issue|proposal)|(?:up|down)vot(?:e|ed)|(?:the|our) conversation)\b", re.I)
CHOICE = re.compile(r"\b(?:On \d{1,2} [A-Za-z]+\s*20\d\d,? )?(?:the )?(?:user|owner) "
                    r"(?:explicitly |deliberately )?(?:selected|selects|chose|retains|approved|approves|"
                    r"consolidated|restored|has specialized|authorized replacing)\b", re.I)


def public_wording(text):
    if not isinstance(text, str):
        return text
    text = re.sub(r"(?:With the user['’]s (?:approval|authorization)|At the owner['’]s request),\s*", '', text, flags=re.I)
    text = re.sub(r",? (?:as |explicitly )?(?:selected|approved|chosen|specified|requested|confirmed) by the user(?: on \d{1,2} [A-Za-z]+\s*20\d\d)?", '', text, flags=re.I)
    text = re.sub(r"\b(?:the )?(?:user|owner)['’]s (?:later binary-target instruction|numerical-target rule|follow-up choice|explicit specification)", 'the benchmark convention', text, flags=re.I)
    text = re.sub(r"\bthe user['’]s (?=selected |least-demanding |four-parameter)", 'the ', text, flags=re.I)
    text = re.sub(r"\b(?:user|owner)-(?:approved|selected|authorized|retained|requested|confirmed)\s+", '', text, flags=re.I)
    text = re.sub(r"\bThe user explicitly removed\b", 'The formulation omits', text)
    text = re.sub(r" with user approval(?: on \d{1,2} [A-Za-z]+ 20\d\d)?| explicitly by the user", '', text, flags=re.I)
    text = re.sub(r"; the user explicitly requested it for the green selection[^.]*", '', text, flags=re.I)
    text = re.sub(r"\bthe user instead selected\b", 'This formulation uses', text, flags=re.I)
    text = re.sub(r" with user authorization(?: on \d{1,2} [A-Za-z]+ 20\d\d)?", '', text, flags=re.I)
    text = text.replace('the user policy allowing problems', 'the benchmark rule allowing problems').replace('exact user-specified target', 'exact target')
    text = CHOICE.sub(lambda m: 'The formulation uses' if m[0][0].isupper() else 'the formulation uses', text)
    text = text.replace('The formulation uses specializing', 'The formulation specializes').replace('The formulation uses to keep', 'The formulation retains')
    return re.sub(r'(^|[.!?]\s+)this card\b', r'\1This card', text)


def public_card(raw):
    card = keep(raw, 'id title title_cs area original_area criterion criterion_label year is_new evidence status '
                     'selection_group selection_target importance_rank importance_count question_type answer_parts '
                     'formal definitions answer_criterion why definition_refs related_problem_ids merged_from source_excerpt_complete')
    for field in ('formal', 'definitions', 'answer_criterion', 'why'):
        if field in card:
            card[field] = public_wording(card[field])
    card['selection'] = keep(raw['selection'], 'color area')
    card['category_assignment'] = keep(raw['category_assignment'], 'method')
    card['importance'] = keep(raw['importance'], 'score method reason assessed_on')
    card['importance']['reason'] = public_wording(card['importance']['reason'])
    if 'benchmark_focus' in raw:
        card['benchmark_focus'] = keep(raw['benchmark_focus'], 'position topic reason reviewed_on')
    if 'benchmark_eligibility' in raw:
        card['benchmark_eligibility'] = keep(raw['benchmark_eligibility'], 'cutoff open_at_cutoff open_as_of open_source_url resolution_first_public_on source_url reason')
    if 'statement_review' in raw:
        card['statement_review'] = keep(raw['statement_review'], 'status remaining_issue reviewed_on')
    if raw.get('definition_revision', {}).get('remaining_issue'):
        card['definition_revision'] = keep(raw['definition_revision'], 'remaining_issue')
    if 'legacy' in raw:
        card['legacy'] = keep(raw['legacy'], 'statement_form excerpt_truncated')
    if raw.get('review_outcome', {}).get('duplicate_of'):
        card['review_outcome'] = keep(raw['review_outcome'], 'duplicate_of')
    card['references'] = references(raw['references'])
    removed_refs = {r['id'] for r in raw['references']} - {r['id'] for r in card['references']}
    card['related'] = references(raw.get('related', []))
    card['context'] = public_wording(raw.get('context', ''))
    if raw.get('context_blocks'):
        blocks = [dict(keep(b, 'text citation'), text=public_wording(b['text'])) for b in raw['context_blocks']
                  if b.get('citation') not in removed_refs]
        card['context_blocks'] = blocks
        card['context'] = '\n\n'.join(b['text'] for b in blocks)
    if raw.get('context_excerpt') and raw['context_excerpt'].get('citation') not in removed_refs:
        card['context_excerpt'] = keep(raw['context_excerpt'], 'text caption citation')
    source = raw.get('source_formulation', {})
    if source.get('text') and source.get('citation') not in removed_refs and not any(EDITOR.search(source.get(k, '')) for k in ('text','caption')):
        card['source_formulation'] = keep(source, 'text caption citation')
    note = raw.get('status_note', '')
    card['status_note'] = '' if EDITOR.search(note) else public_wording(note)
    card['progress'] = [dict(keep(p, 'date text citation'), text=public_wording(p['text'])) for p in raw['progress']
                        if p.get('citation') not in removed_refs and not EDITOR.search(p['text'])]
    if 'working_summary' in raw:
        s = raw['working_summary']
        summary = keep(s, 'written_on')
        summary['sentences'] = [public_wording(t) for t in s['sentences']]
        summary['source_refs'] = [r for r in s['source_refs'] if r not in removed_refs]
        if s.get('extra_sources'):
            summary['extra_sources'] = references(s['extra_sources'])
        card['working_summary'] = summary
    if 'textbook_notes' in raw:
        card['textbook_notes'] = [dict(keep(n, 'key kind summary'), reference=references([n['reference']])[0])
                                  for n in raw['textbook_notes'] if public_url(n['reference']['url'])]
    if 'problem_origin' in raw:
        origin = raw['problem_origin']
        card['problem_origin'] = dict(keep(origin, 'year end_year precision note reviewed_on'), references=references(origin.get('references', [])))
    if 'solution_assessment' in raw:
        a = raw['solution_assessment']
        assessment = keep(a, 'solved probability_solved reviewed_on reason area_at_review public_date date_basis date_source solution_url')
        if a['solved'] is False and a['probability_solved'] == .05:
            assessment['probability_solved'] = None
            assessment['probability_solved_upper_bound'] = .05
        assessment['reason'] = public_wording(a['reason'])
        assessment['sources'] = references(a['sources'])
        if a.get('lean_proof'):
            assessment['lean_proof'] = keep(a['lean_proof'], 'url date note date_source')
        if a.get('attribution'):
            assessment['attribution'] = keep(a['attribution'], 'group credit basis source_url')
        card['solution_assessment'] = assessment
    return card
