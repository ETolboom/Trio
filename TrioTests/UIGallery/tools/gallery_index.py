#!/usr/bin/env python3
"""Write TrioTests/UIGallery/index.html from the gallery registry.

The registry (`GalleryRegistry.swift`) is the single source of truth for the
candidates; the snapshots are `<candidate-id>.<light|dark>.png` next to this
page. This script renders one section per candidate - id, tier, sources, what it
is, the API sketch, what stays kit-specific, the port-manifest rows with
file:line evidence, the light and dark PNG side by side, and the recorded
verdict - plus a summary table at the top. The verdicts are read through
`tools/verdicts.py`, so the page, the inventory and the Phase 2 component list
cannot disagree.

    python3 TrioTests/UIGallery/tools/gallery_index.py           # write
    python3 TrioTests/UIGallery/tools/gallery_index.py --print   # stdout
    python3 TrioTests/UIGallery/tools/gallery_index.py --check   # verify

The page is standalone: no fonts, scripts or images are fetched. Every image is
a relative reference into `__Snapshots__/`, so the page opens from disk or from
a static server with no network access at all. Nothing here reads the clock, so
two runs produce the same bytes.

`--check` exits non-zero when the page is stale, a candidate has no section, a
candidate is missing a light or dark PNG, or the page contains an external URL.
"""

from __future__ import annotations

import argparse
import html
import sys
from pathlib import Path

# Importing the sibling module must not leave a __pycache__ in the repo.
sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))

from port_manifest import (  # noqa: E402
    DEFAULT_REGISTRY,
    ManifestError,
    manifest_rows,
    parse_registry,
)
from verdicts import VerdictError, expanded_names, validate  # noqa: E402

DEFAULT_ROOT = Path(__file__).resolve().parents[3]
DEFAULT_INDEX = Path("TrioTests/UIGallery/index.html")
SNAPSHOTS = "__Snapshots__"

STYLE = """
:root { color-scheme: light dark; }
* { box-sizing: border-box; }
body {
  margin: 0 auto; padding: 24px 20px 64px; max-width: 1100px;
  font: 15px/1.5 -apple-system, BlinkMacSystemFont, "Segoe UI", Helvetica, Arial, sans-serif;
  background: Canvas; color: CanvasText;
}
h1 { font-size: 26px; margin: 0 0 4px; }
h2 { font-size: 20px; margin: 0 0 6px; }
h3 { font-size: 15px; margin: 18px 0 6px; text-transform: uppercase; letter-spacing: .04em; color: GrayText; }
p.lede { margin: 0 0 24px; color: GrayText; }
code { font: 13px/1.4 ui-monospace, SFMono-Regular, Menlo, monospace; }
table { border-collapse: collapse; width: 100%; margin: 8px 0 0; }
th, td { text-align: left; padding: 6px 8px; border-bottom: 1px solid color-mix(in srgb, CanvasText 12%, transparent); vertical-align: top; }
th { font-size: 12px; text-transform: uppercase; letter-spacing: .04em; color: GrayText; }
.tier { display: inline-block; padding: 1px 7px; border-radius: 999px; font-size: 12px; font-weight: 600;
        background: color-mix(in srgb, CanvasText 10%, transparent); }
.tier-b { background: color-mix(in srgb, #f0a030 22%, transparent); }
section.candidate { margin: 40px 0 0; padding-top: 24px; border-top: 2px solid color-mix(in srgb, CanvasText 14%, transparent); }
.shots { display: flex; gap: 16px; flex-wrap: wrap; margin: 16px 0 0; }
.shots figure { margin: 0; flex: 1 1 320px; }
.shots img { width: 100%; height: auto; border-radius: 10px;
             border: 1px solid color-mix(in srgb, CanvasText 14%, transparent); background: #fff; }
figcaption { font-size: 12px; color: GrayText; margin-top: 6px; }
dl { margin: 16px 0 0; }
dt { font-size: 12px; text-transform: uppercase; letter-spacing: .04em; color: GrayText; margin-top: 12px; }
dd { margin: 2px 0 0; }
ul.sources { margin: 4px 0 0; padding-left: 18px; }
ul.sources li { margin: 2px 0; }
.verdict { margin-top: 20px; padding: 14px; border-radius: 10px;
           border: 1px dashed color-mix(in srgb, CanvasText 30%, transparent); }
.verdict-tag { display: inline-block; padding: 1px 8px; border-radius: 999px; font-size: 12px;
               font-weight: 600; background: color-mix(in srgb, CanvasText 12%, transparent); }
.verdict-adopt { background: color-mix(in srgb, #2f9e5f 26%, transparent); }
.verdict-adopt-changes { background: color-mix(in srgb, #c08a1e 26%, transparent); }
.verdict-keep-local { background: color-mix(in srgb, #7a7a7a 26%, transparent); }
.verdict-merge, .verdict-split { background: color-mix(in srgb, #3b7dd8 26%, transparent); }
.verdict-drop { background: color-mix(in srgb, #c0453f 26%, transparent); }
.verdict-pending { background: color-mix(in srgb, #8a6fd8 26%, transparent); }
.muted { color: GrayText; }
.area { display: inline-block; padding: 1px 7px; border-radius: 999px; font-size: 12px;
        background: color-mix(in srgb, #3b7dd8 18%, transparent); }
ol.pieces { margin: 4px 0 0; padding-left: 22px; }
ol.pieces li { margin: 2px 0; }
p.required { margin: 8px 0 4px; padding: 8px 10px; border-radius: 8px;
             border: 1px dashed color-mix(in srgb, CanvasText 30%, transparent); font-size: 13px; }
section.composite { border-top-style: dashed; }
"""

