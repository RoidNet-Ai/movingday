# -*- coding: utf-8 -*-
"""The Moving Day store set, frame by frame.

Every frame is a real capture from store/captures, written by the app's own
widget test (test/store_shots_test.dart) at the head named in captures_commit.
Nothing here draws an app screen: a missing capture stops the build.

`offset` and `bottom` are rows of the capture itself: the frame opens at
`offset` and stops at `bottom`, cropped with PIL before the card is built.
Both are per store and per language. Every number here was measured on this
app's own captures, by finding the blank paper bands between blocks:

  - The top cut lands in a gap between two blocks, never inside a card's top
    border and never through a line of text.
  - The bottom cut lands in the paper below a card's closing border, so no row,
    border or button is sliced. The Arabic page runs taller than the English
    one - Arabic labels wrap to more lines and the home screen's status legend
    sits lower - so its bands sit at different rows and are measured separately.
  - The Play canvas is shorter than the App Store one, so the same screen stops
    at a different row: a 1177-1688 row crop fits a Play card, a 1736-2210 row
    crop an App Store card. A crop shorter than the floor leaves a strip of
    blank paper under the app; a crop taller than the cap pushes the phone past
    the canvas edge and clips it sideways.

The captures are seeded by the harness, not by hand: ten boxes across six
rooms, all four statuses, three fragile, every box carrying its own value.
"""

APP = {
    "name_en": "Moving Day",
    "name_ar": "يوم الانتقال",
    "palette": dict(primary="#7A4B22", paper="#F6F1E8", accent="#3C6E63", ink="#1C1913"),
    "motif": "boxes",
    "captures_dir": "store/captures",
    # One Play listing, one viewport per language. English needs 1080x2032: at
    # 1920 the box wall cuts its last row at capture row 1451, and at 2032 the
    # rows finish inside the wall at 1554. Arabic needs 1080x1920: its rows
    # finish at 1425 there, and at 2032 it grows a fourth row the wall cuts at
    # 1563. A listing is never mixed: every frame in it reads one directory.
    "captures_dir_play": {"en": "store/captures_play_tall", "ar": "store/captures_play"},
    "captures_dir_ipad": "store/captures_ipad",
    "captures_commit": "6676fbd",
}

