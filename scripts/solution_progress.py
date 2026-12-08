"""Publish TCS500 solution progress by date and research area."""
from collections import Counter, defaultdict
from datetime import date
from html import escape
import json
from statistics import linear_regression
from string import Template
from urllib.parse import urlencode

from logistic_fit import raw_logistic_fit
from paths import WEB


STATUSES = (
    ('lean', 'Lean-verified'),
    ('likely', 'Public solution likely'),
    ('uncertain', 'Uncertain'),
    ('open', 'Likely open'),
)


def percentage(count, total):
    return f'{100 * count / total:.1f}'.removesuffix('.0') + '%' if total else '0%'


def area_bar(name, counts, href=None):
    total = sum(counts.values())
    segments, values, descriptions = [], [], []
    for key, label in STATUSES:
        count = counts[key]
        value = f'{count} ({percentage(count, total)})'
        if count:
            segments.append(f'<span class="status-{key}" style="flex-grow:{count}"></span>')
        values.append(f'<div><dt>{label}</dt><dd>{value}</dd></div>')
        descriptions.append(f'{label} {value}')

    label = escape(name)
    link = f'<a href="{escape(href, quote=True)}">{label}</a>' if href else f'<strong>{label}</strong>'
    description = escape(f'{name}, {total} problems. ' + ' · '.join(descriptions), quote=True)
    return (f'<li class="area-row"><span class="area-name">{link}</span>'
            f'<details class="bar-details"><summary aria-label="{description}" title="{description}">'
            f'<span class="status-bar" aria-hidden="true">{"".join(segments)}</span></summary>'
            f'<dl class="bar-counts"><div><dt>Total</dt><dd>{total}</dd></div>{"".join(values)}</dl>'
            '</details></li>')


def lean_source(proof, title):
    url = escape(proof['url'], quote=True)
    return (f'<a class="lean-source" href="{url}" aria-label="Lean proof for {title}" '
            'target="_blank" rel="noopener noreferrer">Lean proof</a>')


def publication_day(iso_day, cards, later_proofs):
    day = date.fromisoformat(iso_day)
    label = f'{day:%B} {day.day}, {day.year}'
    counts = []
    if cards:
        counts.append('1 problem' if len(cards) == 1 else f'{len(cards)} problems')
    if later_proofs:
        counts.append('1 Lean proof' if len(later_proofs) == 1 else f'{len(later_proofs)} Lean proofs')
    rows = []
    for card in cards:
        assessment = card['solution_assessment']
        proof = assessment.get('lean_proof')
        verified = proof and proof['date'] == iso_day
        identifier = escape(card['id'], quote=True)
        title = escape(card['title'])
        credit = assessment.get('attribution', {}).get('credit')
        byline = f'<p>{escape(credit)}</p>' if credit else ''
        source = escape(assessment['solution_url'], quote=True)
        links = (f'<a class="publication-source" href="{source}" aria-describedby="result-{identifier}" '
                 'target="_blank" rel="noopener noreferrer">Source</a>')
        if verified:
            links += ' ' + lean_source(proof, title)
        status = 'lean' if verified else 'likely'
        rows.append(
            f'<li><div><a class="publication-title" id="result-{identifier}" '
            f'href="index.html#{identifier}"><i class="status-{status}" aria-hidden="true"></i>{title}</a>'
            f'{byline}</div><span class="publication-links">{links}</span></li>'
        )
    lists = '<ul class="public-solutions">' + ''.join(rows) + '</ul>' if rows else ''
    if later_proofs:
        proof_rows = []
        for card in later_proofs:
            title = escape(card['title'])
            identifier = escape(card['id'], quote=True)
            proof_rows.append(f'<li><a class="publication-title" href="index.html#{identifier}">'
                              f'<i class="status-lean" aria-hidden="true"></i>{title}</a>'
                              f'{lean_source(card["solution_assessment"]["lean_proof"], title)}</li>')
        lists += '<ul class="lean-publications" aria-label="Lean proofs">' + ''.join(proof_rows) + '</ul>'
    return (f'<section class="publication-day" id="published-{iso_day}" tabindex="-1">'
            f'<header><h2><time datetime="{iso_day}">{label}</time></h2><span>{" · ".join(counts)}</span></header>'
            f'<div>{lists}</div></section>')


def solution_timeline(counts, start, reviewed, total):
    cumulative = sum(count for day, count in counts.items() if day <= start)
    points = [[start, cumulative]]
    for day in sorted(counts):
        if day > start:
            cumulative += counts[day]
            points.append([day, cumulative])
    if reviewed > points[-1][0]:
        points.append([reviewed, cumulative])
    return dict(total=total, points=points)


