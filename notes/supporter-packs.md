# Supporter packs - how EpubUnum pays its way

Written 2026-12-13 (21:38 - 22:51) from a conversation with the owner
during ReaderWebOS's session. NOTHING IS BUILT: this note keeps the
model, the sums and the store rules read that evening, so a later
session can build it. Prices and rules were read on 2026-12-13 (the
sources at the end); they change - read them again before building.

## The model (the owner's)

- "I generally prefer a supporter status with bonuses such as a Discord
  and help with setting up your Private server. The public server is
  really only there so that there's some content on day-zero" (22:43).
- Ads were weighed first (22:38: "Apple+Android can have Ads for
  Pad/Phone - shown basically as a driver to buy a No-Ads add-on") and
  set aside for supporter status (below: ads suit a TV badly, and LG has
  no billing of its own).
- Steam: "I was thinking that there could be Achievements. The
  achievements would be optional supporter DLCs that provide nothing
  other than a badge saying you paid X to help out" (22:47). "Steam is
  mass market and covers all desktop platforms - the readers for those
  were first" (22:50).

So:

1. SUPPORTER STATUS LIVES ON THE READER'S ACCOUNT (the link site,
   link.epubunum.com - the account every reader already links to). Paid
   for once, by any route, it shows on every device: a badge (About, by
   the user's name), the Discord role, the help.
2. THE PERKS ARE OUTSIDE THE APPS: a Discord (a supporters' channel),
   help setting up a private BookManager. Nothing in a reader is locked
   behind it - every reader is whole without paying.
3. THE ROUTES, by where the user is:

| Where | Route | The cut (2026-12-13) |
|---|---|---|
| Desktop (Windows, macOS, Linux) | Steam supporter packs (DLC) | 30% |
| Phone, tablet | Apple / Google in-app "tip" | Apple 30% (15% small business - not checked) |
| Everyone, TVs included | the website: Stripe, or Patreon | Stripe about 6%; Patreon about 18% |

4. THE PUBLIC LIBRARY IS DAY-ZERO CONTENT, NOT THE SERVICE: most
   listening is from a user's own BookManager, which costs the project
   NOTHING to serve. The bill is the public library's alone.

## What it costs

### The stores' own fees (the owner, 22:22)

"I'm already in everyone apart from LG (and Samsung). Steam is a fixed
$100 per app and Apple is $100pa the rest are free or one-off fees."
Apple's $100 a year is about GBP 6.50 a month; Steam's is once. LG Seller
Lounge and Samsung's TV Seller Office: neither page read names a fee
(both are a sign-up; Samsung takes individuals, no registration number)
- CONFIRM when signing up.

### The public library on Cloudflare (R2 and Workers)

The library: about 25 GB, just over 50 public-domain books (the owner,
22:15). Its sound is served by the Worker at
https://public.libunum.com/slice (notes/Web-libraries.md).

- R2 Standard storage: $0.0185 per GB-month (up from $0.015 - new
  pay-as-you-go subscriptions from 2027-01-01, existing ones keep $0.015
  until 2027-03-15); free each month: 10 GB-month, 1 million Class A,
  10 million Class B operations. Class B (a read): $0.36 per million.
  EGRESS FREE. Infrequent Access: NOT for this (no free tier, $0.01 per
  GB read).
- Workers Paid: $5 a month minimum, 10 million requests and 30 million
  CPU ms included; then $0.30 per million requests, $0.02 per million CPU
  ms. Egress not charged.

25 GB alone: 15 GB over the free 10 = $0.23 - $0.28 a month.

5000 LISTENERS AT ONCE (the owner, 22:15), estimated - ASSUMED: sound of
about 64 kbps (29 MB an hour), the player asking for about 1 MB a
request, about 40 requests a listener-hour with the text; round the
clock = 3.65 million listener-hours, 146 million requests a month:

| | A month |
|---|---|
| R2 storage | $0.28 |
| R2 reads (136 M over the free 10 M) | $49 |
| Workers base and requests (136 M over 10 M) | $46 |
| Workers CPU (1 ms a request) | $2 |
| Egress (about 105 TB) | $0 |
| TOTAL | about $100 |

- 5000 as an evening's peak, an average nearer 1000: about $20 (mostly
  the $5).
- THE REQUEST'S SIZE IS THE LEVER: 256 KB a request is four times the
  requests - about $370 round the clock. Ask for large ranges.
- CACHING: 50 books, every listener on the same few files - Cloudflare's
  cache in front of R2 takes most reads off R2 (about $50 round the
  clock); the Worker is still run (and paid) for each request.
- A usage alert on the account, so a surge is seen before the bill.
- NOT CHECKED: Cloudflare's service terms for serving about 100 TB a
  month of audio - "egress free" is the price list, not the terms.

## Break-even

The monthly total with Apple's GBP 6.50 (hosting in GBP at about 0.79 to
the dollar):

