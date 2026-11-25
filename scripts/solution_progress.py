"""Publish TCS500 solution progress by date and research area."""
from collections import Counter, defaultdict
from datetime import date
from html import escape
import json
from string import Template
from urllib.parse import urlencode

from paths import WEB


STATUSES = (
    (True, 'solved', 'Public solution likely'),
    (None, 'uncertain', 'Uncertain'),
    (False, 'open', 'Likely open'),
)


def percentage(count, total):
    return f'{100 * count / total:.1f}'.removesuffix('.0') + '%'


def area_bar(name, counts, href=None):
    total = sum(counts.values())
    segments, values, descriptions = [], [], []
    for flag, key, label in STATUSES:
        count = counts[flag]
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


def publication_day(iso_day, cards):
    day = date.fromisoformat(iso_day)
    label = f'{day:%B} {day.day}, {day.year}'
    count = '1 problem' if len(cards) == 1 else f'{len(cards)} problems'
    rows = []
    for card in cards:
        assessment = card['solution_assessment']
        identifier = escape(card['id'], quote=True)
        title = escape(card['title'])
        credit = escape(assessment['attribution']['credit'])
        source = escape(assessment['solution_url'], quote=True)
        rows.append(
            f'<li><div><a class="publication-title" id="result-{identifier}" '
            f'href="index.html#{identifier}">{title}</a><p>{credit}</p></div>'
            f'<a class="publication-source" href="{source}" aria-describedby="result-{identifier}" '
            'target="_blank" rel="noopener noreferrer">Source</a></li>'
        )
    return (f'<section class="publication-day" id="published-{iso_day}" tabindex="-1">'
            f'<header><h2><time datetime="{iso_day}">{label}</time></h2><span>{count}</span></header>'
            f'<ul>{"".join(rows)}</ul></section>')


def progress_page(catalog):
    cards = catalog['cards']
    total = len(cards)
    start = catalog['meta']['cutoff']
    reviewed = max(card['solution_assessment']['reviewed_on'] for card in cards)
    by_area = defaultdict(Counter)
    overall = Counter()
    by_date = defaultdict(list)
    for card in cards:
        assessment = card['solution_assessment']
        status = assessment['solved']
        overall[status] += 1
        by_area[card['area']][status] += 1
        if status is True:
            by_date[assessment['public_date']].append(card)

    # The Substack's raw series counts an event on its first public day, including same-day ties.
    days = sorted(by_date)
    cumulative = sum(len(by_date[day]) for day in days if day <= start)
    points = [[start, cumulative]]
    for day in days:
        if day > start:
            cumulative += len(by_date[day])
            points.append([day, cumulative])
    if points[-1][0] < reviewed:
        points.append([reviewed, cumulative])

    bars = [area_bar('All areas', overall)]
    for area in catalog['areas']:
        href = 'index.html?' + urlencode({'area': area['area']})
        bars.append(area_bar(area['label'], by_area[area['area']], href))
    legend = ''.join(f'<li><span class="status-{key}" aria-hidden="true"></span>{label}</li>'
                     for _, key, label in STATUSES)
    day = date.fromisoformat(reviewed)
    template = Template((WEB / 'progress.html').read_text())
    return template.substitute(
        solved=overall[True], total=total, share=percentage(overall[True], total),
        reviewed=reviewed, review_label=f'{day:%B} {day.day}, {day.year}',
        timeline=json.dumps(dict(total=total, points=points), separators=(',', ':')),
        status_legend=legend, area_bars='\n'.join(bars),
        publication_days='\n'.join(publication_day(d, by_date[d]) for d in reversed(days))
                         or '<p>No public solutions have been recorded yet.</p>',
    )
