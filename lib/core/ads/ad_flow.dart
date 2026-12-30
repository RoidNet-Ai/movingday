import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../billing.dart';
import 'ad_config.dart';
import 'ads_init.dart';

/// The full-screen ads this app shows, and the rules that keep them from
/// becoming the app.
///
/// Three placements live here: the interstitial at a natural break, the
/// app-open ad when the person comes back to the app, and the rewarded ad that
/// buys more free boxes. Every one of them is skipped when ads are not ready,
/// when the person owns Pro, or in a capture build, and every one asks for
/// non-personalised ads only, so the store listing's "no tracking" promise
/// stays true.
///
/// Frequency is capped in this one place: an interstitial needs a real break
/// and [minGap] between shows, and an app-open ad needs [openGap] since the
/// last one. Without the caps a person editing six boxes sees six ads.
class AdFlow {
  AdFlow._();

  static const Duration minGap = Duration(seconds: 45);
  static const Duration openGap = Duration(minutes: 10);

  static DateTime? _lastInterstitial;
  static DateTime? _lastOpen;
  static bool _showing = false;

  /// Counts natural breaks, so the first one is free and the second one is the
  /// first that may carry an ad.
  static int _breaks = 0;

  static bool get _allowed =>
      !AdConfig.captureMode && AdsInit.adsReady.value && !Billing.isPro.value;

  static bool get _busy => _showing;

  static void _stamp(void Function(DateTime) set) => set(clock.now());

  /// A natural break: a box saved, a chapter finished, a report shared. Shows
  /// an interstitial only if one is allowed and the gap has passed.
  static Future<void> atBreak() async {
    _breaks++;
    if (_breaks % 2 != 0) return;
    await interstitial();
  }

  static Future<void> interstitial() async {
    if (!_allowed || _busy) return;
    final last = _lastInterstitial;
    if (last != null && clock.now().difference(last) < minGap) return;
    final id = AdConfig.interstitialUnitId;
    if (id.isEmpty) return;
    _showing = true;
    final done = Completer<void>();
    InterstitialAd.load(
      adUnitId: id,
      request: AdConfig.nonPersonalized,
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _stamp((v) => _lastInterstitial = v);
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              if (!done.isCompleted) done.complete();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              if (!done.isCompleted) done.complete();
            },
          );
          debugPrint('Ads: interstitial shown');
          ad.show();
        },
        onAdFailedToLoad: (error) {
          debugPrint('Ads: interstitial failed ${error.code}');
          if (!done.isCompleted) done.complete();
        },
      ),
    );
    await done.future.timeout(const Duration(seconds: 20), onTimeout: () {});
    _showing = false;
  }

  /// Called when the app comes back from the background.
  static Future<void> onResume() async {
    if (!_allowed || _busy) return;
    final last = _lastOpen;
    if (last != null && clock.now().difference(last) < openGap) return;
    final id = AdConfig.appOpenUnitId;
    if (id.isEmpty) return;
    _showing = true;
    final done = Completer<void>();
    AppOpenAd.load(
      adUnitId: id,
      request: AdConfig.nonPersonalized,
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _stamp((v) => _lastOpen = v);
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              if (!done.isCompleted) done.complete();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              if (!done.isCompleted) done.complete();
            },
          );
          debugPrint('Ads: app open shown');
          ad.show();
        },
        onAdFailedToLoad: (error) {
          debugPrint('Ads: app open failed ${error.code}');
          if (!done.isCompleted) done.complete();
        },
      ),
    );
    await done.future.timeout(const Duration(seconds: 20), onTimeout: () {});
    _showing = false;
  }

  /// The rewarded ad behind the "more free boxes" offer. Resolves true only
  /// when the reward was actually earned, so the caller never grants boxes for
  /// an ad that failed to show.
  static Future<bool> rewarded() async {
    if (!_allowed || _busy) return false;
    final id = AdConfig.rewardedUnitId;
    if (id.isEmpty) return false;
    _showing = true;
    final done = Completer<bool>();
    RewardedAd.load(
      adUnitId: id,
      request: AdConfig.nonPersonalized,
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          var earned = false;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              if (!done.isCompleted) done.complete(earned);
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              if (!done.isCompleted) done.complete(earned);
            },
          );
          ad.show(onUserEarnedReward: (ad, reward) {
            earned = true;
            debugPrint('Ads: reward earned');
          });
        },
        onAdFailedToLoad: (error) {
          debugPrint('Ads: rewarded failed ${error.code}');
          if (!done.isCompleted) done.complete(false);
        },
      ),
    );
    final earned = await done.future
        .timeout(const Duration(seconds: 40), onTimeout: () => false);
    _showing = false;
    return earned;
  }
}
