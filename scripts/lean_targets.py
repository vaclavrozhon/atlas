"""Link benchmark statements to a checked, immutable release of the Lean project."""
import argparse
import hashlib
import json
import re
import subprocess
from pathlib import Path

from paths import DATA

PROJECT = 'https://github.com/vaclavrozhon/atlas'
MANIFEST = DATA / 'lean_release.json'


def sat_variants(raw, adapted, proof):
    return {
        'original': ('SAT/BenchmarkSAT.lean', f'TCS500.SAT.{raw}',
                     'The exponent counts variables that occur. Repeated clauses contribute to the input length, and the machine must reject malformed encodings in polynomial time.'),
        'adapted': ('SAT/AlignedSAT.lean', f'TCS500.SAT.{adapted}',
                    'The published proof uses a finite-stack machine on well-formed formulas with distinct clauses. Its time bound uses the declared number of variables.'),
        'proof': ('SAT/PublishedAnswers.lean', f'TCS500.SAT.{proof}', 'Proof of the negative answer'),
    }


PILOT_VARIANTS = {
    'TCS-0557': {
        'original': ('ThreeSum/Card.lean', 'TCS500.ThreeSum.RAM.Statement',
                     'The benchmark fixes the word width and asks for a Las Vegas algorithm on three lists.'),
        'adapted': ('ThreeSum/ChargedStream.lean', 'TCS500.ThreeSum.ChargedStream.Statement',
                    'The deterministic algorithm uses a fixed multiple of the benchmark word width. The proof counts both the operations that encode the three lists and the instructions run by the published one-list solver.'),
        'proof': ('ThreeSum/AdoptedProof.lean', 'TCS500.ThreeSum.Adopted.chargedThreeListSolution',
                  'Proof of the positive answer'),
    },
    'TCS-6593': sat_variants('RawETH', 'AlignedETH', 'refuteAlignedETH'),
    'TCS-6595': sat_variants('RawSETH', 'AlignedSETH', 'refuteAlignedSETH'),
}

RELATED_RESULTS = {
    'TCS-0913': [
        ('Atlas500/GroupA/Starling.lean', 'AtlasA.Starling.convertible_iff_common_reduct',
         'Two terms are convertible exactly when they have a common forward reduct.'),
        ('Starling/Davis.lean', 'AtlasA.Starling.Davis.hard_pairs',
         'For every k, there are convertible terms with 2k + 9 and 2k + 10 leaves whose common reducts all have at least 3k + 10 leaves.'),
    ],
}


def statement_hash(card, glossary):
    # Cite new evidence freely. Changes to the problem, its acceptance criteria,
    # or a referenced definition require a fresh comparison with the Lean target.
    terms = [(key, glossary[key]) for key in sorted(card.get('definition_refs', []))]
    inputs = [card['formal'], card['definitions'], card['answer_criterion'], terms]
    text = json.dumps(inputs, ensure_ascii=False, separators=(',', ':'))
    return hashlib.sha256(text.encode()).hexdigest()


def glossary_text(shared):
    return {entry['id']: entry['text'] for entry in shared['entries']}


def attach_targets(cards, shared, release):
    revision = release['revision']
    if not re.fullmatch('[0-9a-f]{40}', revision):
        raise ValueError('The Lean release needs an immutable Git revision')
    glossary = glossary_text(shared)

    def public_target(target):
        fields = {key: target[key] for key in ('declaration', 'status', 'note', 'role', 'label', 'semantic_review', 'prove2me_url') if key in target}
        fields['url'] = f"{PROJECT}/blob/{revision}/{target['module']}#L{target['line']}"
        if 'proof' in target:
            fields['proof'] = public_target(target['proof'])
        if 'results' in target:
            fields['results'] = [public_target(result) for result in target['results']]
        return fields

    for card in cards:
        card.pop('lean', None)
        match = release['targets'].get(card['id'])
        if match and match['statement_sha256'] == statement_hash(card, glossary):
            card['lean'] = public_target(match)
            if 'alternatives' in match:
                card['lean']['alternatives'] = [public_target(target) for target in match['alternatives']]
    return {'revision': revision, 'project_url': f'{PROJECT}/tree/{revision}',
            'download_url': f'{PROJECT}/archive/{revision}.zip'}


def read_git(repo, *args):
    return subprocess.check_output(['git', '-C', repo, *args], text=True)


