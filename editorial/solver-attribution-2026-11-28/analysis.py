"""Compare first public solutions in two TCS500 areas and a three-area extension."""
import argparse
import json
import math
import re
from collections import Counter
from itertools import combinations
from pathlib import Path
from urllib.parse import urlsplit
from urllib.request import urlopen

SNAPSHOT = "https://raw.githubusercontent.com/vaclavrozhon/atlas/e323427b4e75f78a1bcf7dea9087693221585b0f/catalog.json"
FOCUS = {"learning", "crypto"}
ADDITIONAL_AREA = "testing"
LAB, RESEARCHER = "ai_lab", "academic"


def tally(cards):
    counts = Counter()
    for card in cards:
        assessment = card["solution_assessment"]
        if assessment["solved"] is True:
            counts[assessment["attribution"]["group"]] += 1
        else:
            counts["uncertain" if assessment["solved"] is None else "open"] += 1
    return counts


def fisher_less(a, b, c, d):
    """One-sided Fisher exact p for a lower first-column share in the first row."""
    n, row, column = a + b + c + d, a + b, a + c
    ways = sum(math.comb(column, x) * math.comb(n - column, row - x)
               for x in range(max(0, row + column - n), a + 1))
    return ways / math.comb(n, row)


def work_id(url):
    parts = urlsplit(url)
    if parts.hostname in {"arxiv.org", "hexagonmath.org"}:
        paper = re.search(r"\d{4}\.\d{4,5}", parts.path)
        if paper:
            return parts.hostname, paper.group()
    if parts.hostname == "github.com" and parts.path.startswith("/openai/math/"):
        folder = re.search(r"/preprints/([^/]+)", parts.path)
        if folder:
            return parts.hostname, folder.group(1).lower()
    return parts.hostname, parts.path.rstrip("/")


def source_counts(cards):
    works = {LAB: set(), RESEARCHER: set()}
    for card in cards:
        assessment = card["solution_assessment"]
        if assessment["solved"] is True:
            works[assessment["attribution"]["group"]].add(work_id(assessment["solution_url"]))
    return works


def shares(label, counts):
    total = sum(counts.values())
    lab, researcher = counts[LAB], counts[RESEARCHER]
    solved = lab + researcher
    lab_share = f"{lab / solved:.1%}" if solved else "—"
    return f"| {label} | {total} | {solved} ({solved / total:.1%}) | {lab} | {researcher} | {lab_share} | {counts['uncertain']} |"


