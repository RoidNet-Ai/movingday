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
    "captures_dir_play": "store/captures_play",
    "captures_dir_ipad": "store/captures_ipad",
    "captures_commit": "fbd955a",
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
        bottom={"apple": (1817, 1918), "play": (0, 0), "ipad": (0, 0)},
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
        bottom={"apple": (2090, 2015), "play": (0, 0), "ipad": (0, 0)},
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
        phone=(338, 338),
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
        bottom={"apple": (1682, 1682), "play": (0, 0), "ipad": (0, 0)},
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
        capture="timeline",
        # The list card on this page is capped by the viewport. At the 390x844
        # phone size the card's own bottom border clipped its last row - "and 4
        # more" - so every cut above it left either a sliced row or a frame a
        # third full. The tall pass shoots the same page at 430x932, where the
        # card finishes its rows and paper follows: the cut lands between the
        # "Needed this week" card and the "Later" card, which is a legal row.
        # The viewport is a capture setting, not a claim about the device: it is
        # the app's own screen with its own data. It goes away when the harness
        # can write a scrolled timeline shot.
        dir={"apple": "store/captures_tall", "play": "store/captures_tall"},
        offset={"apple": (0, 0), "play": (0, 0), "ipad": (0, 0)},
        bottom={"apple": (2520, 2520), "play": (2293, 2293), "ipad": (0, 0)},
        # 2520 rows is the paper row under the "Later" card; at 378 the whole
        # page fits the canvas cap and the phone fills it. Play's card is 9:16,
        # so its window is 2293 rows of the same capture and ends in the paper
        # above the "Later" card.
        phone=(378, 378),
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
        bottom={"apple": (1268, 1956), "play": (0, 0), "ipad": (0, 0)},
        phone=(396, 396),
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
        bottom={"apple": (1241, 2138), "play": (0, 0), "ipad": (0, 0)},
        phone=(396, 396),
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