def build_manifest(repo, ref):
    revision = read_git(repo, 'rev-parse', '--verify', ref + '^{commit}').strip()
    def source(path):
        return read_git(repo, 'show', f'{revision}:{path}')
    snapshot = json.loads(source('cards.json'))
    glossary = glossary_text(snapshot['shared_definitions'])
    rows = json.loads(source('Atlas500/review.json'))
    audit_path = 'Atlas500/semantic-review.json'
    notes = (json.loads(source(audit_path))['cards']
             if read_git(repo, 'ls-tree', '--name-only', revision, audit_path).strip() else None)
    cards = snapshot['cards']
    if len(rows) != 500 or len({c['id'] for c in cards}) != 500 or [r['id'] for r in rows] != [c['id'] for c in cards]:
        raise ValueError('The Lean review and the published 500-card selection must have the same ordered IDs')
    hosted = {}
    directory = 'Atlas500/PROVE2ME.md'
    if read_git(repo, 'ls-tree', '--name-only', revision, directory).strip():
        page_id = r'[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}'
        links = re.findall(r'\(https://vaclavrozhon\.github\.io/atlas/#(TCS-\d+)\) \| '
                           rf'\[(?:Theorem|Answer criterion)\]\((https://prove2\.me/theorems/{page_id})\)', source(directory))
        hosted = dict(links)
        if (len(links) != len(cards) or set(hosted) != {c['id'] for c in cards}
                or len(set(hosted.values())) != len(cards)):
            raise ValueError('The Prove2Me index must link each selected card to one distinct public page')
    targets = {}
    sources = {}

    def location(module, declaration, line=None):
        if module not in sources:
            sources[module] = source(module).splitlines()
        lines = sources[module]
        namespace, _, name = declaration.rpartition('.')
        pattern = re.compile(r'\b(?:def|theorem|abbrev|structure)\s+' + re.escape(name) + r'(?=\s|:|\()')
        if line is None:
            # The named supplementary targets use explicit namespace declarations.
            start = f'namespace {namespace}'
            end = f'end {namespace}'
            active = False
            matches = []
            for i, text in enumerate(lines, 1):
                if text.strip() == start:
                    active = True
                elif text.strip() == end:
                    active = False
                elif active and pattern.match(text.lstrip()):
                    matches.append(i)
            if len(matches) != 1:
                raise ValueError(f'Expected one declaration of {declaration} in {module} at {revision}')
            line = matches[0]
        if not 1 <= line <= len(lines) or not pattern.search(lines[line - 1]):
            raise ValueError(f'Invalid Lean source location for {declaration} in {module} at {revision}')
        return {'module': module, 'line': line, 'declaration': declaration}

    for card, row in zip(cards, rows):
        if row['status'] == 'skipped':
            continue
        target = location(row['module'], row['declaration'], row['line'])
        target.update(status=row['status'], note=row['note'], statement_sha256=statement_hash(card, glossary))
        if hosted:
            target['prove2me_url'] = hosted[card['id']]
        if notes is not None:
            note = notes[card['id']]
            if note['statement_sha256'] != target['statement_sha256'] or note['declaration'] != row['declaration']:
                raise ValueError(f"The semantic review does not match {card['id']}")
            target['semantic_review'] = {key: note[key] for key in ('verdict', 'check', 'fix') if key in note}
        variants = PILOT_VARIANTS.get(card['id'])
        if variants:
            alternatives = []
            for role in ('original', 'adapted'):
                module, declaration, note = variants[role]
                variant = location(module, declaration)
                is_primary = variant['declaration'] == target['declaration'] and variant['module'] == target['module']
                if is_primary:
                    if variant['line'] != target['line']:
                        raise ValueError(f"Pilot index and source disagree for {declaration}")
                    variant = target
                else:
                    alternatives.append(variant)
                variant.update(role=role, note=note)
                if role == 'adapted':
                    proof_module, proof_declaration, label = variants['proof']
                    variant['proof'] = dict(location(proof_module, proof_declaration), label=label)
            if len(alternatives) != 1:
                raise ValueError(f"The primary target for {card['id']} must match one reviewed variant")
            target['alternatives'] = alternatives
        if card['id'] in RELATED_RESULTS:
            target['results'] = [dict(location(module, declaration), label=label)
                                 for module, declaration, label in RELATED_RESULTS[card['id']]]
        targets[card['id']] = target
    return {'revision': revision, 'targets': targets}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('checkout', type=Path, help='Git checkout of the public Lean project')
    parser.add_argument('ref', help='Lean project commit or tag')
    args = parser.parse_args()
    release = build_manifest(args.checkout, args.ref)
    MANIFEST.write_text(json.dumps(release, ensure_ascii=False, indent=2) + '\n')
    print(f"Indexed {len(release['targets'])} targets at {release['revision']}")
