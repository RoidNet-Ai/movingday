# Store art kit

Two steps, always in this order:

1. **Capture.** `test/store_shots_test.dart` drives the real app and writes PNGs to
   `store/captures/` at 1170x2532, one file per screen per language:
   `{en,ar}_{home,library,records,records_b,chapter,profile,profile_b,signature,settings}.png`.
   Delete the old PNGs first, then:

   ```
   export PATH=$FLUTTER_ROOT/bin:$PATH
   flutter test --dart-define=CAPTURE_MODE=true test/store_shots_test.dart
   ```

   The writes are gated behind `CAPTURE_MODE`, so a plain `flutter test` never
   touches tracked images. One test per language:
   `--plain-name "capture en"` or `--plain-name "capture ar"`.

2. **Render.** `python3 render.py --out /tmp/eb-set` builds the App Store frames
   (1290x2796) and the Play frames (1080x1920) from those captures, plus the two
   graphics. Geometry and copy live in `set_config.py`; the frame list is `FRAMES`
   in `render.py`. Fonts are resolved from `FLUTTER_ROOT` and the app's own
   `assets/fonts`, never from a hardcoded path.

Nothing here paints a screen. Every frame is a real capture cropped into a device
card, and a frame built from no capture is not a frame.

## Cuts are per app, per store, per language

The card's window is two numbers per frame: `offset` (top, in capture pixels) and
`bottom`. Both are measured per app, per store **and per language**, because the
Arabic page runs taller than the English one: the same offset that lands in a
blank band in English lands inside Arabic text, and the Arabic frames get a
caption naming a screen the crop has already left.

Measure the blank bands instead of computing an offset. Scan each capture for
rows that hold nothing but paper and put the cut inside one of them, in that
language's own capture. A crop shorter than the card's floor leaves a blank paper
strip inside the device; a crop taller than the card's cap gets sliced by the
device edge at a place you did not choose.

## The crop's height decides the card's height

The card is built to the crop's aspect: `card_h = crop_h * (396/crop_w) * phone_scale`.
Past roughly 630 css px tall on App Store or 470 on Play, the phone is scaled up
to fill the frame's height and clipped sideways at the canvas edge - the frame
looks like a screen shot too close, with the card running off both sides. Shorten
the window or move its top down; do not just widen the crop.

## The graphics clip too

The feature and search graphics show the same capture on a smaller device, so
their visible window is set by the device, not by the crop: the search graphic
shows 1764 rows of the capture before its frame clips the rest. Pick the crop's
start so that the **clip** lands in a blank band (`start + 1764`), not so that the
crop's own bottom does. Cropping to a computed offset put the frame's edge through
the subtitle of the last row.

## Anything that touches the engine goes in `tester.runAsync`

`RepaintBoundary.toImage`, file writes and every other real Future inside a
widget test must be awaited inside `tester.runAsync`, because the fake-async zone
the test runs in will not let them complete. A capture taken on the test's own
clock while the app is animating deadlocks the raster thread: the first image is
written, the next call never returns, and the suite looks like a hang on the
second screen when the first one already landed. Wrapping the call takes ten
captures from 100 seconds to about 8. The same shape explains a real export
Future awaited straight inside `testWidgets`.

## Never derive a value from a tap position

Seed a field by setting the value the widget reports, not by tapping where that
value ought to be. A slider's 60% of its width is a different number in RTL than
in LTR, because the track mirrors with the reading direction; the same is true of
a row's index, a nav bar's slot and a segmented control's order. Tap-at-a-fraction
looks right in English and lands on a neighbouring field in Arabic, and the frame
then shows a score the app never held.

Drive the widget's own callback (`onChanged`, `onSelected`, a controller setter),
then read the value back off the widget and assert it before the capture is taken.
A seed that cannot be read back is an assumption about geometry, not a value.

This is the same family as the two instrument failures already written down here:
the tool could not see what it was measuring. The 1/2/3/4 test found it - flushes
1, sleep 2, mood 3, joints 4, seeded by tapping percentages. In Arabic, mood and
joint pain came out swapped and sleep agreed, because sleep was the only field
tapped at its middle, the one position a mirror leaves unchanged. The app was
correct in both languages. The harness was not.

## Never judge an Arabic string from a frame

A frame proves what rendered, not what the source says. At card size a ض whose
descender drops reads as a ي, and a final أ reads as an إ, so an imperative can
look like a first person verb and a right word can look wrong. Both mistakes
happened in one night, on rendered strings that were correct in the source, and
both cost a change to copy that was already right.

Read the source: grep the key, then print the code points. A string is a
sequence of numbers, and the numbers do not depend on a font, a scale or a
reader's eye.

    python3 - <<'PY'
    import re
    s = open('lib/core/l10n/strings.dart', encoding='utf-8').read()
    seg = re.search(r"'add_entry':\s*\{[^}]*\}", s).group(0)
    w = re.search(r"'ar':\s*'([^']*)'", seg).group(1)
    print(' '.join(f'{ord(c):04x}' for c in w))
    PY

This is the same rule as not calling a stale capture a defect, turned on the
reader: the picture is evidence about the picture, and the source is evidence
about the words.

## The nav bar mirrors

The bottom nav mirrors in RTL: index the nav taps from the leading edge of the
reading direction, not from the left. `final slot = arabic ? nav.length - 1 - i : i;`
Without it every Arabic capture is written as the wrong screen, and the frame
looks fine until someone reads the caption.

## Digits inside an Arabic sentence

A number split by spaces is laid out in the paragraph direction, so
`+90 532 000 00 00` came out with its groups in the wrong order. Seed phone
numbers as one unbroken run (`05320000000`), the way the app prints its own dates.
