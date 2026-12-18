# Moving Day: Checklist & Boxes

A moving checklist with dates plus a box inventory: what is in each box, which room it belongs to, and what it is worth. Works offline, Arabic and English.

يوم الانتقال: قائمة وصناديق

## What it is

Two things go wrong in every move: a task nobody wrote down, and a box nobody can identify. This app holds both. The checklist is dated by phase, the box list records what is inside each one and where it goes, and the totals tell you what the move is costing before the last van leaves.

## Build

```
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## Store identity

- Package: `com.roidnet.movingday`
- Repo: `movingday`
- Ads and purchases are wired but inert until their ids exist: an empty id means
  no ad is requested and billing stays unconfigured.
