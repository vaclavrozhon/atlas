"""Publish the observed TCS500 timeline and the status counts for each research area."""
from collections import Counter, defaultdict
from datetime import date
from html import escape
import json
from string import Template
from urllib.parse import urlencode

from paths import WEB


def percentage(count, total):
    return f'{100 * count / total:.1f}'.removesuffix('.0') + '%'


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

    def row(label, counts):
        area_total = sum(counts.values())
        cells = ''.join(f'<td>{counts[key]} <small>({percentage(counts[key], area_total)})</small></td>'
                        for key in (True, False, None))
        return f'<tr><th scope="row">{label}</th><td>{area_total}</td>{cells}</tr>'

    area_rows = []
    for area in sorted(catalog['areas'], key=lambda area: area['label'].casefold()):
        query = escape(urlencode({'area': area['area']}), quote=True)
        link = f'<a href="index.html?{query}">{escape(area["label"])}</a>'
        area_rows.append(row(link, by_area[area['area']]))
    day = date.fromisoformat(reviewed)
    template = Template((WEB / 'progress.html').read_text())
    return template.substitute(
        solved=overall[True], total=total, share=percentage(overall[True], total),
        reviewed=reviewed, review_label=f'{day:%B} {day.day}, {day.year}',
        timeline=json.dumps(dict(total=total, points=points), separators=(',', ':')),
        overall_row=row('All areas', overall), area_rows='\n'.join(area_rows),
    )
