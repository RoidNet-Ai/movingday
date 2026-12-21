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
    "captures_commit": "28d5a638447345469351bf4531752140fa1b29f0",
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
        offset={"apple": (205, 210), "play": (205, 210)},
        bottom={"apple": (2465, 2465), "play": (1855, 1870)},
        cap_en="Ten boxes, three of them fragile, and every state counted",
        cap_ar="عشرة صناديق، ثلاثة منها قابلة للكسر، وكل حالة محسوبة",
    ),
    # The records list scrolled to its end: the last boxes with their rooms,
    # dates and values, the export row, and the running total by group. The
    # unscrolled list clips its own last row inside the card, which would put a
    # sliced row in the frame; this state ends in paper below the group card.
    dict(
        capture="records_b",
        offset={"apple": (205, 285), "play": (580, 640)},
        bottom={"apple": (2248, 2286), "play": (2240, 2300)},
        cap_en="Every box, where it goes, and the day it is needed",
        cap_ar="كل صندوق، وإلى أين يذهب، واليوم الذي تحتاجه فيه",
    ),
    # The moving guide: the first step opened with its tasks ticked, the rest
    # still to come. The ticks are the point of the frame.
    dict(
        capture="chapter",
        offset={"apple": (0, 0), "play": (35, 295)},
        bottom={"apple": (2295, 2220), "play": (1695, 1955)},
        cap_en="A checklist that keeps its ticks, week by week",
        cap_ar="قائمة خطوات تحفظ ما أنجزته، أسبوعاً بأسبوع",
    ),
    # The box form filled in: label, room, status, and the note written as the
    # box was sealed. Both stores open on the sheet's own first row, so the
    # title, the label and the room are in the frame - a Play crop at 390 opened
    # inside the form with B-03 already cut away. App Store stops at 1922/1926,
    # in the paper under the note field and above the next heading (English ink
    # resumes at 1926, Arabic at 1930). Play cannot have a clean cut and a
    # 1660-row window at once - the only blank bands below the status list are
    # 1397-1462 and 1871-1925, 474 rows apart - so Play stops in the first and
    # the phone card ends shorter than the canvas rather than cutting the note
    # field in half.
    dict(
        capture="editor",
        offset={"apple": (0, 0), "play": (0, 0)},
        bottom={"apple": (2410, 2412), "play": (1450, 1455)},
        cap_en="A box written up as it is sealed, before it reaches the van",
        cap_ar="صندوق يُسجَّل عند إغلاقه، قبل أن يصل إلى الشاحنة",
    ),
    # The load tools: how much the van holds, what the move costs to run, and
    # the weight of each box, worked out from the boxes already listed.
    dict(
        capture="tools",
        offset={"apple": (0, 0), "play": (100, 220)},
        bottom={"apple": (2465, 2465), "play": (1760, 1860)},
        cap_en="What the van holds, and what each box adds to the load",
        cap_ar="كم تحمل الشاحنة، وكم يضيف كل صندوق إلى الحمولة",
    ),
]

SEARCH = {
    "capture": "records_b",
    # The graphic's phone opens at the crop's first row, so that row is an edge
    # like any other and gets the same test: the card's top must land in the gap
    # between two rows, in each language. 560 sits in an English gap; Arabic rows
    # sit at different heights and 560 lands inside one, cutting the row above
    # K-01 in half, so Arabic opens at 640.
    "offset": (560, 640),
    "bottom": 2300,
    "claim_en": "One list of every box you own",
    "claim_ar": "قائمة واحدة بكل صندوق تملكه",
    "phone_top": 900,
    "headline_size": 104,
}
FEATURE = {
    # Text only: at this size a device box would have to be shrunk or stretched to
    # hold a real screen, and either tells the reader something untrue about the
    # app. The promise and the app's own line carry the graphic.
    "device": False,
    "capture": "home",
    "offset": 210,
    "bottom": 2400,
    "promise_en": "The boxes, the rooms they go to, and the checklist that gets you out",
    "promise_ar": "الصناديق والغرف التي تذهب إليها وقائمة الخطوات التي تُخرجك",
    "sub_en": "Every box labelled, every task dated, nothing left behind",
    "sub_ar": "كل صندوق مسمّى وكل مهمة بتاريخ، ولا شيء يُنسى",
}
