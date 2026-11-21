"""Publish common terminology with every export that contains references to it."""
import copy
import json
import re

from paths import DATA
from green_subsets import load_green_subsets, write_green_subsets


def attach_shared_definitions(data):
    glossary = json.loads((DATA / 'definitions.json').read_text())
    identifiers = [entry['id'] for entry in glossary['entries']]
    if len(identifiers) != len(set(identifiers)):
        raise ValueError('Duplicate shared definition ID')
    for card in data['cards']:
        refs = card.get('definition_refs', [])
        if not set(refs) <= set(identifiers):
            raise ValueError(f"{card['id']}: unknown shared definition")
        for field in ['formal', 'definitions', 'answer_criterion', 'context']:
            text = card.get(field, '')
            if isinstance(text, str):
                links = re.findall(r'\]\(definitions\.html#([a-z-]+)\)', text)
                if not set(links) <= set(identifiers):
                    raise ValueError(f"{card['id']}: broken definition link")
    data['meta']['green_subsets'] = load_green_subsets()
    data['shared_definitions'] = glossary
    data['meta']['definition_revision'] = json.loads((DATA / 'definition_revision.json').read_text())
    snapshot = json.loads((DATA / 'selection_snapshot.json').read_text())
    # The service snapshot has its own version. Apply its stable IDs to this
    # catalogue so an offline reader sees the same surviving human selections.
    options = {card['id']: card['selection']['area_options'] for card in data['cards']}
    snapshot['choices'] = [choice for choice in snapshot['choices']
                           if choice['area'] in options.get(choice['problem_id'], ())]
    snapshot['catalog_version'] = data['meta']['final_selection']['version']
    data['selection_snapshot'] = snapshot
    data['public_comments_snapshot'] = json.loads((DATA / 'public_comments_snapshot.json').read_text())


def write_shared_exports(site, data, atomic, jsdump):
    glossary = data['shared_definitions']
    atomic(site / 'definitions.json', json.dumps(glossary, ensure_ascii=False, indent=2))
    atomic(site / 'definitions-data.js', 'window.ATLAS_DEFINITIONS_DATA=' +
           jsdump(glossary).replace('</', '<\\/') + ';\n')
    # This is a dated human-selection snapshot, separate from ranked Top 500.
    snapshot = data['selection_snapshot']
    choices = {choice['problem_id']: choice for choice in snapshot['choices']}
    by_color = {'green': [], 'yellow': []}
    for card in data['cards']:
        choice = choices.get(card['id'], card.get('selection', {}))
        color = choice.get('color')
        if color not in by_color:
            continue
        selected = copy.deepcopy(card)
        selected['effective_selection'] = dict(color=color, area=choice['area'],
                                               revision=choice.get('revision', 0))
        by_color[color].append(selected)
    for color, cards in by_color.items():
        atomic(site / f'selected-{color}.json', json.dumps(dict(
            meta=data['meta'], selection_snapshot=snapshot,
            shared_definitions=glossary, cards=cards), ensure_ascii=False, indent=2))
    write_green_subsets(site, data, by_color['green'], atomic)
