import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/theme.dart';
import '../data/store.dart';
import 'record_detail.dart';
import 'summary_page.dart';
import '../ui/record_editor.dart';
import 'widgets.dart';

/// The moving timeline: every box against the date it is needed, in the order
/// the days arrive, so the next thing to do is always the thing at the top.
class ExtraPage extends StatelessWidget {
  const ExtraPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final arabic = c.arabic;
    final records = c.sortedRecords;
    final dateField = c.spec.record.dateField;

    final now = clock.now();
    final today = DateTime(now.year, now.month, now.day);
    final week = today.add(const Duration(days: 7));

    final overdue = <Map<String, dynamic>>[];
    final thisWeek = <Map<String, dynamic>>[];
    // Later is split by week. One "later" section meant a move six weeks out put
    // every row in it, so the page had a single section, nothing to scroll and
    // no sense of the range before the move - which is the one thing a timeline
    // is for.
    final laterNext = <Map<String, dynamic>>[];
    final laterAfter = <Map<String, dynamic>>[];
    final laterRest = <Map<String, dynamic>>[];
    final undated = <Map<String, dynamic>>[];
    var delivered = 0;

    for (final r in records) {
      if ('${r['status'] ?? ''}' == 'delivered') delivered++;
      final date = parseDate(r[dateField]);
      if (date == null) {
        undated.add(r);
        continue;
      }
      final day = DateTime(date.year, date.month, date.day);
      if (day.isBefore(today)) {
        if ('${r['status'] ?? ''}' != 'delivered') overdue.add(r);
      } else if (!day.isAfter(week)) {
        thisWeek.add(r);
      } else {
        switch (laterWeekBucket(day, today)) {
          case 0:
            laterNext.add(r);
          case 1:
            laterAfter.add(r);
          default:
            laterRest.add(r);
        }
      }
    }

    int byDate(Map<String, dynamic> a, Map<String, dynamic> b) {
      final da = parseDate(a[dateField]) ?? DateTime(9999);
      final db = parseDate(b[dateField]) ?? DateTime(9999);
      return da.compareTo(db);
    }

    Widget bucket(String title, List<Map<String, dynamic>> rows) {
      if (rows.isEmpty) return const SizedBox.shrink();
      final sorted = [...rows]..sort(byDate);
      // Whole rows only: a bucket shows at most eight, and the rest are named
      // rather than sliced by the edge of the card. Eight rather than five
      // because the page is a list of what is coming, and five boxes a group
      // is a page that ends two thirds down a tablet with nothing wrong with it.
      final shown = sorted.take(8).toList();
      final hidden = sorted.length - shown.length;
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(title, style: theme.textTheme.titleMedium),
                  ),
                  Pill(text: '${rows.length}', tone: PillTone.quiet),
                ],
              ),
              const SizedBox(height: 4),
              for (final r in shown)
                InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RecordDetailPage(record: r),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${r[c.spec.record.titleField] ?? ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _dateLine(c, r, dateField),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: p.inkSoft),
                        ),
                      ],
                    ),
                  ),
                ),
              if (hidden > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    s.t('tlMore', {'n': '$hidden'}),
                    style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const RecordEditorPage()),
        ),
        icon: const Icon(Icons.add),
        label: Text(s.t('addRecord')),
      ),
      body: Padding(
        padding: const EdgeInsets.only(bottom: 92),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            PageHeader(kicker: c.spec.nameShort(arabic), title: s.t('tlTitle')),
            const SizedBox(height: 6),
            Text(s.t('tlBody'), style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            const SummaryLinkCard(),
            const SizedBox(height: 16),
            if (records.isEmpty)
              SectionCard(
                child: EmptyState(
                  title: s.t('tlEmpty'),
                  body: s.t('tlBody'),
                  icon: Icons.event_note_outlined,
                ),
              )
            else ...[
              SectionCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Figure(
                        value: '${thisWeek.length}',
                        label: s.t('tlThisWeek'),
                        size: 24,
                      ),
                    ),
                    Expanded(
                      child: Figure(
                        value: '${overdue.length}',
                        label: s.t('tlOverdue'),
                        color: overdue.isEmpty ? p.ink : p.accent,
                        size: 24,
                      ),
                    ),
                    Expanded(
                      child: Figure(
                        value: '$delivered',
                        label: s.t('tlDelivered'),
                        color: p.inkSoft,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              bucket(s.t('tlOverdue'), overdue),
              bucket(s.t('tlThisWeek'), thisWeek),
              bucket(s.t('tlNextWeek'), laterNext),
              bucket(s.t('tlWeekAfter'), laterAfter),
              bucket(s.t('tlLater'), laterRest),
              bucket(s.t('tlNoDate'), undated),
            ],
          ],
        ),
      ),
    );
  }
}

/// Which of the later sections a row belongs to: 0 for the week after this one,
/// 1 for the week after that, 2 for everything further out.
///
/// This is the whole of the horizon fix, in one place a test can call: before
/// it, every row past today+7 landed in the same section whatever its date.
int laterWeekBucket(DateTime day, DateTime today) {
  final days = DateTime(day.year, day.month, day.day)
      .difference(DateTime(today.year, today.month, today.day))
      .inDays;
  if (days <= 14) return 0;
  if (days <= 21) return 1;
  return 2;
}

String _dateLine(
  AppController c,
  Map<String, dynamic> record,
  String dateField,
) {
  final date = parseDate(record[dateField]);
  final room = '${record[c.spec.record.groupField] ?? ''}'.trim();
  final status = '${record['status'] ?? ''}'.trim();
  final parts = <String>[];
  if (date != null) parts.add(formatDate(date, c.arabic));
  if (room.isNotEmpty) parts.add(_optionLabel(c, c.spec.record.groupField, room));
  if (status.isNotEmpty) {
    parts.add(_optionLabel(c, 'status', status));
  }
  return parts.join(' · ');
}

String _optionLabel(AppController c, String fieldId, String optionId) {
  final field = c.spec.field(fieldId);
  if (field == null) return optionId;
  for (final option in field.options) {
    if (option.id == optionId) return option.label(c.arabic);
  }
  return optionId;
}
