# Products and offerings, and the two open items

Written 2026-12-31 from a live read of App Store Connect and RevenueCat.

## What is in the stores

| Product | Google Play id | App Store id | Type | US price |
|---|---|---|---|---|
| Full year | `pro_yearly` (base plan `yearly`) | `com.roidnet.movingday.pro_yearly` | auto-renewable, 1 year, level 1 | 14.99 |
| Full month | `pro_monthly` (base plan `monthly`) | `com.roidnet.movingday.pro_monthly` | auto-renewable, 1 month, level 2 | 3.99 |
| Welcome year | `pro_yrdisc` (base plan `yearly-discount`) | `com.roidnet.movingday.pro_yrdisc` | auto-renewable, 1 year, level 1 | 9.99 |
| Lifetime | `pro_lifetime` | `com.roidnet.movingday.pro_lifetime` | one-time, non-consumable | 24.99 |
| Welcome lifetime | `pro_lifetime_discount` | `com.roidnet.movingday.pro_lifetime_discount` | one-time, non-consumable | 19.99 |

The App Store ids carry the bundle prefix because an Apple product identifier is
unique across the whole developer account, not just within the app. Google Play
keeps the bare id. The app's matcher accepts both shapes.

Every App Store product now carries a full price schedule: the United States
price is set by hand and the other 174 territories take the price point whose
proceeds match the United States proceeds, which is how Apple equalises.

## Open item 1: the duplicate Play product for the welcome year

RevenueCat holds two Play products for the welcome year, `pro_yrdisc:yearly` and
`pro_yrdisc:yearly-discount`. The `yearly_discount` package points at
`pro_yrdisc:yearly-discount`, which is the discount base plan; it used to point at
`pro_yrdisc:yearly`, the full-year one.

The duplicate is still in RevenueCat on purpose. Which base plan actually exists
in Play cannot be read right now: the `roidnet-ci` service account opens an edit
on the package but every product call returns 404 with an empty body, on reads
and on writes.

**The decision to make the moment Play is readable**, in this order:

1. Read the Play subscription `pro_yrdisc` and list its base plans.
2. Keep the RevenueCat product that matches a base plan that exists, delete the
   other one. Do not delete before step 1: removing the product Play actually
   serves breaks a live subscription.
3. Read the `yearly_discount` package back and confirm it still holds the kept
   product plus the App Store product.
4. Read the `pro` entitlement back and confirm it lists the kept product.

## Open item 2: the review screenshot for the welcome lifetime

`com.roidnet.movingday.pro_lifetime_discount` reads `MISSING_METADATA` in App
Store Connect: it has its localizations and its prices, and what it still wants
is the App Store review screenshot.

It has to be a real capture of the purchase screen, at one of the sizes Apple
accepts for an in-app purchase review screenshot (640x920, 640x960, 640x1136,
750x1334, 1242x2208 or 2208x1242). A drawn or composed stand-in is rejected and
costs a submission cycle.

Where it comes from: the phone trial. The release gate already puts the build in
Muhammad's hands before anything is submitted, and the purchase screen is one of
the things he sees, so one screenshot from that trial is the whole fix. The repo
has no capture of that screen and the capture lane does not reach it: it covers
home, timeline, boxes, records, search, settings and tools, and `en_wall`/`ar_wall`
are the box-wall feature, not the paywall. Do not go looking through
`store/captures` for it again.
