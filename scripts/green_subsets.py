"""Publish the dated, nested editorial selections within the green cohort."""
import json

from paths import DATA


def load_green_subsets():
    edition = json.loads((DATA / 'green_subsets.json').read_text())
    large = set(edition['large_categories'])
    extra = set(edition['top50_large_extra'])
    ordered = edition['area_ordered_ids']
    if len(ordered) != 35 or len(large) != 10 or len(extra) != 5 or not extra <= large <= set(ordered):
        raise ValueError('Invalid category distribution in the dated green edition')
    members = {}
    for size, quotas in edition['quotas'].items():
        ids = []
        for area, ranked in ordered.items():
            group = 'large' if area in large else 'small'
            quota = quotas[group] + int(size == '50' and area in extra)
            ids.extend(ranked[:quota])
        if len(ids) != len(set(ids)) or len(ids) != int(size):
            raise ValueError(f'Invalid top {size} selection')
        members[size] = ids
    if not set(members['50']) < set(members['100']) < set(members['200']):
        raise ValueError('Priority selections must be nested')
    return dict(edition=edition['edition'], parent_size=edition['parent_size'],
                selection_version=edition['selection_version'], parent_cohort_sha256=edition['parent_cohort_sha256'],
                criteria=edition['criteria'],
                member_ids=members)


def write_green_subsets(site, data, green_cards, atomic):
    edition = data['meta']['green_subsets']
    by_id = {c['id']: c for c in green_cards}
    for size, ids in edition['member_ids'].items():
        # Membership stays frozen even if a subsequent catalogue archives a card.
        # Each fresh export identifies exactly which members are still green.
        missing = [identifier for identifier in ids if identifier not in by_id]
        subset = {key: value for key, value in edition.items() if key != 'member_ids'}
        subset.update(size=int(size), member_ids=ids, missing_from_current_green=missing)
        payload = dict(subset=subset, shared_definitions=data['shared_definitions'],
                       cards=[by_id[identifier] for identifier in ids if identifier in by_id])
        atomic(site / f'selected-green-top{size}.json', json.dumps(payload, ensure_ascii=False, indent=2))
