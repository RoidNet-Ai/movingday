"""Both ends of every frame, as two facts per frame.

A frame has a top and a bottom and each one can be cut. The render pass used to
guard only the bottom: a crop that ended on a blank row passed, while the top of
the same frame began inside a heading. That is the same defect at the other end,
so this reports the two ends side by side and never one without the other.

The reading, per end:

  screen   the capture's own edge. Nothing was cut here; the app put it there.
           Reported as EDGE together with the ink on the edge rows, because the
           app's own scroll viewport can still slice a row and a frame cannot
           tell that apart from a whole one by pixels alone.
  blank    a cut on a row that is entirely the page colour: the cut lands in the
           gap between two elements, so both sides are whole.
  INK      a cut on a row that carries content. A fail.

Run: python3 tools/ends_check.py [--repo PATH] [--profile all|apple|play|ipad]
"""

import argparse
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import render  # noqa: E402


def _edge_ink(im, rows=3):
    """Ink on the first and last few rows: a mid-glyph slice shows up here."""
    ink = render._ink_rows(im)
    return ink[:rows], ink[-rows:]


def inkless(im, level=235):
    """Rows with no ink at all: a shadow or a tinted surface is not a line.

    Page colour is the wrong test here. A cut two rows under a button's shadow
    is not cutting anything a person would see, and calling it INK sends someone
    back to re-cut a frame that was already honest. A line has ink; a shadow does
    not, at this level.
    """
    from PIL import Image
    g = im.convert("L"); w, h = g.size; px = g.load()
    return [all(px[x, y] >= level for x in range(0, w, 2)) for y in range(h)]


def short_band(im, top, bottom, level=235):
    """The shortest run of inked rows inside the crop, and where it is.

    A frame can pass both ends and still carry a sliver: three rows of a card
    edge with paper above and below them sat inside Arabic google-play/01 while
    a measure that printed only bands longer than three rows called the frame
    clean. The shortest band is the number that catches that, so it is reported
    for every frame whether or not anyone suspects it.
    """
    from PIL import Image
    g = im.convert("L"); w, h = g.size; px = g.load()
    lo, hi = top or 0, min(bottom or h, h)
    best = None
    y = lo
    while y < hi:
        if any(px[x, y] < level for x in range(0, w, 2)):
            j = y
            while j < hi and any(px[x, j] < level for x in range(0, w, 2)):
                j += 1
            if best is None or (j - y) < best[0]:
                best = (j - y, y, j - 1)
            y = j
        else:
            y += 1
    return best


def read_end(im, blanks, cut, name):
    h = len(blanks)
    if cut <= 0:
        head, _ = _edge_ink(im)
        return "screen", "edge ink first rows %s" % (head,)
    if cut >= h:
        _, tail = _edge_ink(im)
        return "screen", "edge ink last rows %s" % (tail,)
    # The bottom end is whole when the frame stops in a gap: either the row it
    # stops on is blank, or the row after it is. It is cut only when the last
    # visible row and the row beyond it both carry ink - the same adjacency
    # test the render uses before it crops, so a frame cannot pass here and be
    # refused there.
    if blanks[cut] or blanks[cut - 1]:
        return "blank", "cut at row %d, gap at %d" % (cut, cut if blanks[cut] else cut - 1)
    return "INK", "rows %d and %d both carry ink" % (cut - 1, cut)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo")
    ap.add_argument("--profile", default="all",
                    choices=["apple", "play", "ipad", "all"])
    args = ap.parse_args()
    root = render.repo_root(args.repo)
    render.ROOT = root
    import set_config as cfg
    from PIL import Image

    profiles = ["apple", "play", "ipad"] if args.profile == "all" else [args.profile]
    rows = []
    fails = 0
    for profile in profiles:
        for lang in ("en", "ar"):
            for i, s in enumerate(cfg.FRAMES, start=1):
                if lang in s.get("hold", ()):
                    continue
                if profile == "ipad" and s.get("no_ipad"):
                    continue
                if profile == "play" and s.get("no_play"):
                    continue
                capture = render.pick(s["capture"], profile, lang)
                offset = render.pick(s.get("offset"), profile, lang) or 0
                bottom = render.pick(s.get("bottom"), profile, lang)
                src = render.capture_path(capture, lang, profile)
                if not os.path.exists(src):
                    rows.append((profile, lang, i, capture, "MISSING", "-"))
                    fails += 1
                    continue
                im = Image.open(src)
                blanks = inkless(im)
                top_kind, top_note = read_end(im, blanks, offset, "top")
                bot_kind, bot_note = read_end(im, blanks, bottom or im.height, "bottom")
                sb = short_band(im, offset, bottom or im.height)
                note = "%s | %s" % (top_note, bot_note)
                if sb:
                    note += " | shortest band %d rows at %d-%d" % sb
                # A band under four rows inside the crop is a slice of a card
                # edge, not an element: nothing the app draws is that thin and
                # still a row of content. It is reported, not failed, because a
                # hairline divider is also thin and only a look tells them apart.
                flag = "pass" if "INK" not in (top_kind, bot_kind) else "FAIL"
                if sb and sb[0] < 4:
                    flag = "SLIVER?"
                if flag == "FAIL":
                    fails += 1
                rows.append((profile, lang, i, capture, "%s/%s" % (top_kind, bot_kind),
                             "%s  [%s]" % (note, flag)))

    print("%-6s %-3s %-3s %-14s %-14s %s" % ("store", "lng", "#", "capture", "top/bottom", "reading"))
    for r in rows:
        print("%-6s %-3s %-3s %-14s %-14s %s" % r)
    print("\n%d frames, %d failing an end" % (len(rows), fails))
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
