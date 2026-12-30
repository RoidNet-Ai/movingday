import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/theme.dart';
import '../data/spec.dart';
import '../data/store.dart';
import 'record_editor.dart';
import 'record_view.dart';
import 'widgets.dart';

/// One box, read rather than typed.
///
/// Tapping a box used to open the editor, which is the wrong first answer for
/// the commonest question on moving day - "what is in this one, and where does
/// it go?" - because it puts a form in front of someone who only wants to look,
/// and every field in a form is a chance to change it by accident. This page
/// answers that question and offers Edit as the second thing, not the first.
class RecordDetailPage extends StatelessWidget {
  const RecordDetailPage({super.key, required this.record});

  final Map<String, dynamic> record;

  /// A field's value in the words this app uses, or empty when it holds nothing.
  String _value(AppController c, FieldSpec field, bool arabic) {
    final raw = record[field.id];
    if (raw == null) return '';
    if (field.isBool) return raw == true ? c.strings.t('yes') : c.strings.t('no');
    if (field.isChoice) {
      final label = c.spec.choiceText(field.id, '$raw', arabic);
      return label.isEmpty ? '$raw' : label;
    }
    if (field.isDate) {
      final date = parseDate(raw);
      if (date == null) return '';
      final due = dueLabel(c, record);
      final shown = formatDate(date, arabic);
      // The date is the fact; how near it is is the thing that changes what you
      // do today, so it rides beside the date rather than in a field of its own.
      return due.isEmpty ? shown : '$shown · $due';
    }
    final text = '$raw'.trim();
    if (text.isEmpty) return '';
    if (field.isNumber) {
      final unit = field.unit(arabic);
      return unit.isEmpty ? text : '$text $unit';
    }
    // A photo is a path on this phone. Printing the path is worse than printing
    // nothing, so the row says the field is there and keeps the path to itself.
    if (field.isPhoto) return c.strings.t('photoAdded');
    return text;
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final arabic = c.arabic;

    final rows = <Widget>[];
    for (final field in c.spec.fields) {
      final value = _value(c, field, arabic);
      if (value.isEmpty) continue;
      rows.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                field.label(arabic),
                style: theme.textTheme.bodyMedium?.copyWith(color: p.inkSoft),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      ));
    }

    final subtitle = recordSubtitle(c, record);

    return Scaffold(
      appBar: AppBar(title: Text(recordTitle(c, record))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          SectionCard(
            title: subtitle.isEmpty ? s.t('recordDetails') : subtitle,
            child: rows.isEmpty
                ? Text(s.t('notSet'), style: theme.textTheme.bodyMedium)
                : Column(children: rows),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => RecordEditorPage(record: record),
              ),
            ),
            icon: const Icon(Icons.edit_outlined),
            label: Text(s.t('editRecord')),
          ),
          const SizedBox(height: 10),
          Text(
            s.t('storedOnPhone'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
          ),
        ],
      ),
    );
  }
}
