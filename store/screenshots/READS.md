# Frame reads

One line per committed frame: path, who read it, the date, a one-word verdict, and the reason
where the verdict is not clean. A frame with no line here is UNREAD, not passed.

Verdicts: **clean** (both bands whole: the card's first row of text is whole and its last row is
whole with the surface closing), **continuing** (both bands whole, the surface running past the
bottom edge - a legitimate end, rule 15), **sliced** (a row, glyph or control with its bottom or
top taken off - a defect), **unread**.

Coverage: the two bands named in the `read` column, cut from the committed png and shown as a crop
scaled to 860px wide (0.65x for a phone frame) - enough to see a glyph or a control with its edge
taken off, not a 1:1 pixel read. The band between them was not read frame by frame; it is app
content between the composer's headline and the card's last row, and the gate measures its size. A
frame is clean *of the bands read*, which is what the column is for, so a later reader can audit
the claim rather than trust it.

Read against the committed files at 6b8ad22 (main, 26 Dec 08:57).

| frame | reader | date | read | verdict | note |
|---|---|---|---|---|---|
| app-store/ar/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, card closes above it |
| app-store/ar/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | card's rounded bottom closes above the edge, canvas under it |
| app-store/ar/03.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | card's rounded bottom closes above the edge, canvas under it |
| app-store/ar/04.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | card's rounded bottom closes above the edge, canvas under it |
| app-store/ar/05.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | card's rounded bottom closes above the edge, canvas under it |
| app-store/en/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | canvas to the edge, card closes above it |
| app-store/en/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | card's rounded bottom closes above the edge, canvas under it |
| app-store/en/03.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | last row whole ('Move the utilities and the address'), card closes above the edge |
| app-store/en/04.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | card's rounded bottom closes above the edge, canvas under it |
| app-store/en/05.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | card's rounded bottom closes above the edge, canvas under it |
| google-play/ar/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | tab bar whole (five tabs, selected pill on Box wall), card closes above the edge |
| google-play/ar/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | last row whole (Add button), card closes above the edge |
| google-play/ar/03.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | last row whole ('اكتب ما لن تأخذه'), card closes above the edge |
| google-play/ar/04.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | card's rounded bottom closes above the edge, canvas under it |
| google-play/ar/05.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | tab bar whole (five tabs, selected pill on Load), card closes above the edge |
| google-play/en/01.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | tab bar whole (five tabs, selected pill on Box wall), card closes above the edge |
| google-play/en/02.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | last row whole (Add button), card closes above the edge |
| google-play/en/03.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | last row whole ('List what you will not take'), card closes above the edge |
| google-play/en/04.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | card's rounded bottom closes above the edge, canvas under it |
| google-play/en/05.png | Instinct Agent | 2026-12-26 | card top 200px + card bottom 200px | clean | tab bar whole (five tabs, selected pill on Load), card closes above the edge |

Counts: 20 frames, 20 read, 20 clean, 0 continuing, 0 sliced, 0 unread.

Every frame ends inside the app's own brown canvas: the card closes above the bottom edge, and the
five frames that carry the tab bar close it above the edge with all five tabs whole in both
languages. Nothing runs past the edge, which is why there is no continuing row.

## Read at 1488f39, 31 December

Read against the committed files at 1488f39 (main), after PR 71 merged at 0807a8c and the two
tablet timeline frames were re-cut in f5fc5c0. This section covers what changed and what the
earlier read got wrong; the other 58 frames carry the 4a46651 read above, unchanged.

| frame | reader | date | read | verdict | note |
|---|---|---|---|---|---|
| app-store-ipad/en/06.png | independent reader | 2026-12-31 | card top, card bottom, band under the card | clean | card ends on the app's own bottom edge, the app's Add button is the last thing in it, band 20.1% |
| app-store-ipad/ar/06.png | independent reader | 2026-12-31 | card top, card bottom, band under the card | clean | same, band 20.1% |
| google-play/en/06.png | independent reader | 2026-12-31 | card top, card bottom, the row at the list's edge | **sliced, ships** | the "Later" card's fifth row (R-04, 9 Jan 2027, Bedroom, Packed) is split through its glyphs by the app's own list viewport; cream footer under it; crop is not the cause, card-bottom check 0.00% |
| google-play/ar/06.png | independent reader | 2026-12-31 | card top, card bottom, the row at the list's edge | **sliced, ships** | same row, same cause |

**The two tablet frames were mis-stated before this read, and the corrected numbers are these.**
The composition numbers quoted when they were re-cut (card 0.98 as tall as it is wide, band 19.0%)
were measured on the composed canvas before the frames were committed. The committed pixels measure
1.16 for the re-cut card against 1.47 for the other nine, and the band instrument reads 20.1%. The
direction and the fix both hold - the card was a fifth shorter than its true shape and now is not -
but a number quoted for a frame has to come from the file that ships, not from the intent behind it.

**The play frames ship and are not re-cut.** Section 15 says a row the app's own frame splits is the
app, and this is that case: the list viewport ends mid-row with the card's footer under it, so the
picture is honest about more content below. The earlier read called these two clean; that verdict is
superseded here. Next rebuild of this repo: scroll the list so a row boundary meets the viewport edge
before the shot, and the row stops being split at all.

Counts for this read: 2 frames re-read clean, 2 frames re-read carrying a sliced row that ships under
section 15, 58 frames carrying the 4a46651 read above.
