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
    "captures_commit": "91c0ae4",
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
        bottom={"apple": (1891, 1800), "play": (1920, 1920), "ipad": (0, 0)},
        cap_en="Every box, and every state, counted as it happens",
        cap_ar="كل صندوق، وكل حالة، محسوبة أولاً بأول",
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
        bottom={"apple": (1911, 1700), "play": (0, 0), "ipad": (0, 0)},
        cap_en="Every step until the truck leaves, dated",
        cap_ar="كل خطوة حتى يوم الرحيل، بتاريخها",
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
        bottom={"apple": (2090, 2016), "play": (1920, 1900), "ipad": (0, 0)},
        cap_en="A checklist that keeps its ticks, week by week",
        cap_ar="قائمة خطوات تحفظ ما أنجزته، أسبوعاً بأسبوع",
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
        bottom={"apple": (1920, 1924), "play": (1920, 1920), "ipad": (0, 0)},
        cap_en="A box written up as it is sealed, before it reaches the van",
        cap_ar="صندوق يُسجَّل عند إغلاقه، قبل أن يصل إلى الشاحنة",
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
        bottom={"apple": (1996, 2002), "play": (0, 0), "ipad": (0, 0)},
        cap_en="How far the move has come, and what is left",
        cap_ar="كم تقدّم النقل، وما بقي منه",
    ),

    # The moving timeline: the dated groups the app builds from the boxes' own
    # dates, with the counts at the top. Cropped in the blank band under the
    # last group that fits; the iPad frame takes no crop.
    dict(
        capture="timeline",
        offset={"apple": (0, 0), "play": (0, 0), "ipad": (0, 0)},
        # No cut: the buckets now hold up to eight rows instead of five, so the
        # band the old crop sat in is not the band this page has any more.
        bottom={"apple": (2095, 2095), "play": (0, 0), "ipad": (0, 0)},
        cap_en="What leaves this week, what is overdue, and what is delivered",
        cap_ar="ما يخرج هذا الأسبوع، وما تأخر، وما وصل",
    ),
    # Setup: the language, the currency and the exports. Cut before the unlock
    # card, so the frame shows what the app does rather than what it costs.
    # The box wall: every box as a tile in the colour of its state. The one
    # screen that answers "which boxes are still on the van" in a single look,
    # and it fills a tablet because it is a grid rather than a list.
    dict(
        capture="wall",
        offset={"apple": (0, 0), "play": (0, 0), "ipad": (0, 0)},
        bottom={"apple": (2245, 2245), "play": (1700, 1700), "ipad": (0, 0)},
        cap_en="Every box, at a glance",
        cap_ar="كل صندوق، في نظرة",
    ),
    # The guide scrolled to its later runs of steps. It starts at a card, not in
    # the middle of the one above it, which is what a scrolled page hands you.
    dict(
        capture="library_b",
        offset={"apple": (195, 201), "play": (102, 189), "ipad": (0, 0)},
        bottom={"apple": (2158, 2152), "play": (1881, 1862), "ipad": (0, 0)},
        cap_en="Room by room, what the van will not take, and the address list",
        cap_ar="غرفة غرفة، وما لا تأخذه الشاحنة، وقائمة العناوين",
    ),

    # The box's own page: the label it wears at the top - code, room, status,
    # fragile mark - then every field it carries. Cut under the last row that
    # fits; the label is the reason the page exists, so it is never cropped away.
    dict(
        capture="detail",
        offset={"apple": (0, 0), "play": (0, 0), "ipad": (0, 0)},
        bottom={"apple": (2060, 2060), "play": (0, 0), "ipad": (0, 0)},
        cap_en="A box opened: what is inside it, where it goes, and its label",
        cap_ar="صندوق مفتوح: ما بداخله، وإلى أين يذهب، وملصقه",
    ),
    # The first run: what the app promises before anything else is on screen.
    dict(
        capture="intro",
        offset={"apple": (0, 0), "play": (0, 0), "ipad": (0, 0)},
        bottom={"apple": (1746, 1709), "play": (1680, 1680), "ipad": (0, 0)},
        cap_en="Plan the whole move in one place",
        cap_ar="خطّط لنقل كامل من مكان واحد",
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
