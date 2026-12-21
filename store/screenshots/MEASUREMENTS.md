
## movingday, app head 28d5a63 (captures in e1ed842)

Page background on this app is (246,241,232) and the card is (252,251,249).
Read the page background from a **known background pixel** - the capture's top
corners - never from the bottom rows: on this app the bottom rows are card, so a
detector that samples there calls row gaps inside a card "page gaps" and cuts
frames inside cards. That mistake cost a whole pass on frames 1 and 5.

Frame bottoms solved on the captures at 28d5a63 (content.json lost 262 lines
since the previous set, so the old bottoms were all inside cards):

  frame        apple en/ar   play en/ar
  home           1900/1800     1900/1800
  records_b      2248/2286     2248/2286
  chapter        2295/2220     1886/1820
  editor         2410/2412     1430/1434
  tools          1760/1510     1760/1510

Play has a hard crop limit: the frame shows about 1860 capture rows at most
(1080-wide canvas, 1170-wide capture). A bottom more than that below its offset
is clipped by the canvas, which slices the last row of text instead of ending in
a gap. That is what happened to play editor at 1990 before it moved to 1430.
