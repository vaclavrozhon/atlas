"""Publish common terminology with every export that contains references to it."""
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


def write_glossary(site, glossary, atomic, jsdump):
    atomic(site / 'definitions.json', json.dumps(glossary, ensure_ascii=False, indent=2))
    atomic(site / 'definitions-data.js', 'window.ATLAS_DEFINITIONS_DATA=' +
           jsdump(glossary).replace('</', '<\\/') + ';\n')


def write_shared_exports(site, data, atomic, jsdump):
    glossary = data['shared_definitions']
    write_glossary(site, glossary, atomic, jsdump)
    by_color = {'green': [], 'yellow': []}
    for card in data['cards']:
        selection = card['selection']
        if selection['color'] in by_color:
            by_color[selection['color']].append(dict(card, effective_selection=selection))
    for color, cards in by_color.items():
        atomic(site / f'selected-{color}.json', json.dumps(dict(
            meta=data['meta'], shared_definitions=glossary, cards=cards), ensure_ascii=False, indent=2))
    write_green_subsets(site, data, by_color['green'], atomic)