# One entry per frame. capture/offset/bottom take either one value or a dict
# keyed by store, and any of them can be a (en, ar) pair for the two languages.
FRAMES = [
    # The box wall: the count card, ten boxes in six rooms, three marked fragile,
    # and the legend under them with every state counted. The frame opens below
    # the app's own header (which prints the app name a second time) and stops in
    # the paper under the legend, so the add button is out of the crop.
    dict(
        capture="home",
        offset={"apple": (0, 0), "play": (0, 0), "ipad": (0, 0)},
        # Play's two listings are shot at two heights, so the cut is per
        # language: English at 1080x2032 ends at 1820, the paper row under the
        # Add button, with all five wall rows whole above it. The card needs
        # 1,270 of the 1,405 this canvas has at its tallest caption.
        # Arabic at 1080x1900 takes no bottom cut at all. Its wall's edge falls
        # above the next row at that height, so the sliver is never drawn (rows
        # finish at 1425, the Add button starts at 1490), and the frame runs to
        # the app's own bottom edge with the tab bar whole and no dead band -
        # the same shape as every other frame in the Arabic listing.
        bottom={"apple": (1817, 1918), "play": (1820, 0), "ipad": (0, 0)},
        # A cut is legal only between two cards; where this page has no such
        # row above the canvas cap, the whole screen is shown and the phone
        # narrows to fit it.
        # The phone narrows so this cut can sit in a page-level paper row.
        cap_en="Every box on one wall",
        cap_ar="كل صندوق على جدار واحد",
    ),
    # The guide, from the top of its page: the page title, then the four runs of
    # steps with their progress. The card starts at a header, not in the middle
    # of a list, so the frame reads as a screen rather than as a scrolled page.
    #
    # This slot used to hold the records list, which carries money - $120 a box
    # and a running total by group. A reviewer scanning a moving app's screenshot
    # reads "$250" as what the app costs, so the money column is not in the set
    # at all. The guide says the same thing about what the app does without it.
    dict(
        capture="library",
        offset={"apple": (0, 0), "play": (0, 0), "ipad": (0, 0)},
        # The whole page is taller than the card this caption allows, so it ends
        # in the gap between the third and fourth cards - 1911 in English, 1700
        # in Arabic, each the middle of that gap in its own capture. Cutting at
        # the last blank row instead left the fourth card's title and one line of
        # its body in the frame with the rest of the card cut off, which reads as
        # a page chopped rather than a screen shown.
        bottom={"apple": (1838, 1631), "play": (0, 0), "ipad": (0, 0)},
        # A cut is legal only between two cards; where this page has no such
        # row above the canvas cap, the whole screen is shown and the phone
        # narrows to fit it.
        # The phone narrows so this cut can sit in a page-level paper row.
        cap_en="Rooms, and the boxes in each",
        cap_ar="الغرف، وصناديق كل غرفة",
    ),
    # The moving guide: the first step opened with its tasks ticked, the rest
    # still to come. The ticks are the point of the frame. Measured at 790d648:
    # apple ends at 2090/2016 and play at 1690/1820, each inside the 30-row page
    # gap under a card (apple: 14/15 rows of it, play: 22/23).
    dict(
        capture="chapter",
        offset={"apple": (0, 0), "play": (0, 0), "ipad": (0, 0)},
        # Play stops at 1900 in Arabic, one row before the next card's label
        # starts, and it is the least-bad of three cuts. The capture's own rows
        # 1902-1919 carry the top of the next card's label: at 1920 the frame
        # ended with that line sliced through the glyphs, which is the defect
        # this cut exists to avoid. At 1828 the frame would end in the paper gap
        # between the cards, but the phone card would then be 1276 px tall
        # against 1341 on every other Play frame - frame 03 alone shorter than
        # its siblings in Arabic. At 1900 the phone is 1326 px, within 1% of the
        # other nine, and the last rows are the next card's white body with no
        # text in them: a row continuing below the edge, which is a scroll. The
        # item label itself is whole and inside the frame, ink band 1698-1744.
        # The English capture has no ink after 1828 and ends on paper at its own
        # edge, so en/03 closes on paper and ar/03 closes on the next card.
        # Arabic Play: the page runs taller than English, so the whole-capture
        # frame sliced "اكتب ما لن تأخذه" through the glyphs at the card's edge.
        # 1825 is the last gap in the Arabic capture; English keeps the whole.
        bottom={"apple": (2090, 2015), "play": (1913, 1895), "ipad": (0, 0)},
        # A cut is legal only between two cards; where this page has no such
        # row above the canvas cap, the whole screen is shown and the phone
        # narrows to fit it.
        # The phone narrows so this cut can sit in a page-level paper row.
        cap_en="The checklist, step by step",
        cap_ar="القائمة، خطوة بخطوة",
    ),
    # The box form filled in: label, room, status, and the note written as the
    # box was sealed. Both stores open on the sheet's own first row, so the
    # title, the label and the room are in the frame - a Play crop at 390 opened
    # inside the form with B-03 already cut away. Measured at 790d648: App Store
    # stops at 1920/1924, in the paper under the note field and above the next
    # heading, and Play at 1430/1434, in the gap after the status list; the note
    # field is below both. An earlier pass cut at 2410/2412 and sliced the photo
    # button in half, because those numbers were solved on the captures before
    # the clock pin moved the form up.
    dict(
        capture="editor",
        offset={"apple": (0, 0), "play": (0, 0), "ipad": (0, 0)},
        bottom={"apple": (0, 0), "play": (0, 0), "ipad": (0, 0)},
        # 320 is the widest the whole page fits with paper under the card: at 338
        # the card ran off the canvas edge with no bottom border and no margin.
        phone=(320, 320),
        # The whole page, uncut. This form is one card from its heading to its
        # save button: the only paper rows on it are above the heading and below
        # the button, so any interior cut either slices a field or leaves a card
        # a third of the canvas tall. Shown whole, nothing is clipped - the save
        # button and the footer both sit inside the card - so the phone narrows
        # to fit the page instead of the crop shortening.
        cap_en="Write up a box before you seal it",
        cap_ar="اكتب ما في الصندوق قبل إغلاقه",
    ),
    # The move summary: days left, boxes packed, tasks done, room by room. The
    # page is shot whole - nothing on it is a value, so nothing has to be cut
    # away, and a tablet gets the same page rather than a crop of it.
    dict(
        capture="summary",
        offset={"apple": (0, 0), "play": (0, 0), "ipad": (0, 0)},
        # The page is taller than a phone card, so it is cut in the blank band
        # under the room list: what shows is the countdown, the totals and the
        # rooms. A tablet holds the whole page and is not cut.
        # Arabic Play ends in the gap at 1680: the whole-capture frame sliced
        # the "غرفة غرفة" row and its "3 عناصر" line at the card's edge.
        bottom={"apple": (1682, 1682), "play": (0, 1680), "ipad": (0, 0)},
        # A cut is legal only between two cards; where this page has no such
        # row above the canvas cap, the whole screen is shown and the phone
        # narrows to fit it.
        # The phone narrows so this cut can sit in a page-level paper row.
        cap_en="How far you have come",
        cap_ar="كم بقي، وكم أُنجز",
    ),

    # The moving timeline: the dated groups the app builds from the boxes' own
    # dates, with the counts at the top. Cropped in the blank band under the
    # last group that fits; the iPad frame takes no crop.
    dict(
        # The scrolled shot, except on a tablet: the iPad page is tall enough
        # that there is nothing to scroll, so its timeline_b is the same screen
        # and the tablet frame reads the plain shot.
        capture={"apple": "timeline_b", "play": "timeline_b", "ipad": "timeline"},
        # The tablet opens above its first card and stops in the paper under the
        # last one, so the page fills the card and the counts row - which prints
        # "0 Overdue", a zero state her rules ban outright - is out of the crop.
        # Starting below that card instead left a third of the tablet frame
        # empty, which is the other rule this set has to meet.
        # 28 rows, not 0: the window opens on the gap under the summary card,
        # and the top 22 rows of the capture are still that card's paper with
        # its border under them - a thin strip of the previous card at the top
        # edge, which the review caught in both languages. 28 puts the cut two
        # rows into the gap, so the first thing in the frame is the gap and then
        # the card's own top edge.
        offset={"apple": (28, 28), "play": (0, 0), "ipad": (584, 584)},
        # The unscrolled timeline ends with the list card's own bottom border
        # clipping its last row, so no crop of it both fills a frame and ends
        # between two cards. Scrolled, the "Needed this week" card ends at 882
        # and the "Later" card ends at 2109 with page paper under it: the cut at
        # 2115 is that paper, and at 396 the whole window fills the canvas. Play
        # shows the same page whole, which is 9:16 exactly and ends on the paper
        # under the Later card.
        # The tablet takes no bottom cut either, re-measured on 31 December: the
        # 2603 cut ended the card on the last ink of the Later card, which made
        # the tablet card 0.98 as tall as it is wide against 1.33 on the other
        # nine, and left 23.1% of the canvas empty under it - six times the band
        # the rest of the tablet set ends on. Ending at the capture's own bottom
        # edge keeps the app's own Add button in the frame, ends the card where
        # the screen itself ends rather than at a cut, and brings the band to
        # 19.0%. It is still the shortest card in the tablet set: the screen
        # above it prints a zero-state counts row the rules ban, so the top cut
        # at 584 cannot move up to buy the card height back.
        # 2225, not 2300: the timeline gained two sections ("next week" and
        # "the week after"), and at the old cut the card was taller than the
        # canvas can hold, so the frame's own bottom edge sliced the first row
        # of the last section. The cut is still inside paper - 2225 sits in the
        # band that runs 2160-2235 in English and 2177-2230 in Arabic - and the
        # shorter crop is what makes the card fit the canvas again.
        bottom={"apple": (2170, 2170), "play": (0, 0), "ipad": (0, 0)},
        # 2300 is the end of the paper band under the Later card, so the frame
        # ends in paper with a real margin instead of running the card into the
        # canvas edge. 360, not 375: at 375 the cropped card is taller than the
        # canvas can hold and its bottom edge falls outside the frame, which is
        # clipping by arithmetic rather than by the cut.
        phone=(360, 360),
        cap_en="This week, overdue, delivered",
        cap_ar="ما يخرج هذا الأسبوع، وما تأخر",
    ),
    # A later chapter, its first step open. The set used to carry the box wall
    # twice under two captions - Muse caught it - and a second chapter is a
    # different page rather than a second crop of the same one.
    dict(
        capture="chapter_b",
        offset={"apple": (0, 0), "play": (0, 0), "ipad": (0, 0)},
        # The Arabic cut moved when the harness learned to open the steps: three
        # open steps make a taller page than five closed rows, and the old cut
        # at 2086 landed inside the third step's last line. Measured on the
        # capture from 8ea9cb7, in the blank band under it (2094-2161).
        # The English page is shorter than the Arabic one, and its cut at 1268
        # was the gap under the first step: the card ended a third of the canvas
        # above the bottom while the Arabic frame filled it. 2175 is the gap
        # under the next card, which is the same point in the page for both
        # languages and puts the English frame at the same band as the Arabic.
        # Play ends on the capture's own bottom edge: the list runs past the
        # viewport, so the screen cuts the next row itself. Every gap above it
        # sits at row 1289 (en) and 1139 (ar), and cutting there would leave a
        # third of the card as dead paper to hide a cut the app already makes
        # honestly at its own edge. Our crop never cuts a row here.
        bottom={"apple": (2175, 1956), "play": (0, 0), "ipad": (0, 0)},
        # 390 rather than 396: at 396 the English frame passed with the card's
        # rounded bottom 2px off the canvas edge. Legal, but a frame with nothing
        # to spare is the next one someone finds at 1:1.
        phone=(380, 380),
        # A cut is legal only between two cards; where this page has no such
        # row above the canvas cap, the whole screen is shown and the phone
        # narrows to fit it.
        # The phone narrows so this cut can sit in a page-level paper row.
        cap_en="The next phase of the checklist",
        cap_ar="المرحلة التالية من القائمة",
    ),
    # Search with the values hidden. A moving app is opened in front of movers
    # and neighbours, so the amounts are off on this screen, and a search frame
    # is the one store image that could not exist while they were on: the
    # results list prints a value against every box.
    dict(
        capture="search",
        offset={"apple": (0, 0), "play": (0, 0), "ipad": (0, 0)},
        # The English cut used to stop at 1241, in the gap above the results
        # card: the frame showed "5 Your records" and none of the five rows. The
        # results card ends at 2237 and 2300 is the paper under it.
        bottom={"apple": (2300, 2138), "play": (0, 0), "ipad": (0, 0)},
        phone=(360, 360),
        # A cut is legal only between two cards; where this page has no such
        # row above the canvas cap, the whole screen is shown and the phone
        # narrows to fit it.
        # The phone narrows so this cut can sit in a page-level paper row.
        cap_en="Type a room, see its boxes",
        cap_ar="اكتب الغرفة، ترَ صناديقها",
    ),
    dict(
        capture="detail",
        offset={"apple": (0, 0), "play": (0, 0), "ipad": (0, 0)},
        bottom={"apple": (1601, 1601), "play": (0, 0), "ipad": (0, 0)},
        # A cut is legal only between two cards; where this page has no such
        # row above the canvas cap, the whole screen is shown and the phone
        # narrows to fit it.
        # The phone narrows so this cut can sit in a page-level paper row.
        cap_en="One box, all its details",
        cap_ar="صندوق واحد بكل تفاصيله",
        # Play carries eight frames; this screen and the first run are the two
        # it leaves out.
        no_play=True,
    ),
    # The first run: what the app promises before anything else is on screen.
    dict(
        capture="intro",
        offset={"apple": (0, 0), "play": (0, 0), "ipad": (0, 0)},
        # One illustration page with no card to slice, so the whole screen is
        # shown and the phone narrows to fit it.
        bottom={"apple": (0, 0), "play": (0, 0), "ipad": (0, 0)},
        phone=(292, 292),
        cap_en="Start with the first step",
        cap_ar="ابدأ من أول خطوة",
        no_play=True,
    ),
]

