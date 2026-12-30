import 'package:flutter/foundation.dart';

/// What this app sells.
///
/// A move is a few weeks of work and then a record people keep, so the offer is
/// shaped like the job: a monthly for one move, a yearly that costs less than
/// the competitors charge for the same job, and a one-time lifetime unlock for
/// people who refuse to rent an app they will open twice. The discount offer
/// behind the first paywall is a real product too, not a painted number: its
/// price comes from the store like every other price on the screen.
///
/// The RevenueCat SDK key comes from the build (RC_ANDROID_KEY / RC_IOS_KEY,
/// the same defines the rest of the fleet uses). No key in this file: an empty
/// key leaves billing unconfigured, which fails closed.
class IapConfig {
  IapConfig._();

  static const String entitlementId = 'pro';
  static const String defaultOfferingId = 'default';

  /// The offer shown the moment the first paywall is closed. RevenueCat
  /// offerings are the only place a discounted product may live, so the
  /// discount screen reads this one and never invents a price.
  static const String discountOfferingId = 'welcome';

  /// Fleet naming: `pro_<period>` on Google Play (with the base plan after a
  /// colon), and the same id behind the bundle prefix on the App Store.
  static const String monthly = 'pro_monthly';
  static const String yearly = 'pro_yearly';
  static const String lifetime = 'pro_lifetime';

  /// The discount products, sold through the welcome offering only.
  static const String yearlyDiscount = 'pro_yrdisc';
  static const String lifetimeDiscount = 'pro_lifetime_discount';

  static const List<String> productIds = [yearly, monthly, lifetime];

  /// The prices this app is sold at, written down here as well as in the
  /// stores. A proof build with no store products shows these instead of an
  /// empty wall, and every one of them is labelled as the intended price until
  /// the store answers with the real one.
  static const Map<String, String> intendedPrices = {
    yearly: r'$14.99 / year',
    monthly: r'$3.99 / month',
    lifetime: r'$24.99 once',
    yearlyDiscount: r'$9.99 first year',
    lifetimeDiscount: r'$19.99 once',
  };

  static const String _androidDefine = String.fromEnvironment('RC_ANDROID_KEY');
  static const String _iosDefine = String.fromEnvironment('RC_IOS_KEY');

  /// The project's own Play public key. A RevenueCat public SDK key is meant to
  /// ship inside the app - it can only read offerings and start a purchase, and
  /// it is the identity the store receipts are checked against. It is here
  /// rather than in a secret so a release build cannot ship without it, which is
  /// exactly what the release preflight refuses to do. A define still wins, so
  /// a build can point at another project.
  static const String _androidPublicKey = 'goog_PvALxJCSKVYPOlQWGFUNJxDotog';

  static String get revenueCatApiKeyAndroid =>
      _androidDefine.trim().isNotEmpty ? _androidDefine.trim() : _androidPublicKey;
  static String get revenueCatApiKeyIos => _iosDefine.trim();

  static String get revenueCatApiKey => defaultTargetPlatform == TargetPlatform.iOS
      ? revenueCatApiKeyIos
      : revenueCatApiKeyAndroid;
}
