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

  static const String _androidDefine = String.fromEnvironment('RC_ANDROID_KEY');
  static const String _iosDefine = String.fromEnvironment('RC_IOS_KEY');

  static String get revenueCatApiKeyAndroid => _androidDefine.trim();
  static String get revenueCatApiKeyIos => _iosDefine.trim();

  static String get revenueCatApiKey => defaultTargetPlatform == TargetPlatform.iOS
      ? revenueCatApiKeyIos
      : revenueCatApiKeyAndroid;
}
