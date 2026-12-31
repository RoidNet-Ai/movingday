import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/ads/ad_flow.dart';
import '../core/ads/inline_ad_card.dart';
import '../core/billing.dart';
import '../core/theme.dart';
import '../data/store.dart';
import '../report/export.dart';
import 'paywall.dart';
import 'record_detail.dart';
import 'record_editor.dart';
import 'record_view.dart';
import 'widgets.dart';

class RecordsPage extends StatefulWidget {
  const RecordsPage({super.key});

  @override
  State<RecordsPage> createState() => _RecordsPageState();
}

class _RecordsPageState extends State<RecordsPage> {
  String _query = '';
  String _filter = 'all';
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);

    final choiceField = c.spec.fields.where((f) => f.isChoice).firstOrNull;
    final all = c.sortedRecords;
    final filtered = all.where((record) {
      if (_filter != 'all' && choiceField != null) {
        if ('${record[choiceField.id] ?? ''}' != _filter) return false;
      }
      if (_query.trim().isEmpty) return true;
      final needle = _query.trim().toLowerCase();
      for (final field in c.spec.fields) {
        final value = '${record[field.id] ?? ''}'.toLowerCase();
        if (value.contains(needle)) return true;
        // A choice stores an id and shows a word. Searching for the word the
        // screen prints is what a person does, so the label is matched too -
        // otherwise typing "kitchen" finds nothing and the app looks broken.
        if (field.isChoice) {
          final label = c.spec.choiceText(field.id, '${record[field.id] ?? ''}', c.arabic);
          if (label.toLowerCase().contains(needle)) return true;
        }
      }
      return false;
    }).toList();

    final total = filtered.fold<num>(0, (sum, r) => sum + c.amountOf(r));
    // Committed money is what counts; pending money is real but not yet part of
    // the total, which is the promise a ledger makes. With no commit field the
    // two are the same and nothing changes.
    final commitField = c.spec.record.commitField;
    final committed = commitField.isEmpty
        ? total
        : filtered
            .where((r) => r[commitField] == true)
            .fold<num>(0, (sum, r) => sum + c.amountOf(r));
    final pending = total - committed;
    final hasMoney = c.spec.record.amountField.isNotEmpty && !c.hideValues;

    Future<void> labels() async {
      if (Billing.isPro.value == false) {
        await showPaywall(context);
        return;
      }
      setState(() => _busy = true);
      try {
        final file = await buildLabelSheet(c, filtered);
        if (file == null) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(s.t('exportFailed'))),
          );
          return;
        }
        await shareFile(file, subject: c.spec.name(c.arabic));
        await AdFlow.atBreak();
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    }

    Future<void> export({required bool pdf}) async {
      setState(() => _busy = true);
      try {
        final file = pdf ? await buildPdfReport(c, filtered) : await buildCsvReport(c, filtered);
        if (file == null) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(s.t('exportFailed'))),
          );
          return;
        }
        await shareFile(file, subject: c.spec.name(c.arabic));
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () async {
          final navigator = Navigator.of(context);
          if (c.atFreeLimit) {
            await showPaywall(context);
            return;
          }
          await navigator.push(
            MaterialPageRoute<void>(builder: (_) => const RecordEditorPage()),
          );
        },
        icon: const Icon(Icons.add),
        label: Text(s.t('addRecord')),
      ),
      body: fabSafeBody(Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              children: [
                PageHeader(
                  kicker: s.t('yourRecords'),
                  title: s.t('tabRecords'),
                  trailing: Pill(
                    text: s.tn('recordsCount', all.length),
                    tone: PillTone.quiet,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  Billing.isPro.value
                      ? s.t('planPro')
                      : s.t('planFree', {
                          'used': '${all.length}',
                          'limit': '${c.freeLimit}',
                        }),
                  style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
                ),
                const SizedBox(height: 14),
                TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: s.t('searchHint'),
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 12),
                if (choiceField != null)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _FilterChip(
                        label: s.t('filterAll'),
                        selected: _filter == 'all',
                        onTap: () => setState(() => _filter = 'all'),
                      ),
                      for (final option in choiceField.options)
                        _FilterChip(
                          label: option.label(c.arabic),
                          selected: _filter == option.id,
                          onTap: () => setState(() => _filter = option.id),
                        ),
                    ],
                  ),
                const SizedBox(height: 14),
                if (hasMoney && filtered.isNotEmpty)
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Figure(
                                value: formatAmount(committed, c.currency,
                                    arabic: c.arabic),
                                label: s.t('total'),
                              ),
                            ),
                            Pill(
                              text: s.tn('recordsCount', filtered.length),
                              tone: PillTone.quiet,
                            ),
                          ],
                        ),
                        if (pending != 0) ...[
                          const SizedBox(height: 8),
                          Text(
                            s.t('pendingMoney', {
                              'amount': formatAmount(pending, c.currency,
                                  arabic: c.arabic),
                            }),
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: p.accent),
                          ),
                        ],
                      ],
                    ),
                  )
                else
                  SectionCard(
                    child: Figure(
                      value: '${filtered.length}',
                      label: s.t('yourRecords'),
                    ),
                  ),
                if (c.nearFreeLimit) ...[
                  const SizedBox(height: 14),
                  SectionCard(
                    title: s.t('moreBoxesTitle'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.t('moreBoxesBody'),
                            style: theme.textTheme.bodyMedium),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          onPressed: _busy
                              ? null
                              : () async {
                                  setState(() => _busy = true);
                                  final earned = await AdFlow.rewarded();
                                  if (earned) {
                                    await Billing.addBonusBoxes(5);
                                    if (mounted) setState(() {});
                                  }
                                  if (mounted) setState(() => _busy = false);
                                },
                          icon: const Icon(Icons.play_circle_outline, size: 20),
                          label: Text(s.t('moreBoxesCta')),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                if (filtered.isEmpty)
                  SectionCard(
                    child: EmptyState(
                      title: all.isEmpty ? s.t('noRecordsTitle') : s.t('searchEmpty'),
                      body: all.isEmpty
                          ? s.t('noRecordsBody')
                          : s.t('searchEmptyBody'),
                      icon: all.isEmpty ? Icons.inbox_outlined : Icons.search_off,
                    ),
                  )
                else
                  SectionCard(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Column(
                      children: [
                        for (final record in filtered)
                          RecordTile(
                            record: record,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => RecordDetailPage(record: record),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                if (filtered.length >= 4) ...[
                  const SizedBox(height: 6),
                  const InlineAdCard(),
                ],
                const SizedBox(height: 18),
                // Stacked, not side by side: at 320 dp with a raised text
                // scale two labels beside their icons overflowed the row by
                // nine pixels, and a button whose label is clipped is worse
                // than a button on its own line.
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => export(pdf: false),
                    icon: const Icon(Icons.table_chart_outlined, size: 20),
                    label: Text(s.t('exportCsv')),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => export(pdf: true),
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),
                    label: Text(s.t('exportPdf')),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _busy ? null : labels,
                  icon: const Icon(Icons.print_outlined, size: 20),
                  label: Text(s.t('printLabels')),
                ),
                if (hasMoney && c.records.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  SectionCard(
                    title: s.t('byGroup'),
                    child: Column(
                      children: [
                        for (final entry in c.groupTotals().entries)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _groupLabel(c, entry.key),
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ),
                                Text(
                                  formatAmount(entry.value, c.currency, arabic: c.arabic),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: p.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ));
  }
}

/// The words for a group total's key. The totals are keyed by what is stored -
/// an option id when the group is a choice - so this is the one place a key
/// becomes something to read, and an id with no option falls back to "None"
/// rather than printing itself.
String _groupLabel(AppController c, String key) {
  if (key.isEmpty) return c.strings.t('none');
  final label = c.spec.choiceText(c.spec.record.groupField, key, c.arabic);
  return label.isEmpty ? c.strings.t('none') : label;
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(AppScope.of(context).spec, theme.brightness);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? p.primary : p.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? p.primary : p.line),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: selected ? Colors.white : p.ink,
            ),
          ),
        ),
      ),
    );
  }
}
