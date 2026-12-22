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

Play has a hard crop limit. The phone box is 1405 px tall on the 1080-wide
canvas and one capture row draws 0.841 px, so the frame shows about 1671 capture
rows from the top of its crop. A crop longer than that is clipped by the canvas
and the last visible row is whatever sits 1671 rows down, gap or not: play
chapter at offset 35 and bottom 1886 lost its gap and ended inside a card.
On Play the offset chooses where the frame ends. Crops are set to 1660 rows
where a gap allows it, and shorter where the gap falls earlier.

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
