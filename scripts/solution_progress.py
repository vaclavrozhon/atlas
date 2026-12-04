"""Publish TCS500 solution progress by date and research area."""
from collections import Counter, defaultdict
from datetime import date
from html import escape
import json
from string import Template
from urllib.parse import urlencode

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
        credit = escape(assessment['attribution']['credit'])
        source = escape(assessment['solution_url'], quote=True)
        links = (f'<a class="publication-source" href="{source}" aria-describedby="result-{identifier}" '
                 'target="_blank" rel="noopener noreferrer">Source</a>')
        if verified:
            links += ' ' + lean_source(proof, title)
        status = 'lean' if verified else 'likely'
        rows.append(
            f'<li><div><a class="publication-title" id="result-{identifier}" '
            f'href="index.html#{identifier}"><i class="status-{status}" aria-hidden="true"></i>{title}</a>'
            f'<p>{credit}</p></div><span class="publication-links">{links}</span></li>'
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


def progress_page(catalog):
    cards = catalog['cards']
    total = len(cards)
    start = catalog['meta']['cutoff']
    reviewed = max((card['solution_assessment']['reviewed_on'] for card in cards), default=start)
    by_area = defaultdict(Counter)
    overall = Counter()
    by_date = defaultdict(list)
    later_proofs = defaultdict(list)
    verified_by_date = Counter()
    for card in cards:
        assessment = card['solution_assessment']
        flag = assessment['solved']
        if flag is True:
            public_day = assessment['public_date']
            by_date[public_day].append(card)
            proof = assessment.get('lean_proof')
            status = 'lean' if proof else 'likely'
            if proof:
                proof_day = proof['date']
                verified_by_date[proof_day] += 1
                if proof_day != public_day:
                    later_proofs[proof_day].append(card)
        else:
            status = 'open' if flag is False else 'uncertain'
        overall[status] += 1
        by_area[card['area']][status] += 1

    # A later proof moves a problem into the verified share on its own date.
    days = sorted(by_date.keys() | verified_by_date.keys())
    end = max(reviewed, start, days[-1] if days else start)
    cumulative = sum(len(group) for day, group in by_date.items() if day <= start)
    verified = sum(n for day, n in verified_by_date.items() if day <= start)
    points = [[start, cumulative, verified]]
    for day in days:
        if day > start:
            cumulative += len(by_date.get(day, []))
            verified += verified_by_date[day]
            points.append([day, cumulative, verified])
    if points[-1][0] < end:
        points.append([end, cumulative, verified])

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
        lean=verified,
        reviewed=end, review_label=f'{day:%B} {day.day}, {day.year}',
        timeline=json.dumps(dict(total=total, points=points), separators=(',', ':')),
        timeline_legend=''.join(legend[:2]), status_legend=''.join(legend), area_bars='\n'.join(bars),
        publication_days='\n'.join(publication_day(d, by_date.get(d, []), later_proofs.get(d, []))
                                   for d in reversed(days))
                         or '<p>No public solutions have been recorded yet.</p>',
    )
