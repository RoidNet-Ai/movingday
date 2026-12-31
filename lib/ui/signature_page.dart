import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';

import '../core/l10n.dart';
import '../data/store.dart';
import 'record_detail.dart';
import '../core/theme.dart';
import '../ui/extra_page.dart';
import '../ui/record_editor.dart';
import '../ui/widgets.dart';

/// The box wall: every box as a numbered tile in the colour of its state, so
/// "which boxes are still on the van" is one look instead of a search.
class SignaturePage extends StatelessWidget {
  const SignaturePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final arabic = c.arabic;

    final boxes = c.sortedRecords;
    final statusField = c.spec.field('status');
    final counts = <String, int>{};
    for (final box in boxes) {
      final id = '${box['status'] ?? ''}';
      counts[id] = (counts[id] ?? 0) + 1;
    }

    Color colorFor(String id) {
      switch (id) {
        case 'packed':
          return p.cardDeep;
        case 'loaded':
          return p.accentSoft;
        case 'delivered':
          return p.primary;
        case 'unpacked':
          return p.card;
        default:
          return p.cardDeep;
      }
    }

    String labelFor(String id) {
      if (statusField == null) return id;
      for (final option in statusField.options) {
        if (option.id == id) return option.label(arabic);
      }
      return id;
    }

    // A tile carries its state twice: in colour and in a mark that survives
    // colour blindness and a badly lit screen. The mark is the state's own
    // first letter, so it is correct in both languages without a second table.
    Color inkFor(String id) => id == 'delivered' ? p.card : p.ink;

    String markFor(String id) {
      final label = labelFor(id).trim();
      return label.isEmpty ? '?' : String.fromCharCode(label.runes.first);
    }

