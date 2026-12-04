"""Published pilots distinguish the original question, its variant and smaller results."""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'scripts'))
from lean_targets import MANIFEST, attach_targets, statement_hash


def check_pilot_links(release):
    expected = {
        'TCS-0557': ('TCS500.ThreeSum.RAM.Statement', 'TCS500.ThreeSum.ChargedStream.Statement',
                     'TCS500.ThreeSum.Adopted.chargedThreeListSolution'),
        'TCS-6593': ('TCS500.SAT.RawETH', 'TCS500.SAT.AlignedETH', 'TCS500.SAT.refuteAlignedETH'),
        'TCS-6595': ('TCS500.SAT.RawSETH', 'TCS500.SAT.AlignedSETH', 'TCS500.SAT.refuteAlignedSETH'),
    }
    cards = {key: dict(id=key, formal='question', definitions='model', answer_criterion='answer')
             for key in [*expected, 'TCS-0913']}
    # Use an isolated statement hash so future editorial changes do not affect this regression.
    subset = dict(revision=release['revision'], targets={
        key: dict(release['targets'][key], statement_sha256=statement_hash(card, {}))
        for key, card in cards.items()
    })
    attach_targets(cards.values(), {'entries': []}, subset)
    for key, (original, adapted, proof) in expected.items():
        primary = cards[key]['lean']
        variants = [primary, *primary['alternatives']]
        assert len(variants) == 2
        by_role = {version['role']: version for version in variants}
        assert by_role['original']['declaration'] == original and 'proof' not in by_role['original']
        assert by_role['adapted']['declaration'] == adapted and by_role['adapted']['proof']['declaration'] == proof
        assert primary['declaration'] == (original if key == 'TCS-0557' else adapted)
    starling = cards['TCS-0913']['lean']
    assert 'proof' not in starling
    assert [result['declaration'] for result in starling['results']] == [
        'AtlasA.Starling.convertible_iff_common_reduct', 'AtlasA.Starling.Davis.hard_pairs']
    for card in cards.values():
        card['formal'] = 'revised question'
    attach_targets(cards.values(), {'entries': []}, subset)
    assert all('lean' not in card for card in cards.values())


def test_pilot_links():
    check_pilot_links(json.loads(MANIFEST.read_text()))


if __name__ == '__main__':
    test_pilot_links()
