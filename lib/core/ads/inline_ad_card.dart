import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../billing.dart';
import '../theme.dart';
import '../../app.dart';
import 'ad_config.dart';
import 'ads_init.dart';

/// The ad that sits inside the box list, drawn as one more card in the list and
/// labelled "Ad" so nobody mistakes it for a box.
///
/// It is a real AdMob request with the app's own unit id, non-personalised like
/// every other request in the app. It collapses to nothing when the ad does not
/// fill, so the list never shows an empty box where an ad should have been, and
/// it disappears entirely for a Pro owner.
class InlineAdCard extends StatefulWidget {
  const InlineAdCard({super.key});

  @override
  State<InlineAdCard> createState() => _InlineAdCardState();
}

class _InlineAdCardState extends State<InlineAdCard> {
  BannerAd? _ad;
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

  void _onChange() {
    if (mounted) setState(() {});
  }

  void _onReady() {
    if (!mounted) return;
    if (!AdsInit.adsReady.value || Billing.isPro.value || _ad != null) return;
    final ad = BannerAd(
      size: AdSize.mediumRectangle,
      adUnitId: AdConfig.bannerUnitId,
      request: AdConfig.nonPersonalized,
      listener: BannerAdListener(
        onAdLoaded: (_) {
          debugPrint('Ads: inline loaded');
          if (!mounted) return;
          setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          if (!mounted) return;
          setState(() {
            _ad = null;
            _loaded = false;
          });
        },
      ),
    );
    _ad = ad;
    ad.load();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (ad == null || !_loaded || Billing.isPro.value) {
      return const SizedBox.shrink();
    }
    final c = AppScope.of(context);
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.line),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                c.strings.t('adLabel'),
                style: theme.textTheme.labelSmall?.copyWith(color: p.inkSoft),
              ),
              const SizedBox(height: 8),
              Center(
                child: SizedBox(
                  width: ad.size.width.toDouble(),
                  height: ad.size.height.toDouble(),
                  child: AdWidget(ad: ad),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
