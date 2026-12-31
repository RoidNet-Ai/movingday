import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/theme.dart';
import 'artwork.dart';

/// Three pages on the first run, each one a promise the app actually keeps.
class IntroPages extends StatefulWidget {
  const IntroPages({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<IntroPages> createState() => _IntroPagesState();
}

class _IntroPagesState extends State<IntroPages> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final arabic = c.arabic;

    // A tablet shows the same three promises with room to draw them. The
    // illustration is the only part that can grow without inventing anything,
    // and at phone height a tablet page is two thirds paper.
    final wide = MediaQuery.sizeOf(context).width > 600;

    final pages = [
      (s.t('intro1Title'), s.t('intro1Body')),
      (s.t('intro2Title'), s.t('intro2Body')),
      (s.t('intro3Title'), s.t('intro3Body')),
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: widget.onDone,
                  child: Text(s.t('introSkip')),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: pages.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) {
                    final page = pages[i];
                    // The illustration takes its share of the screen instead of
                    // a fixed height: a fixed one leaves a band of paper above
                    // it and another below on every device that is not exactly
                    // the size it was chosen for.
                    return LayoutBuilder(builder: (context, constraints) {
                      final art = (constraints.maxHeight * 0.60)
                          .clamp(260.0, wide ? 640.0 : 440.0);
                      return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        HeroArt(
                          motif: c.spec.motif,
                          height: art,
                          caption: c.spec.tagline(arabic),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          page.$1,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          page.$2,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: p.inkSoft,
                          ),
                        ),
                      ],
                      );
                    });
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    Container(
                      width: i == _index ? 22 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: i == _index ? p.primary : p.line,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () {
                  if (_index == pages.length - 1) {
                    widget.onDone();
                  } else {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOut,
                    );
                  }
                },
                child: Text(
                  _index == pages.length - 1 ? s.t('introStart') : s.t('introNext'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