FEATURE = {
    # Text only: at this size a device box would have to be shrunk or stretched to
    # hold a real screen, and either tells the reader something untrue about the
    # app. The promise and the app's own line carry the graphic.
    # A real screen in the graphic, not a drawn one: the boxes, the rooms and
    # the checklist are what the app does, and a picture of the app says it
    # faster than a sentence about it.
    "device": True,
    "capture": "home",
    "offset": 0,
    "bottom": 0,
    "promise_en": "The boxes, the rooms they go to, and the checklist that gets you out",
    "promise_ar": "الصناديق والغرف التي تذهب إليها وقائمة الخطوات التي تُخرجك",
    "sub_en": "Every box labelled, every task dated, nothing left behind",
    "sub_ar": "كل صندوق مسمّى وكل مهمة بتاريخ، ولا شيء يُنسى",
}

# The 3840x2560 search banner: the search screen with the values hidden, which
# is the screen a search result should show. It is cut from the search capture
# as it is, because that frame is already the window this banner wants - five
# kitchen boxes, no amounts, no ad.
SEARCH = {
    "capture": "search",
    "offset": 0,
    # The Arabic capture ends with the CSV export card half in the window, so the
    # banner cut it in half at the phone's edge. It stops under the results card
    # instead, above the CSV row: the list ends a sentence, and nothing below it
    # is sliced. English ends on the list's own bottom edge already.
    "bottom": (0, 2166),
    "promise_en": "Type a room, see only its boxes",
    "promise_ar": "اكتب الغرفة، ولا ترَ إلا صناديقها",
    "sub_en": "The boxes in that room, and nothing else on the screen",
    "sub_ar": "صناديق الغرفة وحدها، ولا شيء آخر على الشاشة",
}