| Load | Total | at GBP 5 net 4.70 (Stripe) | at GBP 5 net 4.10 (Patreon) |
|---|---|---|---|
| Typical (about 1000 at once) | about GBP 23 | 5 | 6 |
| 5000 at once, round the clock | about GBP 87 | 19 | 22 |
| The worst case (small requests) | about GBP 297 | 64 | 73 |

A couple of dozen supporters keep it at the owner's 5000; half a dozen
at an ordinary load. HIS TIME is the real cost - see "The help", below.

## The routes

### Steam - supporter packs (desktop)

- Supporter packs are a known thing on Steam and sell (a Steam
  researcher, GamesRadar: "supporter packs" make a lot of free money).
- GIVE EACH A TOKEN, as Valve's own examples do: Valve's Source mod FAQ
  allows a DLC that "unlocks a supporter skin for an in-game item,
  provided that it does not introduce a new item or change the in-game
  characteristics"; its DLC page lists "artbooks or wallpapers" as DLC
  that does not show up in the game. So each tier: a supporter badge in
  the reader, a reader theme or colour, wallpapers - never a feature.
- ACHIEVEMENTS FOR READING, free to everyone: the first book finished,
  10 hours listened, a book finished in Bedtime, 50 books. They show on
  a profile and in friends' feeds - free notice for a reading app.
  An achievement unlocked by owning a supporter DLC can be coded, but
  Valve's rules on achievements tied to a purchase were NOT READ - keep
  the paid part the badge.
- Each pack, owned, also sets the account's supporter status (the
  badge on the phone and TV, the Discord role).
- DLC on Steam is made from the base app's "All Associated Packages,
  DLC, Demos And Tools" > "Add New DLC" (Steamworks).

### Apple and Google - tips (phone, tablet)

- Apple 3.1.1: "Apps may use in-app purchase currencies to enable
  customers to 'tip' the developer or digital content providers in the
  app." 3.1.1(a): outside the United States storefront, an app and its
  metadata "may not include buttons, external links, or other calls to
  action that direct customers to purchasing mechanisms other than
  in-app purchase". SO: NO "Donate via the website" link in the iOS app
  (outside the US); a tip by in-app purchase, Apple's cut taken.
- 3.2.1(vii) (a gift from one user to another without in-app purchase -
  optional, 100% to the receiver, not tied to digital content) does not
  fit a developer's support.
- Apple's rule on honouring what was bought elsewhere (multiplatform
  services) - remembered, NOT READ: as remembered, allowed when the same
  thing is ALSO sold by in-app purchase. Read 3.1.3 before building.
- Google Play's rules: NOT READ.
- Ads with a No-ads purchase work on phones (the usual ad networks,
  in-app purchase) - set aside by the owner's model; if ever: never on a
  page being read aloud, never in Bedtime; UK consent and Apple's
  tracking prompt.

### The website - Stripe or Patreon (everyone; THE TV's ROUTE)

