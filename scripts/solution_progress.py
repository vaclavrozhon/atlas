"""Publish the observed TCS500 timeline and the status counts for each research area."""
from collections import Counter, defaultdict
from datetime import date
from html import escape
import json
from string import Template
from urllib.parse import urlencode

from paths import WEB


STATUSES = (
    (True, 'solved', 'Public solution likely'),
    (False, 'open', 'Likely open'),
    (None, 'uncertain', 'Uncertain'),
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


def progress_page(catalog):
    cards = catalog['cards']
    total = len(cards)
    start = catalog['meta']['cutoff']
    reviewed = max(card['solution_assessment']['reviewed_on'] for card in cards)
    by_area = defaultdict(Counter)
    overall, events = Counter(), Counter()
    for card in cards:
        assessment = card['solution_assessment']
        status = assessment['solved']
        overall[status] += 1
        by_area[card['area']][status] += 1
        if status is True:
            events[assessment['public_date']] += 1

    # The Substack's raw series counts an event on its first public day, including same-day ties.
    cumulative = sum(count for day, count in events.items() if day <= start)
    points = [[start, cumulative]]
    for day, count in sorted(events.items()):
        if day > start:
            cumulative += count
            points.append([day, cumulative])
    if points[-1][0] < reviewed:
        points.append([reviewed, cumulative])

    bars = [area_bar('All areas', overall)]
    for area in sorted(catalog['areas'], key=lambda area: area['label'].casefold()):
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
    )
