import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/theme.dart';
import '../data/store.dart';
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

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final week = today.add(const Duration(days: 7));

    final overdue = <Map<String, dynamic>>[];
    final thisWeek = <Map<String, dynamic>>[];
    final later = <Map<String, dynamic>>[];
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
        later.add(r);
      }
    }

    Widget bucket(String title, List<Map<String, dynamic>> rows) {
      if (rows.isEmpty) return const SizedBox.shrink();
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
              for (final r in rows)
                FactRow(
                  label: '${r[c.spec.record.titleField] ?? ''}',
                  value: _dateLine(c, r, dateField),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RecordEditorPage(record: r),
                    ),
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
            PageHeader(kicker: c.spec.name(arabic), title: s.t('tlTitle')),
            const SizedBox(height: 6),
            Text(s.t('tlBody'), style: theme.textTheme.bodyMedium),
            const SizedBox(height: 18),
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
              bucket(s.t('tlLater'), later),
              bucket(s.t('tlNoDate'), undated),
            ],
          ],
        ),
      ),
    );
  }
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