# A verdict is a review outcome, so each gets its own tag colour.
VERDICT_CLASS = {
    "adopt": "adopt",
    "adopt-with-changes": "adopt-changes",
    "keep-local": "keep-local",
    "merge": "merge",
    "split": "split",
    "drop": "drop",
    "pending": "pending",
}


def esc(value: str) -> str:
    return html.escape(value, quote=True)


def verdict_tag(verdict: str) -> str:
    css = VERDICT_CLASS.get(verdict, "unknown")
    return f'<span class="verdict-tag verdict-{css}">{esc(verdict)}</span>'


def component_label(candidate: dict) -> str:
    """The component(s) Phase 2 builds from a candidate; a drop builds none."""
    if candidate["kind"] == "composite":
        return '<span class="muted">composite - outside the 15-component contract</span>'
    names = expanded_names(candidate)
    if not names:
        return '<span class="muted">no component</span>'
    return ", ".join(f"<code>{esc(name)}</code>" for name in names)


def composite_label(candidate: dict) -> str:
    """The composite a candidate builds, or the one it merges into."""
    names = expanded_names(candidate)
    if not names:
        return '<span class="muted">no composite</span>'
    joined = ", ".join(f"<code>{esc(name)}</code>" for name in names)
    if candidate["verdict"] == "merge":
        return f"merges into {joined}"
    return joined


def or_muted(value: str, placeholder: str) -> str:
    return esc(value) if value else f'<span class="muted">{placeholder}</span>'