def plot_areas(areas, counts, path):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    from matplotlib.patches import Patch, Rectangle

    lab_color, researcher_color = "#216464", "#d08a4b"
    ink, muted, grid = "#1c3033", "#526365", "#e3e9e7"
    highlight, secondary = "#522b73", "#61516e"
    fig = plt.figure(figsize=(9.8, 12.5), facecolor="white")
    ax = fig.add_axes([.457, .055, .492, .801])
    # A blank row separates the two editorial area sizes.
    y = [i + int(a["count"] == 10) * 1.4 for i, a in enumerate(areas)]
    for a, pos in zip(areas, y):
        n = a["count"]
        area_counts = counts[a["area"]]
        lab = area_counts[LAB] * 100 / n
        researcher = area_counts[RESEARCHER] * 100 / n
        primary = a["id"] in FOCUS
        if primary or a["id"] == ADDITIONAL_AREA:
            # Span the labels as well as the bars. The two original fields have a
            # darker band and a solid left rule; the exploratory field is lighter.
            color = highlight if primary else secondary
            row = ax.get_yaxis_transform()
            ax.add_patch(Rectangle((-.83, pos - .46), 1.85, .92, transform=row,
                                   facecolor="#e5d6f3" if primary else "#f2edf6",
                                   edgecolor="none", clip_on=False, zorder=-2))
            if primary:
                ax.add_patch(Rectangle((-.83, pos - .46), .014, .92, transform=row,
                                       facecolor=highlight, edgecolor="none",
                                       clip_on=False, zorder=-1))
            solved = area_counts[LAB] + area_counts[RESEARCHER]
            ax.text(lab + researcher + 3, pos, f"{solved}/{n} solved · {area_counts[LAB]} lab-led",
                    va="center", color=color, weight="bold" if primary else "normal",
                    fontsize=10 if primary else 9)
        ax.barh(pos, lab, color=lab_color, height=.54, zorder=2)
        ax.barh(pos, researcher, left=lab, color=researcher_color, height=.54, zorder=2)
        if lab + researcher == 0:
            ax.text(1, pos, "0%", va="center", fontsize=8, color=muted)
    ax.set(yticks=y, yticklabels=[a["label"] for a in areas],
           ylim=(y[-1] + .65, -1.15), xlim=(0, 100))
    ax.set_xticks(range(0, 101, 20), [f"{n}%" for n in range(0, 101, 20)])
    ax.xaxis.tick_top()
    ax.tick_params(axis="both", length=0, pad=6, labelsize=9, labelcolor=muted)
    for label, area in zip(ax.get_yticklabels(), areas):
        if area["id"] in FOCUS:
            label.set(weight="bold", color=highlight, fontsize=10.2)
        elif area["id"] == ADDITIONAL_AREA:
            label.set(weight="bold", color=secondary)
        else:
            label.set(color=ink)
    ax.grid(axis="x", color=grid, linewidth=.7, zorder=0)
    for spine in ax.spines.values():
        spine.set_visible(False)
    for pos, text in [(-.96, "25 problems per area"), (y[10] - 1.26, "10 problems per area")]:
        ax.text(-.035, pos, text, transform=ax.get_yaxis_transform(),
                ha="right", va="center", fontsize=9, color=muted, weight="bold")
    fig.text(.055, .967, "Who published the first solution?", fontsize=23, color=ink, weight="bold")
    fig.text(.056, .937, "Share of problems in each TCS500 area  ·  November 28, 2026",
             fontsize=11, color=muted)
    fig.legend(handles=[Patch(color=lab_color, label="AI lab–led"),
                        Patch(color=researcher_color, label="Researcher-led")],
               loc="upper left", bbox_to_anchor=(.05, .923), frameon=False,
               ncols=2, handlelength=1.4, columnspacing=2.1, labelcolor=ink)
    fig.text(.055, .021, "Each problem counts once. Researchers may use AI. Only full public solutions above the 90% threshold count.",
             color=muted, fontsize=9)
    fig.savefig(path, dpi=165, facecolor="white", metadata={"Software": "Matplotlib"})
    plt.close(fig)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("catalog", nargs="?", type=Path, help="Use this release’s local catalog.json.")
    parser.add_argument("--plot", type=Path, help="Write a PNG of all 35 areas (requires Matplotlib).")
    args = parser.parse_args()
    if args.catalog:
        data = json.loads(args.catalog.read_text())
    else:
        with urlopen(SNAPSHOT, timeout=30) as response:
            data = json.load(response)
    if data["meta"]["version"] != "c35c9f664be501f997f8":
        raise ValueError("This dated analysis uses the November 28 snapshot.")
    areas, cards = data["areas"], data["cards"]
    by_area = {a["area"]: tally(c for c in cards if c["area"] == a["area"]) for a in areas}
    large = [ar["area"] for ar in areas if ar["count"] == 25]
    small = [ar["area"] for ar in areas if ar["count"] == 10]
    pairs = list(combinations(large, 2))
    triples = [(*pair, other) for pair in pairs for other in small]
    for ids, comparison_sets in [(FOCUS, pairs), (FOCUS | {ADDITIONAL_AREA}, triples)]:
        names = {ar["area"] for ar in areas if ar["id"] in ids}
        focus = [card for card in cards if card["area"] in names]
        others = [card for card in cards if card["area"] not in names]
        first, rest = tally(focus), tally(others)
        a, b = first[LAB], first[RESEARCHER]
        c, d = rest[LAB], rest[RESEARCHER]
        print(f"\n{' + '.join(sorted(names))} ({len(focus)} cards versus {len(others)})")
        print("First public solutions [focus lab, focus researcher, other lab, other researcher]:", [a, b, c, d])
        print("Lab share among solved cards, one-sided Fisher p:", fisher_less(a, b, c, d))
        print("Solution rate, one-sided Fisher p:", fisher_less(a+b, len(focus)-a-b, c+d, len(others)-c-d))
        f_works, r_works = source_counts(focus), source_counts(others)
        assert not set.union(*f_works.values()).intersection(set.union(*r_works.values()))
        assert not (f_works[LAB] & f_works[RESEARCHER] or r_works[LAB] & r_works[RESEARCHER])
        works_table = [len(group[key]) for group in (f_works, r_works) for key in (LAB, RESEARCHER)]
        print("Distinct cited works [focus lab, focus researcher, other lab, other researcher]:", works_table)
        print("Lab share among distinct works, one-sided Fisher p:", fisher_less(*works_table))
        extreme = sum(sum(by_area[name][LAB] for name in group) <= a for group in comparison_sets)
        print(f"Size-matched area sets with at most {a} lab firsts: {extreme}/{len(comparison_sets)}",
              f"(one-sided permutation p = {extreme/len(comparison_sets):.6f})")
    print()
    print("| Area | Cards | Solved (% of cards) | Lab | Researcher | Lab share of solves | Uncertain |")
    print("| --- | ---: | ---: | ---: | ---: | ---: | ---: |")
    for a in areas:
        print(shares(a["label"], by_area[a["area"]]))
    if args.plot:
        plot_areas(areas, by_area, args.plot)


if __name__ == "__main__":
    main()