- Stripe (UK): 1.5% + 20p standard UK cards, 1.9% + 20p premium, 2.5% +
  20p EEA, 3.25% + 20p international (+ 2% if converted). Recurring
  (Stripe Billing): about 0.5% more (a third party's figure, not
  Stripe's page). GBP 5 a month from a UK card: about GBP 4.70 kept.
  Payment Links: a donation page with no code. A dispute: GBP 20.
- Patreon: a page published after 2025-08-04 pays 10% ("+ applicable
  fees and taxes") and processing (e.g. 2.9% + $0.30). GBP 5: about GBP
  4.10 kept; GBP 3: about GBP 2.30 (the fixed part bites - make GBP 5 the
  least tier). Through Patreon's iOS app Apple takes 30%. Patreon gives
  a Discord role to its patrons by itself - what its fee buys.
- Other donation sites (Ko-fi, GitHub Sponsors, Open Collective): NOT
  COMPARED.
- By the website, the project holds what Patreon would: INCOME TAX
  (donations to a person are income - an accountant's question), GDPR for
  supporters' details, refunds and disputes; NOT A CHARITY (no Gift Aid;
  never called charitable giving).

### TVs (LG, Samsung)

- LG: "The LG Billing Service for In-App Purchase is no longer
  provided. If you have decided to provide paid content in your app, we
  recommend using Paymentwall's solution" - a contract of its own, for
  one platform. No ad kit for webOS web apps was found (TV ads are video
  ads in video apps); a TV is watched from across the room, often to
  fall asleep to. Samsung has Samsung Checkout - its terms NOT READ.
- SO A TV READER SELLS NOTHING: it shows the account's status (a quiet
  "supported by listeners" line on the library, the badge on About) -
  support is bought on the website, a phone or Steam.

## The help (the owner's time)

Hosting is pennies; one-to-one help with a private server is hours:
- a written set-up guide for each server (Pi, Mac, Windows -
  bookmanagerd, BookManager), so most need no help;
- a supporters' channel on the Discord, where those who have set one up
  help the next, the owner for the hard ones;
- every rough edge taken off bookmanagerd and the admin program is a
  conversation fewer.

## Open - before building

- The link site: a supporter flag on the account, set by each route
  (a Steam DLC owned, an Apple / Google tip, a Stripe / Patreon payment)
  - Link-protocol.md first.
- Read: Apple 3.1.3 (multiplatform), Google Play's payments rules,
  Valve's achievements rules, Cloudflare's service terms at volume,
  Samsung Checkout; the LG / Samsung seller fees at sign-up.
- An accountant on the income; the GDPR notice.
- The tiers' amounts, the tokens (badges, themes, wallpapers), the
  achievements' list - the owner's.

## Sources (read 2026-12-13)

- Cloudflare R2 pricing: https://developers.cloudflare.com/r2/pricing/
- Cloudflare Workers pricing:
  https://developers.cloudflare.com/workers/platform/pricing/
- Stripe UK pricing: https://stripe.com/gb/pricing ,
  https://stripe.com/gb/payments/pricing ; Stripe Billing's 0.5%:
  https://www.airwallex.com/uk/blog/stripe-payment-fees-explained (a
  third party)
- Patreon: https://support.patreon.com/hc/en-us/articles/36426991446797
  (the standard 10% plan), https://www.patreon.com/posts/were-increasing-130695366 ,
  https://support.patreon.com/hc/en-us/articles/16733504643597-Pricing-FAQ
- Apple App Review Guidelines:
  https://developer.apple.com/app-store/review/guidelines/ (read to
  5.1.4; 3.1.3 not read)
- Steamworks DLC: https://partner.steamgames.com/doc/store/application/dlc ;
  the Source mod FAQ (a supporter skin):
  https://partner.steamgames.com/documentation/source_games ; supporter
  packs selling: https://www.gamesradar.com/games/that-is-an-usd11-000-gold-texture-steam-researcher-says-supporter-packs-make-a-lot-of-free-money-because-pc-gamers-love-to-spend-on-their-favorite-games/
- LG In-App Purchase:
  https://webostv.developer.lge.com/develop/guides/in-app-purchase ; LG
  Seller Lounge: https://webostv.developer.lge.com/distribute/app-ecosystem
- Samsung TV Seller Office membership:
  https://developer.samsung.com/tv-seller-office/guides/membership/becoming-seller-office-member.html ,
  https://developer.samsung.com/tv-seller-office/guides/membership/managing-seller-group.html