def render(candidates: list[dict], root: Path) -> str:
    # Two review batches: the 17 Phase 1 components (the reviewed contract) and
    # the Phase 2a composites (pending, outside the 15).
    components = [c for c in candidates if c["kind"] == "component"]
    composites = [c for c in candidates if c["kind"] == "composite"]

    out: list[str] = []
    out.append("<!DOCTYPE html>")
    out.append('<html lang="en">')
    out.append("<head>")
    out.append('<meta charset="utf-8">')
    out.append('<meta name="viewport" content="width=device-width, initial-scale=1">')
    out.append("<title>Phase 1 UI gallery - TesseraUI</title>")
    out.append(f"<style>{STYLE}</style>")
    out.append("</head>")
    out.append("<body>")
    out.append("<h1>Phase 1 UI gallery</h1>")
    out.append(
        '<p class="lede">'
        f"{len(components)} reviewed candidates from the CGM and pump kits, rendered light "
        "and dark by <code>TrioTests/UIGallery/GalleryIndexTests</code>. Generated from "
        "<code>GalleryRegistry.swift</code>; do not edit by hand. "
        "Each candidate carries the human's recorded verdict and the component "
        "Phase 2 builds from it; the same verdicts generate the contract in "
        "<code>INVENTORY.md</code>. A second batch, the Phase 2a composites "
        f"({len(composites)}), follows after the reviewed candidates; the review "
        "recorded a verdict for each, and they form the six-composite contract "
        "in <code>INVENTORY.md</code>, outside the 15-component contract."
        "</p>"
    )

    out.append("<h2>Summary</h2>")
    out.append("<table>")
    out.append(
        "<thead><tr><th>#</th><th>id</th><th>tier</th><th>title</th>"
        "<th>sources</th><th>LoopKit/LoopKitUI</th><th>port cost</th><th>verdict</th></tr></thead>"
    )
    out.append("<tbody>")
    for index, candidate in enumerate(components, start=1):
        symbols = ", ".join(f"<code>{esc(s['name'])}</code>" for s in candidate["symbols"]) or "none"
        out.append(
            "<tr>"
            f"<td>{index}</td>"
            f'<td><a href="#c-{esc(candidate["id"])}"><code>{esc(candidate["id"])}</code></a></td>'
            f'<td><span class="tier tier-{candidate["tier"].lower()}">{candidate["tier"]}</span></td>'
            f"<td>{esc(candidate['title'])}</td>"
            f"<td>{len(candidate['sources'])}</td>"
            f"<td>{symbols}</td>"
            f"<td>{esc(candidate['port_cost'])}</td>"
            f'<td data-diffing="verdict-summary-{esc(candidate["id"])}">'
            f"{component_label(candidate)}<br>{verdict_tag(candidate['verdict'])}</td>"
            "</tr>"
        )
    out.append("</tbody>")
    out.append("</table>")

    for candidate in components:
        cid = candidate["id"]
        out.append(f'<section class="candidate" id="c-{esc(cid)}" data-diffing="{esc(cid)}">')
        out.append(
            f'<h2><code>{esc(cid)}</code> - {esc(candidate["title"])} '
            f'<span class="tier tier-{candidate["tier"].lower()}">Tier {candidate["tier"]}</span></h2>'
        )
        out.append(
            f"<p>Source files: {len(candidate['sources'])}</p>"
        )
        out.append('<ul class="sources">')
        for source in candidate["sources"]:
            out.append(
                f"<li><code>{esc(source['path'])}</code> ({esc(source['symbol'])})</li>"
            )
        out.append("</ul>")

        out.append('<div class="shots">')
        for style in ("light", "dark"):
            out.append(
                "<figure>"
                f'<img src="{SNAPSHOTS}/{esc(cid)}.{style}.png" alt="{esc(cid)} in {style}">'
                f"<figcaption>{style}</figcaption>"
                "</figure>"
            )
        out.append("</div>")

        out.append("<dl>")
        out.append("<dt>What it is</dt>")
        out.append(f"<dd>{esc(candidate['what_it_is'])}</dd>")
        out.append("<dt>API sketch (what genericizing would change)</dt>")
        out.append(f"<dd><code>{esc(candidate['api_sketch'])}</code></dd>")
        out.append("<dt>Stays kit-specific</dt>")
        out.append(f"<dd>{esc(candidate['kit_specific'])}</dd>")
        out.append("<dt>Port cost</dt>")
        out.append(f"<dd>{esc(candidate['port_cost'])}</dd>")
        out.append("</dl>")

        out.append("<h3>LoopKit / LoopKitUI to shed</h3>")
        rows = manifest_rows(candidate, root)
        if rows:
            out.append("<table>")
            out.append(
                "<thead><tr><th>Symbol</th><th>Module</th><th>Evidence</th><th>Hits</th></tr></thead>"
            )
            out.append("<tbody>")
            for row in rows:
                evidence = (
                    ", ".join(f"<code>{esc(hit)}</code>" for hit in row["evidence"])
                    if row["evidence"]
                    else "not found in cited sources"
                )
                out.append(
                    "<tr>"
                    f"<td><code>{esc(row['name'])}</code></td>"
                    f"<td>{esc(row['module'])}</td>"
                    f"<td>{evidence}</td>"
                    f"<td>{len(row['evidence'])}</td>"
                    "</tr>"
                )
            out.append("</tbody>")
            out.append("</table>")
        else:
            out.append("<p>No LoopKit or LoopKitUI symbol in the cited sources.</p>")

        out.append(f'<div class="verdict" data-diffing="verdict-{esc(cid)}">')
        out.append("<h3>Verdict</h3>")
        out.append(
            f'<p>{verdict_tag(candidate["verdict"])} {component_label(candidate)}</p>'
        )
        out.append("<dl>")
        out.append("<dt>Variant</dt>")
        out.append(f"<dd>{or_muted(candidate['variant'], 'no single kit won')}</dd>")
        out.append("<dt>Review note</dt>")
        out.append(f"<dd>{or_muted(candidate['verdict_note'], 'no note')}</dd>")
        out.append("</dl>")
        out.append("</div>")
        out.append("</section>")

    out.append('<h2 id="composites">Composite candidates</h2>')
    out.append(
        '<p class="lede">'
        f"{len(composites)} Phase 2a compositions, registered beside the reviewed components "
        "and outside the 15-component contract. The survey record is "
        '<code>TrioTests/UIGallery/COMPOSITES.md</code>. Each entry carries its verdict '
        "and the composite it builds or merges into, its pieces in order, its source "
        "evidence, the API sketch with a required device image and a required fallback "
        "image, and its light and dark render."
        "</p>"
    )

    out.append("<table>")
    out.append(
        "<thead><tr><th>#</th><th>id</th><th>area</th><th>tier</th><th>title</th>"
        "<th>sources</th><th>composite</th><th>snapshot tier</th><th>verdict</th></tr></thead>"

    )
    out.append("<tbody>")
    for index, candidate in enumerate(composites, start=1):
        out.append(
            "<tr>"
            f"<td>{index}</td>"
            f'<td><a href="#c-{esc(candidate["id"])}"><code>{esc(candidate["id"])}</code></a></td>'
            f'<td><span class="area">{esc(candidate["area"])}</span></td>'
            f'<td><span class="tier tier-{candidate["tier"].lower()}">{candidate["tier"]}</span></td>'
            f"<td>{esc(candidate['title'])}</td>"
            f"<td>{len(candidate['sources'])}</td>"
            f"<td>{composite_label(candidate)}</td>"
            f"<td>{esc(candidate['comparison_tier'])}</td>"
            f'<td data-diffing="verdict-summary-{esc(candidate["id"])}">'
            f"{verdict_tag(candidate['verdict'])}</td>"
            "</tr>"
        )
    out.append("</tbody>")
    out.append("</table>")

    for candidate in composites:
        cid = candidate["id"]
        out.append(
            f'<section class="candidate composite" id="c-{esc(cid)}" data-diffing="{esc(cid)}">'
        )
        out.append(
            f'<h2><code>{esc(cid)}</code> - {esc(candidate["title"])} '
            f'<span class="tier tier-{candidate["tier"].lower()}">Tier {candidate["tier"]}</span> '
            f'<span class="area">{esc(candidate["area"])}</span></h2>'
        )

        out.append("<h3>Pieces, in order</h3>")
        pieces = [piece.strip() for piece in candidate["pieces"].split("|") if piece.strip()]
        if pieces:
            out.append('<ol class="pieces">')
            for piece in pieces:
                out.append(f"<li>{esc(piece)}</li>")
            out.append("</ol>")
        else:
            out.append('<p class="muted">no pieces recorded</p>')

        out.append("<h3>Source evidence</h3>")
        out.append('<ul class="sources">')
        for source in candidate["sources"]:
            out.append(
                f"<li><code>{esc(source['path'])}</code> ({esc(source['symbol'])})</li>"
            )
        out.append("</ul>")

        out.append("<h3>API sketch</h3>")
        out.append(
            '<p class="required">Required: a device image and a fallback image, both '
            "non-optional with no default argument. A kit that forgets either does not "
            "compile.</p>"
        )
        out.append(f"<p><code>{esc(candidate['api_sketch'])}</code></p>")

        out.append('<div class="shots">')
        for style in ("light", "dark"):
            out.append(
                "<figure>"
                f'<img src="{SNAPSHOTS}/{esc(cid)}.{style}.png" alt="{esc(cid)} in {style}">'
                f"<figcaption>{style}</figcaption>"
                "</figure>"
            )
        out.append("</div>")

        out.append("<dl>")
        out.append("<dt>What it is</dt>")
        out.append(f"<dd>{esc(candidate['what_it_is'])}</dd>")
        out.append("<dt>Stays kit-specific</dt>")
        out.append(f"<dd>{esc(candidate['kit_specific'])}</dd>")
        out.append("<dt>Port cost</dt>")
        out.append(f"<dd>{esc(candidate['port_cost'])}</dd>")
        out.append("<dt>Snapshot tier</dt>")
        out.append(f"<dd>{esc(candidate['comparison_tier'])}</dd>")
        if candidate["gate"]:
            out.append("<dt>Gate</dt>")
            out.append(f"<dd>{esc(candidate['gate'])}</dd>")
        if candidate["comparison_tier_reason"]:
            out.append("<dt>Tier reason</dt>")
            out.append(f"<dd>{esc(candidate['comparison_tier_reason'])}</dd>")
        out.append("</dl>")

        out.append(f'<div class="verdict" data-diffing="verdict-{esc(cid)}">')
        out.append("<h3>Verdict</h3>")
        out.append(
            f'<p>{verdict_tag(candidate["verdict"])} {composite_label(candidate)} '
            '<span class="muted">composite - outside the 15-component contract</span></p>'
        )
        out.append("<dl>")
        out.append("<dt>Variant</dt>")
        out.append(f"<dd>{or_muted(candidate['variant'], 'no single kit won')}</dd>")
        out.append("<dt>Review note</dt>")
        out.append(f"<dd>{or_muted(candidate['verdict_note'], 'no note')}</dd>")
        out.append("</dl>")
        out.append("</div>")
        out.append("</section>")

    out.append("</body>")
    out.append("</html>")
    return "\n".join(out) + "\n"