    final fragile = boxes.where((b) => b['fragile'] == true).length;
    // One state set: the spec's own status options, in their own order. The
    // legend, the counts and the tile colours all read from this list, so the
    // wall cannot promise a colour the tiles do not show.
    final states = statusField == null
        ? const ['packed', 'loaded', 'delivered', 'unpacked']
        : [for (final o in statusField.options) o.id];

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const RecordEditorPage()),
        ),
        icon: const Icon(Icons.add),
        label: Text(s.t('addRecord')),
      ),
      // The add button floats over the bottom of the screen, so the list keeps
      // 92 points clear for it - inside the list, not around it. Around it, the
      // list stopped 92 points above the navigation bar and the wall's last row
      // was clipped by that edge with an empty strip under it, which reads as a
      // broken screen in a store frame and looked the same in the app. The
      // reserve belongs at the end of the scroll, where it keeps the last card
      // above the button, and nowhere else.
      body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 92),
        children: [
          PageHeader(
            kicker: c.spec.name(arabic),
            title: s.t('boxWall'),
            trailing: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ExtraPage()),
              ),
              icon: const Icon(Icons.event_note_outlined, size: 18),
              label: Text(s.t('tlTab')),
            ),
          ),
          const SizedBox(height: 6),
          Text(s.t('boxWallBody'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          _MoveDateCard(boxCount: boxes.length),

          // The counts card is a tablet's luxury. On a phone it pushes the
          // last row of tiles past the bottom of the screen, and the legend
          // under the wall already counts every state it draws.
          if (MediaQuery.sizeOf(context).width > 600) ...[
            SectionCard(
              child: Row(
                children: [
                  Expanded(
                    child: Figure(
                      value: '${boxes.length}',
                      label: s.t('boxesCount'),
                      size: 26,
                    ),
                  ),
                  Expanded(
                    child: Figure(
                      value: '$fragile',
                      label: s.t('fragileCount'),
                      color: p.accent,
                      size: 26,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (boxes.isEmpty)
            SectionCard(
              child: EmptyState(
                title: s.t('homeEmptyTitle'),
                body: s.t('boxWallBody'),
                icon: Icons.inventory_2_outlined,
              ),
            )
          else
            // The tiles grow with the screen instead of staying 62 points on a
            // tablet, where they read as a row of stamps at the top of a sheet
            // of paper. Four to a row past 600 points, and the tile takes the
            // width it is given up to a size that still reads as a box on a
            // shelf rather than a button.
            LayoutBuilder(builder: (context, constraints) {
              final available = constraints.maxWidth;
              final columns = available >= 560 ? 4 : 5;
              // A tablet gets bigger tiles, not the same tiles on a wider
              // sheet: at 124 points a wall of twenty boxes is four rows at the
              // top of the page and two thirds of the card empty. The cap rises
              // with the width, and a box on a tablet is a box you could point
              // at from across the room.
              final cap = available >= 900 ? 200.0 : (available >= 560 ? 140.0 : 124.0);
              final tile = ((available - 8 * (columns - 1)) / columns)
                  .clamp(56.0, cap);
              return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < boxes.length; i++)
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => RecordDetailPage(record: boxes[i]),
                      ),
                    ),
                    child: Semantics(
                      label: '${i + 1} ${labelFor('${boxes[i]['status'] ?? ''}')}'
                          '${boxes[i]['fragile'] == true ? ' · ${s.t('fragileCount')}' : ''}',
                      button: true,
                      child: Container(
                        width: tile,
                        height: tile,
                        decoration: BoxDecoration(
                          color: colorFor('${boxes[i]['status'] ?? ''}'),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: p.line),
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              top: 2,
                              left: 5,
                              child: Text(
                                markFor('${boxes[i]['status'] ?? ''}'),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: inkFor('${boxes[i]['status'] ?? ''}'),
                                ),
                              ),
                            ),
                            Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '${i + 1}',
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      color: inkFor('${boxes[i]['status'] ?? ''}'),
                                    ),
                                  ),
                                  if (boxes[i]['fragile'] == true)
                                    Icon(Icons.warning_amber_rounded,
                                        size: 12, color: p.accent),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
              );
            }),
          const SizedBox(height: 18),
          // The key is a row of chips on the page itself, not a card of
          // stacked rows: four short labels fit on two lines, so the whole
          // key is readable at rest instead of being sliced by the fold. The
          // tiles carry their letters, so the key only has to name them.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final id in states)
                Container(
                  padding: const EdgeInsets.fromLTRB(5, 3, 9, 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: p.line),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colorFor(id),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: p.line),
                        ),
                        child: Text(
                          markFor(id),
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: inkFor(id),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(labelFor(id), style: theme.textTheme.bodySmall),
                      const SizedBox(width: 4),
                      Text(
                        '· ${counts[id] ?? 0}',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: p.inkSoft),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The date the move happens, and the days left to it. It is deliberately not
/// stored on a box: a move that slips is the normal case, and re-dating the
/// plan must not touch what has already been packed.
class _MoveDateCard extends StatefulWidget {
  const _MoveDateCard({required this.boxCount});

  final int boxCount;

  @override
  State<_MoveDateCard> createState() => _MoveDateCardState();
}

class _MoveDateCardState extends State<_MoveDateCard> {
  DateTime? _date;
  var _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _date = AppScope.of(context).moveDate;
      _loaded = true;
    }
  }

  Future<void> _pick() async {
    final now = clock.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now.add(const Duration(days: 30)),
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null) return;
    setState(() => _date = picked);
    await AppScope.of(context).setMoveDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final date = _date;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // A wrap, not a row: the label and the button share 248 dp inside
          // the card, and at a raised text scale the pair came out nine pixels
          // wider than the screen at 320 dp. A wrap puts the button on its own
          // line instead of pushing the card past the edge.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(s.t('moveDate'), style: theme.textTheme.labelLarge),
              TextButton(
                onPressed: _loaded ? _pick : null,
                child: Text(s.t(date == null ? 'setDate' : 'changeDate')),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (date == null)
            Text(
              s.t('dateKeepsBoxes'),
              style: theme.textTheme.bodySmall,
            )
          else ...[
            // Stacked rather than side by side: a full Arabic date and a
            // countdown in one row ellipsize the date, and a truncated date is
            // worse than no date.
            Figure(
              value: formatDate(date, c.arabic),
              label: s.t('moveDate'),
              size: 22,
            ),
            const SizedBox(height: 6),
            Figure(
              value: dueStateLabel(s, date, clock.now()),
              label: '${widget.boxCount} ${c.spec.record.many(c.arabic)}',
              size: 22,
              color: p.accent,
            ),
            const SizedBox(height: 6),
            Text(s.t('dateKeepsBoxes'), style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
