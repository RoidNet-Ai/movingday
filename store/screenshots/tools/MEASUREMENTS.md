# Measurements: how a cut is judged

Every frame in a store set is a real capture cropped at a top row and a bottom
row, per store and per language. This file holds the standard those cuts are
judged against, and the numbers the canvas geometry gives us.

## The edge test

For every edge that is a cut (not the edge of the capture itself):

1. Open the capture the frame was built from.
2. Mark a row blank only where the row is one colour across its width (92% of
   sampled pixels the same colour). Text, borders, chips and shadows all make a
   row not blank.
3. Measure the nearest non-blank row above the edge and the nearest non-blank
   row below it.
4. **Fail** when ink lies within 12 rows on both sides of the edge. That is a
   line, card border or pill whose ink the edge splits: the boundary row can be
   blank and the line still continues on the other side.

A frame that passes has its edge inside a blank band, clear of ink on at least
one side.

### Why this test and not "the edge sits on a band boundary"

The earlier rule asked the crop to start exactly at the start of a band and end
exactly at the end of one. It was dropped on 2026-12-20 after nine edges in two
delivered sets were measured as a few rows inside a band rather than on its
boundary, with 3 to 9 blank rows on the short side and 37 to 60 on the other:
nobody can see the difference between an edge four rows into a band and an edge
on the boundary, and the re-renders buy nothing. The defect the rule existed to
prevent is ink split by an edge, so that is what the test measures.

### Why a blank boundary row proves nothing (Arabic)

Arabic is where the old test fails hardest. A line's ink has blank rows inside
it: the dots above and below the letter bodies, and the gaps between a
diacritic and the letter it sits on. A row can read as blank across the width
while the edge is in the middle of the line, so the frame ends through a line of
text and the capture looks sliced. The ink-both-sides test catches it; a
blank-row test does not.

### Inner edges

The test is not only for the outer edge of a frame. Any edge the picture itself
draws is an edge: the top and bottom of a card that holds a scrolling list, the
edge of a table, the row where a graphic's phone opens. The graphic's crop rows
are edges in exactly the same sense, so they are measured with the same rule
before the graphic is called done.

This is not theoretical. The search graphic's phone opens at the crop's first
row, and the same crop offset was used for both languages. In English that row
sat in a gap between two rows; in Arabic the rows sit at different heights and
the row landed inside one, so the card's top edge cut a row in half - the amount
and the date of the row above K-01 were visible with their tops missing - while
both outer edges passed. The ink test on that inner edge (ink 0 rows above and
0 below) is what names it. Arabic now opens at 640, where the nearest ink is 9
rows above and 66 below, and the first whole row is K-01 in both languages.

## Canvas geometry

App Store, 1290x2796, `phone_scale` 2.9242, phone 1158 px wide, phone top 660:

- a crop of `h` capture rows draws `h * 396/1170 * 2.9242` px tall, about
  `h * 0.99`;
- the phone box is 2166 px tall, so a crop taller than about 2158 rows runs
  past the bottom of the canvas and is clipped there;
- the card floor is about 1736 rows; a shorter crop leaves a strip of blank
  paper under the phone.

Play, 1080x1920, `phone_scale` 2.4848, phone 984 px wide, phone top 540:

- a crop of `h` rows draws about `h * 0.841` px;
- the visible window is about 1641 rows from the top of the crop, so on Play the
  offset chooses where the frame ends, not the bottom;
- a crop shorter than about 1641 rows leaves a strip under the phone, so Play
  crops are set to 1660 rows and the canvas edge does the cutting.

Both stores: the Arabic page runs taller than the English one, so its blank
bands sit at different rows and every number is measured per language.

## Results

Measured 2026-12-20, 80 edges across 40 frames:

- movingday, 20 frames (5 screens x 2 stores x 2 languages): 0 failures.
- emergencybinder, 20 frames: 0 failures.

Both sets are accepted on that evidence.