def check(candidates: list[dict], page: str, index_path: Path, root: Path) -> None:
    if not index_path.is_file():
        raise ManifestError(f"{index_path} does not exist; run tools/gallery_index.py")
    current = index_path.read_text(encoding="utf-8")
    for candidate in candidates:
        cid = candidate["id"]
        if f'data-diffing="{cid}"' not in current:
            raise ManifestError(f"index.html has no section for {cid}")
        for style in ("light", "dark"):
            shot = root / "TrioTests/UIGallery" / SNAPSHOTS / f"{cid}.{style}.png"
            if not shot.is_file():
                raise ManifestError(f"missing snapshot {shot.relative_to(root)}")
    if "http://" in current or "https://" in current:
        raise ManifestError("index.html references an external URL; it must open standalone")
    if current.strip() != page.strip():
        raise ManifestError("index.html is stale; run tools/gallery_index.py and commit it")


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--root", type=Path, default=DEFAULT_ROOT, help="repository root")
    parser.add_argument("--registry", type=Path, default=DEFAULT_REGISTRY)
    parser.add_argument("--index", type=Path, default=DEFAULT_INDEX)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--check", action="store_true", help="verify, do not write")
    mode.add_argument("--print", dest="print_only", action="store_true", help="print to stdout")
    args = parser.parse_args(argv)

    root = args.root.resolve()
    registry_path = (root / args.registry).resolve()
    index_path = (root / args.index).resolve()

    try:
        candidates = parse_registry(registry_path)
        # The page shows the review record, so refuse to render a partial one.
        validate(candidates)
        page = render(candidates, root)
        if args.print_only:
            sys.stdout.write(page)
            return 0
        if args.check:
            check(candidates, page, index_path, root)
            pending = sum(1 for c in candidates if c["verdict"] == "pending")
            print(
                f"ok: {len(candidates)} candidate sections ({pending} pending), "
                "snapshots present, no external URLs"
            )
            return 0
        index_path.write_text(page, encoding="utf-8")
        print(f"wrote {index_path.relative_to(root)} ({len(candidates)} candidates)")
        return 0
    except (ManifestError, VerdictError) as error:
        print(f"error: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
