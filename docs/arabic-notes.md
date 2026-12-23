# Arabic notes

No change was made in this app.

## What was read

111 pairs were extracted into the review set and checked by rule - garbled
words, Latin letters inside Arabic, the same thing called two names, a sentence
that does not parse. Nothing failed. The pairs were also read against their
English where the rule check flagged them, and nothing there needed changing.

## How much was looked at

111 pairs out of 489 Arabic strings in this repo - about 23%. Everything
outside the pair set was not read. This file records what was read, not a clean
bill: an app can pass a rule check and still contain a sentence that is
grammatical, spelled correctly and wrong.

## For whoever comes next

Read the pair set end to end before trusting this file. The rule check is fast
and it catches the classes in the audit brief; it does not catch meaning drift
in a sentence that reads fine.

## The chapter prose read in full, 23 December 2026

All 199 Arabic strings in `assets/content.json` - 8 chapters, 47 items, every
title, subtitle and body - were read against their English in one pass.

Meaning defects: 0. The specifics that carry these chapters are all there and
right: the notice counted in whole months, the fifth added for furniture when
sizing the van, the number on the box matching the number in the app, the first
night's box that must not be loaded last, the four dates beating forty jobs, the
eight address changes in the order that hurts least.

One polish observation, not changed: pack, item 4, «غلّف القابل للكسر بعلامته»
for "Pack fragile things with their own label" reads as packing the label with
the object; «غلّف الأشياء القابلة للكسر وضع عليها علامتها» is the plainer
sentence. Nothing is lost in the current one.