def historical_linear_fits(points, reviewed):
    """Fit cumulative counts with equal weight for every calendar day in each window."""
    changes = {date.fromisoformat(day).toordinal(): count for day, count in points}
    fits = []
    for start, end in [('2023-01-01', '2026-01-01'), ('2026-09-01', reviewed)]:
        if start < points[0][0] or end > reviewed or start >= end:
            continue
        first = date.fromisoformat(start).toordinal()
        last = date.fromisoformat(end).toordinal()
        count = changes[max(day for day in changes if day <= first)]
        daily = []
        for day in range(first, last + 1):
            count = changes.get(day, count)
            daily.append(count)
        slope, intercept = linear_regression(range(len(daily)), daily)
        fits.append(dict(start=start, end=end, slope=slope, intercept=intercept))
    return fits


def historical_entry(problem):
    identifier = escape(problem['id'], quote=True)
    title = escape(problem['title'])
    day = date.fromisoformat(problem['public_date'])
    label = f'{day:%B} {day.day}, {day.year}'
    source = escape(problem['source'], quote=True)
    links = [f'<a href="{source}">Public solution</a>']
    if lean := problem.get('lean'):
        links.append(f'<a href="{escape(lean["url"], quote=True)}">Lean statement</a>')
    credit = escape(problem.get('credit', ''))
    statement = f'<p>{escape(problem["formal"])}</p>' if problem.get('formal') else ''
    result = f'<p>{escape(problem["result"])}</p>' if problem.get('result') else ''
    card_id = f'<span>{identifier}</span>' if identifier.startswith('TCS-') else ''
    return (f'<article class="publication-day historical-entry" id="{identifier}" tabindex="-1">'
            f'<header><time datetime="{day}">{label}</time>{card_id}</header>'
            f'<div><h2><a class="publication-title" href="#{identifier}">{title}</a></h2>{statement}{result}'
            f'<p>{" · ".join(filter(None, [credit, *links]))}</p></div></article>')


def progress_page(catalog, historical=None):
    cards = catalog['cards']
    total = len(cards)
    start = catalog['meta']['cutoff']
    start_day = date.fromisoformat(start)
    reviewed = max((card['solution_assessment']['reviewed_on'] for card in cards), default=start)
    by_area = defaultdict(Counter)
    overall = Counter()
    by_date = defaultdict(list)
    later_proofs = defaultdict(list)
    for card in cards:
        assessment = card['solution_assessment']
        flag = assessment['solved']
        if flag is True:
            public_day = assessment['public_date']
            by_date[public_day].append(card)
            proof = assessment.get('lean_proof')
            status = 'lean' if proof else 'likely'
            if proof and proof['date'] != public_day:
                later_proofs[proof['date']].append(card)
        else:
            status = 'open' if flag is False else 'uncertain'
        overall[status] += 1
        by_area[card['area']][status] += 1

    counts = Counter({day: len(group) for day, group in by_date.items()})
    timeline = solution_timeline(counts, start, reviewed, total)
    timeline['raw_fit'] = raw_logistic_fit(timeline['points'], total, reviewed)
    end, cumulative = timeline['points'][-1]
    extended = None
    if historical:
        additions = historical['problems']
        ids = [problem['id'] for problem in additions]
        if len(set(ids)) != len(ids) or set(ids) & {card['id'] for card in cards}:
            raise ValueError('Historical problems must have distinct IDs outside the benchmark')
        if any(not historical['start'] <= p['public_date'] < start for p in additions):
            raise ValueError('Historical solutions must be dated within the retrospective period')
        extended_counts = counts + Counter(problem['public_date'] for problem in additions)
        extended = solution_timeline(extended_counts, historical['start'], reviewed, total + len(additions))
        extended['linear_fits'] = historical_linear_fits(extended['points'], reviewed)
        extended['additional'] = additions

    bars = [area_bar('All areas', overall)]
    for area in catalog['areas']:
        href = 'index.html?' + urlencode({'area': area['area']})
        bars.append(area_bar(area['label'], by_area[area['area']], href))
    legend = [f'<li><span class="status-{key}" aria-hidden="true"></span>'
              f'<a href="index.html?status={key}">{label}</a></li>'
              for key, label in STATUSES]
    day = date.fromisoformat(end)
    template = Template((WEB / 'progress.html').read_text())
    return template.substitute(
        solved=cumulative, total=total, share=percentage(cumulative, total),
        reviewed=end, review_label=f'{day:%B} {day.day}, {day.year}',
        cutoff=start, cutoff_label=f'{start_day:%B} {start_day.day}, {start_day.year}',
        timeline=json.dumps(timeline, separators=(',', ':')),
        historical_timeline=json.dumps(extended, separators=(',', ':')).replace('<', '\\u003c'),
        historical_entries='\n'.join(historical_entry(p) for p in historical['problems']) if historical else '',
        status_legend=''.join(legend), area_bars='\n'.join(bars),
        publication_days='\n'.join(publication_day(d, by_date.get(d, []), later_proofs.get(d, []))
                                   for d in sorted(by_date.keys() | later_proofs.keys(), reverse=True))
                         or '<p>No public solutions have been recorded yet.</p>',
    )