# --- the copy behind every frame, in the shape the price gate reads ---------
#
# price_gate.py (RoidNet-Ai/roidnet-workflows, store-sheet/checks) refuses a set
# whose copy claims a price, a discount, or that part of the app is free. It
# reads CONFIG out of this file, and until this dict existed it could not read
# this repo at all - it answered "134 committed frame(s) and this repo has none
# it can read", which is UNCHECKED, a check that reports nothing while looking
# green. That is not the same as a set that failed the gate, and it is worse:
# a red gate gets fixed, a gate that cannot read the repo sits there for weeks.
#
# CONFIG is DERIVED from the tables above, never written out by hand. A second
# copy of the captions would drift the first time somebody rewords a frame, and
# the gate would then be judging text no pixel carries. A frame that ships with
# no caption in one language stops the render here rather than reaching the gate
# as an empty string, which reads as clean.
def _frame_key(f):
    """The frame's name for the gate: one screen, or the set of screens it picks
    from per store (the timeline slot reads timeline_b on Apple and Play and
    timeline on iPad, so a single string would name the wrong capture)."""
    capture = f["capture"]
    if isinstance(capture, str):
        return capture
    return "+".join(sorted({str(v) for v in capture.values()}))


def _copy_block(lang):
    """One entry per shipping frame, in the order it ships, for the price gate."""
    out = []
    for f in FRAMES:
        cap = f.get("cap_en") if lang == "en" else f.get("cap_ar")
        if not cap:
            raise SystemExit(
                "set_config: the %s frame built from %r has no caption in %s, so "
                "the price gate would read an empty string as clean copy"
                % (lang, _frame_key(f), lang))
        out.append({"capture": _frame_key(f), "lines": [[(cap, False)]]})
    return out


CONFIG = {
    "frames": {"en": _copy_block("en"), "ar": _copy_block("ar")},
    "brand": {"en": (APP["name_en"], "", []), "ar": (APP["name_ar"], "", [])},
    "feature": {"en": FEATURE["promise_en"], "ar": FEATURE["promise_ar"]},
    "search": {"en": SEARCH["promise_en"], "ar": SEARCH["promise_ar"]},
}

# The gate is only reading every frame if this list and the shipping set are the
# same set of screens. A frame added above without its caption, or a caption left
# behind by a frame that was dropped, fails here instead of passing quietly.
_checked = {_frame_key(f) for lang in ("en", "ar") for f in CONFIG["frames"][lang]}
_shipped = {_frame_key(f) for f in FRAMES}
if _checked != _shipped:
    raise SystemExit(
        "set_config: the price gate's copy does not cover the shipping set: "
        "no copy for %s, copy for nothing that ships %s"
        % (sorted(_shipped - _checked), sorted(_checked - _shipped)))
