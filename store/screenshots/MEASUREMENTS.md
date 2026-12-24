## movingday, app head 790d648 (captures re-shot at 790d648)

Page background on this app is (246,241,232) and the card is (252,251,249).
Read the page background from a **known background pixel** - the capture's top
corners - never from the bottom rows: on this app the bottom rows are card, so a
detector that samples there calls row gaps inside a card "page gaps" and cuts
frames inside cards. That mistake cost a whole pass on frames 1 and 5.

Frame cuts solved on the captures at 790d648, judged by the edge test in
tools/MEASUREMENTS.md (no text ink within 12 rows of the cut on both sides):

  frame        apple en/ar   play en/ar
  home           1900/1800     1865/1800
  records_b      2248/2286     2248/2286
  chapter        2090/2016     1690/1820
  editor         1920/1924     1430/1434
  tools          1760/1510     1760/1510

These are not the numbers the previous set used. The clock pin moved the
checklist and the form up, so the old bottoms (chapter 2295/2220, editor
2410/2412) ended inside a card and sliced the photo button. Every cut above was
measured again on the new captures; none of them was carried over.

Play no longer has a crop limit, because the phone was shrunk until the whole
screen fits. The fit, so the next person does not have to rediscover it: a
1080x1920 capture drawn at 396 CSS px wide is 704 CSS px tall, and at scale s
the card is 704*s px. The phone starts at 540 and the canvas is 1920, so the
card has 1380 px before it runs off the bottom, 40 of which is the paper the
frame wants under the phone. 1340/704 = 1.903, which is 754/396, so the card is
1341 px and ends at 1881 with 39 px of paper below it.

The old numbers here were 984 px wide and 0.841 px per row, with crops set to
1660 rows "and the canvas edge does the cutting". That was wrong twice over: at
984 the card was 1749 px and the canvas cut the last 370, and 1660 rows is
itself past the 1641 that fitted, so even the documented number clipped. What
the canvas was cutting was the app's own nav bar, slicing its labels through the
glyphs on all ten Play frames in both languages. A whole screen with paper under
it reads as a device; a sliced nav bar reads as a mistake.

Two harness faults that produced captures which looked right and were not:

- `_shoot` skips a file that already exists, so a populated capture directory
  writes nothing and the old PNGs stay. Delete `store/captures` before a shoot.
- the capture test only shoots the screens it is asked for when
  `--dart-define=CAPTURE_MODE=true` is passed; without it the test passes and
  writes no captures.

The feature graphic lives in `graphics/<locale>/feature.png` at 1024x500, one
per language, and the slot does not read the file's name: a phone frame parked
there uploads as the feature graphic. There is no search graphic in this set -
the searchable-list promise is a frame, not a separate 1290x2796 sheet.
