# Competitors, gaps, and the price we chose

Checked on 30 December 2026. Every number here was read from the source named
beside it, and the keyword volumes came from Muhammad's own tool at
keywords.roidnet.com (Google Ads data, US, English, December 2026).

## What the market actually is

"Moving app" is three products sold as one idea:

1. a dated checklist (eight weeks out to moving day),
2. a box inventory (what is in box 23, and which room it belongs to),
3. a logistics concierge (utilities, address changes, mail forwarding).

Almost every app does one of them. The comparison at box-track.com says it in
its own words: "the one thing none of them track" is the box inventory, and the
checklist apps are "glorified checklists". The inventory apps have no dated
plan. A household ends up with two apps, or with a spreadsheet.

## The competitors and their prices

| App | Free tier | Paid | What it is |
| --- | --- | --- | --- |
| BoxBuddy (boxbuddy.tech/app, /faq) | 10 boxes, 2 photos per box | $19.99/yr Individual, $29.99/yr Family (5 people, 1,000 boxes) | Box inventory, QR labels, voice dictation. No dated checklist. |
| Box'd (App Store, id6757863480) | 5 boxes | $7.99/month, $39.99/year, $19.99 one-time 3-month pass | Box inventory with QR labels and voice. iPhone only. No checklist. |
| BoxTrack (box-track.com/pricing) | 3 boxes / 10 things | $2/mo billed yearly ($24/yr) up to $120/yr | Box inventory, photo scan, QR labels, delivery check-in. No checklist. |
| MoveMyBox (App Store, id6770643944) | free + in-app purchases | subscription for limits | Boxes, rooms, storage units, QR labels, CSV/PDF. No checklist. |
| Sortly (sortly.com/pricing; Capterra, ITQlick) | 100 items, 1 user | $49/month Advanced, up to $299/month | Business inventory tool. Priced like one; not a moving app. |
| MoveAdvisor (App Store id1056650742, Play) | free | free (lead generation for moving companies) | Dated checklist, AI photo inventory, mover quotes. The checklist half is free and good. |
| Pro Moving Planner (App Store id634108509) | — | $1.99 + in-app purchases | Dated checklist. 70.4% of its written US reviews are negative (appshunter.io). |
| Intellist (intellist.app) | free to start | subscription for groups | Checklist + box lists + NFC tags. |

## What people complain about, repeatedly

From the written reviews and the roundups above:

1. **"Moving apps are a short-term thing and should be a one-time purchase."**
   The single most repeated complaint. One reviewer paid $1.99 and asked for a
   refund on the principle. Another: "I have a subscription that expires in six
   months... I really hate subscriptions." A third could not find the
   subscription to cancel it at all.
2. **Family sharing charged per person.** "It has a family sharing feature, but
   each family member needs to pay for the app... I don't want to pay four
   times."
3. **Bugs that lose the plan.** "It keeps checking off items that I haven't
   done." "If you change the default timelines the done button disappears and
   you can't get out of the page." "When you put in your moving date it should
   update all the timeline dates... the timelines go back to 2016." "Crashes
   whenever I try to log in."
4. **Not intuitive, and support that does not help.** "Support asked for my
   username and password." "It goes to an ad." "Too complicated... I copied it
   into iOS reminders instead."
5. **Machine-translated languages nobody checked**, and US-dollar-only pricing
   outside the US.
6. **Two apps for one job** (checklist in one, boxes in another) - the whole
   structure of the category.
7. **No money view.** "Not intuitive enough! Don't know if there is a simple
   button to track all cost associated with the move."
8. **Online-only apps fail exactly when they are needed** - no signal in the new
   flat on day one, one bar in the garage while packing.

## Where our app wins, one gap at a time

| Their gap | What movingday does |
| --- | --- |
| Checklist and box inventory are separate products | One app: dated checklist counted back from the move date, and the box list with contents, room, value and status |
| Free tiers stop at 3-10 boxes | 25 boxes free, every checklist task free, search free, the timeline free |
| Only subscriptions, and people resent them | A real one-time lifetime unlock beside the subscriptions, priced below a year of the others |
| Per-person family charges | Nothing to invite and nothing per person: the app is on the phone, offline, with no account |
| Bugs that silently change the plan | Every box and task is editable and deletable, always, and the app says so on the first run |
| No money view | Each box carries a value; the list totals by room and the report prints the total |
| No labels without a paid plan elsewhere | Printable label sheet included in Pro |
| Machine-translated Arabic | Written Arabic and English, Latin digits in both, RTL first-class |
| Needs a connection | Works offline, no account, nothing uploaded |

## Keywords (Google Ads volumes, US, via keywords.roidnet.com, 30 Dec 2026)

| Keyword | Monthly volume | Competition |
| --- | --- | --- |
| moving boxes | 135,000 | HIGH |
| packing list | 40,500 | HIGH (mostly travel) |
| moving checklist | 12,100 | HIGH (index 75) |
| moving app | 4,400 | LOW |
| home inventory application | 1,000 | LOW |
| moving box labels | 720 | HIGH |
| moving planner | 590 | MEDIUM |
| box labels | 590 | HIGH |
| home inventory | 480 | LOW |
| relocation planner | 210 | LOW |
| moving inventory | 140 | LOW |
| box inventory | 140 | HIGH, CPC $5.02 (commercial intent) |
| moving out planner | 110 | LOW |

Arabic seeds were thin in the same tool: «صناديق نقل» 50/month, «قائمة نقل»
under 10. That is a search-volume fact, not a demand fact: the Arabic store
listing still gets written for the words people use («قائمة نقل»، «صناديق»،
«نقل الأثاث»), because the Arabic market buys on the store page, not on a
keyword tool.

ASO consequences, applied in the store copy:

- Name (30 characters): **Moving Day: Checklist & Boxes** - carries "moving",
  "checklist", "boxes".
- Apple subtitle (30): **Box inventory, labels & tasks** - carries the low
  competition "box inventory".
- Play short description (80) leads with "moving checklist" and "box inventory".

## The price, and why this price

The job lasts about eight weeks and then the record is kept. Three facts decide
the shape:

- The cheapest serious competitor for the box half is BoxTrack at $24/year;
  BoxBuddy is $19.99/year and Box'd is $39.99/year. None of them has the dated
  checklist.
- The cheapest serious competitor for the checklist half is free (MoveAdvisor),
  which is why a checklist alone cannot be sold.
- The loudest complaint in the category is being rented an app for a two-month
  job.

So:

| Product | Price | Why |
| --- | --- | --- |
| `pro_yearly` | **$14.99 / year** | Under every paid competitor while carrying both halves. This is the headline "best value" price. |
| `pro_monthly` | **$3.99 / month** | For a single move that starts next week. Two months of it still costs less than Box'd's yearly. |
| `pro_lifetime` | **$24.99 once** | The answer to the category's loudest complaint. Cheaper than Box'd's 3-month pass ($19.99) plus one month ($7.99), and it never renews. |
| `pro_yrdisc` (welcome offer) | **$9.99 first year** | The discount behind the first paywall: a real product at a real store price, not a painted number. |
| `pro_lifetime_discount` (welcome offer) | **$19.99 once** | The second line of the same offer. |

Free tier: 25 boxes, every checklist task, search, the timeline, in-app ads.
Pro: unlimited boxes, printable labels, the full PDF report, no ads.

Nothing here is cheapest-for-the-sake-of-it: the yearly is under the market
because the product does both jobs, and the lifetime exists because the market
told us in its reviews that a subscription for a two-month job is the thing
people hate most.
