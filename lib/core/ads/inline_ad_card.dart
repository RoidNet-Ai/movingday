import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../billing.dart';
import '../theme.dart';
import '../../app.dart';
import 'ad_config.dart';
import 'ads_init.dart';

/// The native ad inside the box list: a real native unit rendered by the
/// app's own MediaView factory (id "listTile"), labelled Ad, collapsing to
/// nothing when unfilled and hidden for Pro.
class InlineAdCard extends StatefulWidget {
  const InlineAdCard({super.key});
  @override
  State<InlineAdCard> createState() => _InlineAdCardState();
}

class _InlineAdCardState extends State<InlineAdCard> {
  NativeAd? _ad;
  bool _loaded = false;
  @override
  void initState() {
    super.initState();
    Billing.isPro.addListener(_onChange);
    AdsInit.adsReady.addListener(_onReady);
    _onReady();
  }
  @override
  void dispose() {
    Billing.isPro.removeListener(_onChange);
    AdsInit.adsReady.removeListener(_onReady);
    _ad?.dispose();
    super.dispose();
  }
  void _onChange() { if (mounted) setState(() {}); }
  void _onReady() {
    if (!mounted || !AdsInit.adsReady.value || Billing.isPro.value || _ad != null) return;
    if (!AdConfig.placementOn(AdConfig.nativeUnitId)) return;
    final ad = NativeAd(
      adUnitId: AdConfig.nativeUnitId,
      factoryId: 'listTile',
      request: AdConfig.nonPersonalized,
      listener: NativeAdListener(
        onAdLoaded: (_) {
          debugPrint('Ads: native loaded');
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          if (mounted) setState(() { _ad = null; _loaded = false; });
        },
      ),
    );
    _ad = ad;
    ad.load();
  }
  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (ad == null || !_loaded || Billing.isPro.value) return const SizedBox.shrink();
    final c = AppScope.of(context);
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: p.line)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.strings.t('adLabel'), style: theme.textTheme.labelSmall?.copyWith(color: p.inkSoft)),
            const SizedBox(height: 8),
            SizedBox(height: 320, child: AdWidget(ad: ad)),
          ]),
        ),
      ),
    );
  }
}
