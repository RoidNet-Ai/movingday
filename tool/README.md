# Where the capture harness went

The two capture harnesses that lived here, `cap_en_test.dart` and
`cap_ar_test.dart`, are gone. The store set's captures come from
`test/store_shots_test.dart`, and the kit that renders them from those captures
is in `store/screenshots/tools` (`render.py`, `set_config.py`, `framelib.py`,
`canvas2.py`), with `MEASUREMENTS.md` beside them for how a cut is judged.

    flutter test --dart-define=CAPTURE_MODE=true test/store_shots_test.dart
    python3 store/screenshots/tools/render.py --out out

## Why the old pair existed, and why it does not any more

Each old file carried this note at the top:

> One language per file on purpose: on Flutter 3.50.3 the second widget test in
> a file hangs, so a file that renders both languages never finishes.

That hang was a deadlock, not a language limit. `RepaintBoundary.toImage` taken
on the test clock while an animation is running blocks the raster thread waiting
for a frame the fake clock will never advance, so the test never returns. The
workaround split the harness in two, one language per file, and the hang
followed the second test in either file.

The fix is `tester.runAsync`, which runs the capture on the real event loop
instead of the fake one, so the frame the raster thread is waiting for can
actually arrive. `test/store_shots_test.dart` wraps every `toImage` in it and
renders both languages from one file, which is why the pair here is redundant.

Two other things the old harnesses got right and the new one keeps: fonts are
resolved from `FLUTTER_ROOT` rather than a hardcoded SDK path, and a missing
font is a skipped capture rather than a red suite.
