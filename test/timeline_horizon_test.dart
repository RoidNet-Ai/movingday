import 'package:flutter_test/flutter_test.dart';

import 'package:movingday/ui/extra_page.dart' show laterWeekBucket;

/// The timeline's horizon.
///
/// A move six weeks out used to put every row past today+7 into one "later"
/// section: the page had a single section, nothing to scroll, and no sense of
/// the range before the move. The fix splits later by week, and this is the
/// part of it that can be checked without a screen.
void main() {
  final today = DateTime(2027, 1, 5);

  test('a row inside the next week and the week after are separate sections', () {
    expect(laterWeekBucket(today.add(const Duration(days: 10)), today), 0);
    expect(laterWeekBucket(today.add(const Duration(days: 18)), today), 1);
  });

  test('a move six weeks out spreads across three later sections', () {
    final buckets = <int>{
      for (final days in [10, 12, 18, 20, 27, 35, 42])
        laterWeekBucket(today.add(Duration(days: days)), today),
    };
    expect(buckets, {0, 1, 2},
        reason: 'every row of a six-week move landed in one section before');
  });

  test('the section is decided by the day, not the time of day', () {
    expect(laterWeekBucket(DateTime(2027, 1, 19, 23, 59), today), 0);
    expect(laterWeekBucket(DateTime(2027, 1, 20, 0, 1), today), 1);
  });
}
