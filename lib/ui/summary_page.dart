import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/theme.dart';
import '../data/spec.dart';
import '../data/store.dart';
import 'record_detail.dart';
import 'widgets.dart';

/// Where the move stands: how long is left, how much is packed, how much of
/// the checklist is done, and the room-by-room picture underneath. Every other
/// screen answers one question about one thing; this is the one that answers
/// "am I on top of this" without scrolling a list.
class SummaryPage extends StatelessWidget {
  const SummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final arabic = c.arabic;

    // A tablet page has room for more than a phone page, and the page that
    // leaves its bottom third empty is the page that did not use it.
    final wide = MediaQuery.sizeOf(context).width > 600;

    final boxes = c.sortedRecords;
    final roomField = c.spec.record.groupField;
    final dateField = c.spec.record.dateField;

    // Delivered boxes against the total. Counting a box as "packed" once it
    // carries any state is true and useless: every box in a household this far
    // along carries one, so the bar is full on the day the move starts.
    // Nothing here reads a value, which is why this page has no money on it at
    // any point in the move.
    var delivered = 0;
    for (final box in boxes) {
      if ('${box['status'] ?? ''}'.trim() == 'delivered') delivered++;
    }

    final now = clock.now();
    final today = DateTime(now.year, now.month, now.day);
    final move = c.moveDate;
    final days = move == null
        ? null
        : DateTime(move.year, move.month, move.day).difference(today).inDays;

    final taskTotal = c.content.taskCount;
    final taskDone = c.totalDone;

    // Room by room, in the order the app lists rooms, and only the rooms that
    // hold something: an empty room is a row that says nothing.
    final rooms = <String, List<Map<String, dynamic>>>{};
    for (final box in boxes) {
      final room = '${box[roomField] ?? ''}'.trim();
      if (room.isEmpty) continue;
      rooms.putIfAbsent(room, () => []).add(box);
    }
    final roomOrder = <String>[
      if (roomField.isNotEmpty)
        for (final option in c.spec.field(roomField)?.options ?? const <OptionSpec>[])
          option.id,
    ];

    // The boxes that have already arrived. The page counts them at the top and
    // then never names one, so on a tablet the page ends with empty paper under
    // a number nobody can act on. A list of what is already in is the thing you
    // check against the van when one box is missing.
    final arrived = boxes
        .where((b) => '${b['status'] ?? ''}'.trim() == 'delivered')
        .toList()
      ..sort((a, b) => '${a[c.spec.record.titleField] ?? ''}'
          .compareTo('${b[c.spec.record.titleField] ?? ''}'));

    // The next boxes to move, in date order, undelivered first.
    final upcoming = boxes
        .where((b) => '${b['status'] ?? ''}'.trim() != 'delivered')
        .where((b) => parseDate(b[dateField]) != null)
        .toList()
      ..sort((a, b) => parseDate(a[dateField])!.compareTo(parseDate(b[dateField])!));

    String optionLabel(String fieldId, String id) {
      if (fieldId.isEmpty) return '';
      final label = c.spec.choiceText(fieldId, id, arabic);
      return label.isEmpty ? s.t('notSet') : label;
    }

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
        children: [
          PageHeader(
            kicker: c.spec.nameShort(arabic),
            title: s.t('summaryTitle'),
            subtitle: s.t('summaryIntro'),
            trailing: Pill(
              text: s.tn('boxesCount', boxes.length),
              tone: PillTone.quiet,
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Figure(
                        value: days == null
                            ? '—'
                            : (days < 0 ? '0' : '$days'),
                        label: s.t('daysToMove'),
                        color: p.primary,
                        size: wide ? 40 : 30,
                      ),
                    ),
                    Expanded(
                      child: Figure(
                        value: '${boxes.length}',
                        label: s.t('boxesCount'),
                        size: wide ? 40 : 30,
                      ),
                    ),
                    Expanded(
                      child: Figure(
                        value: '$taskDone',
                        label: s.t('tasksDoneLabel'),
                        size: wide ? 40 : 30,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Delivered, not "packed": every box in a household this far
                // along has been packed, so a packed bar is full on day one and
                // says nothing. How many have arrived is the number that moves.
                ProgressLine(
                  value: boxes.isEmpty ? 0 : delivered / boxes.length,
                ),
                const SizedBox(height: 8),
                Text(
                  s.t('ofTotal', {
                    'done': '$delivered',
                    'total': '${boxes.length}',
                    'what': s.t('deliveredCount'),
                  }),
                  style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
                ),
                if (taskTotal > 0) ...[
                  const SizedBox(height: 14),
                  ProgressLine(value: taskDone / taskTotal),
                  const SizedBox(height: 8),
                  Text(
                    s.t('ofTotal', {
                      'done': '$taskDone',
                      'total': '$taskTotal',
                      'what': s.t('tasksDoneLabel'),
                    }),
                    style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
                  ),
                ],
                if (move == null) ...[
                  const SizedBox(height: 12),
                  Text(
                    s.t('noMoveDate'),
                    style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
                  ),
                ],
              ],
            ),
          ),
          // Next up before the room list: the boxes with dates are what a
          // person acts on, and the list of rooms is the thing that can run
          // past the bottom of a screen without losing anything.
          if (upcoming.isNotEmpty) ...[
            const SizedBox(height: 16),
            SectionCard(
              title: s.t('nextUp'),
              child: Column(
                children: [
                  for (final box in upcoming.take(wide ? 8 : 4))
                    InkWell(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => RecordDetailPage(record: box),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${box[c.spec.record.titleField] ?? ''}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              formatDate(parseDate(box[dateField])!, arabic),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: p.inkSoft),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (rooms.isNotEmpty) ...[
            const SizedBox(height: 16),
            SectionCard(
              title: s.t('byRoom'),
              child: Column(
                children: [
                  for (final room in [
                    ...roomOrder.where(rooms.containsKey),
                    ...rooms.keys.where((r) => !roomOrder.contains(r)),
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // The count, not a bar. A household that has
                          // finished packing draws six full bars, which is true
                          // and tells nobody anything; the number of boxes in
                          // each room is the thing you act on when the van is
                          // outside.
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  optionLabel(roomField, room),
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                              Text(
                                s.tn('boxesCount', rooms[room]!.length),
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(color: p.inkSoft),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (wide && arrived.isNotEmpty) ...[
            const SizedBox(height: 16),
            SectionCard(
              title: s.t('deliveredBoxes'),
              child: Column(
                children: [
                  for (final box in arrived)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${box[c.spec.record.titleField] ?? ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            optionLabel(
                                roomField, '${box[roomField] ?? ''}'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: p.inkSoft),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (delivered > 0) ...[
            const SizedBox(height: 16),
            SectionCard(
              child: FactRow(
                label: s.t('deliveredCount'),
                value: s.tn('boxesCount', delivered),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The way in: one line on the timeline and one on the guide, so the summary
/// is reachable from where a person already is rather than from a menu.
class SummaryLinkCard extends StatelessWidget {
  const SummaryLinkCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    return SectionCard(
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const SummaryPage()),
        ),
        child: Row(
          children: [
            Icon(Icons.insights_outlined, size: 20, color: p.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.t('summaryTitle'), style: theme.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(s.t('summaryIntro'), style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: p.inkSoft),
          ],
        ),
      ),
    );
  }
}
