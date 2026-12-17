# App Store listing, review notes, and the path to TestFlight

Everything here is a draft for the owner to approve, edit, or reject — nothing
in this file has been submitted anywhere. `ios/` has no App Store Connect
access and this session did not attempt any.

**Start at [`app-store/OWNER-STEPS.md`](app-store/OWNER-STEPS.md)** (2026-10-02):
the ordered owner steps to submission. What to paste and what to answer in
App Store Connect (App Privacy per data category, age rating, App Review
notes) is in [`APP-STORE-LISTING.md`](APP-STORE-LISTING.md). This file keeps
the reasoning behind the listing and the privacy check against the code.

## 1. Listing draft

The owner's decisions of 2026-09-17 (DECISIONS 0006–0011, 0013) settled name,
devices, support URL and price. The fields App Store Connect takes as text
are in **`docs/app-store-listing.json`**, the one copy to paste from.
`AppStoreReadinessTests` enforces Apple's limits on it and keeps it in step
with the build: name = display name, iPhone-only = device family, URLs on
the snapshot host with pages that exist.

Character counts, recounted 2026-11-07 after the second search pass (§App
Store search, 2026-11-07):

| Field | Value | Count / limit | Source |
|---|---|---|---|
| Name | **Queer Frame** | 11 / 30 | DECISIONS 0006 |
| Subtitle | "Does she die? Lesbian TV guide" | 30 / 30 | §App Store search 2026-09-18 (was "Does she die? Is it worth it?", research §6 rank 1); kept 2026-11-07 |
| Promotional text | see the JSON | 169 / 170 | §Promotional text, 2026-11-14 (was §App Store search 2026-11-07) |
| Keywords | see the JSON | 100 / 100 | §Version 1.0.2 keywords and description, 2026-11-14 (was §App Store search 2026-11-07) |
| Description | see the JSON | 1,418 / 4,000 | first paragraph shortened, §Version 1.0.2 keywords and description, 2026-11-14 (was rewritten, with the widget/reminders line added, §App Store search 2026-11-07) |
| Category | Entertainment (primary), Reference (secondary) | — | §App Store search, Categories |
| Price | **$0.99**, one-time. No IAP, no subscription. Apple Small Business Program (15%). | — | DECISIONS 0003, 0072 |
| Devices | **iPhone only** (`TARGETED_DEVICE_FAMILY = 1`). Screenshots: iPhone only (6.9" set). iPads can still run it in iPhone compatibility mode, and App Review may test it there (2.4.1). | — | DECISIONS 0009 |
| Age rating | **13+ expected**, computed by App Store Connect from the questionnaire answers in `APP-STORE-LISTING.md` (confirmed 2026-10-02, DECISIONS 0015). Apple's current tiers are 4+, 9+, 13+, 16+, 18+; "12+" no longer exists (checked 2026-09-17). | — | Apple, research §7 |
| Privacy label | **"Data Not Collected"** for every category (see §2) | — | DECISIONS 0002, 0007 |
| Privacy Policy URL | `https://chelseakr.github.io/queer-tv-guide/privacy.html`, from `docs/site/privacy.html` | — | DECISIONS 0007 |
| Support URL | `https://chelseakr.github.io/queer-tv-guide/support.html`, from `docs/site/support.html`. Both are published by the nightly workflow and linked from the About screen. The page's contact line, `chelsea@chelseakr.com`, was added 2026-10-02. | — | DECISIONS 0010 |
| Export compliance | "No" to non-exempt encryption, declared in the build (`ITSAppUsesNonExemptEncryption = NO`). | — | — |

### Before submission

The ordered list, with the decisions still open, is
[`app-store/OWNER-STEPS.md`](app-store/OWNER-STEPS.md). `make appstore`
(part of `make verify` and every pull request) checks the build side.

Data use is settled: the app ships on LezWatch.TV's published terms with full
attribution (DECISIONS 0013; the permission request of 0008 was not sent).

### Description

In `docs/app-store-listing.json`. It names the sources, states the spoiler
reveal, and says "no death is recorded" never becomes "survives". Its first
paragraph, the part shown before "more", was rewritten on 2026-09-18 to
lead with the two questions the app answers (§App Store search).

Copy rule: no "only", "first" or other uniqueness claims about the market
(the space has TV Time — shut down 2026-07-15 — Does the Dog Die, Serializd,
TVmaze and Sapphic Signal). Claims about the app's own behavior ("no
account") are fine because they are checkable.

### Promotional text, 2026-11-14

Chelsea approved a new ending for the promotional text on 2026-11-14 and
it went live on the 1.0.0 page in App Store Connect the same day. It is
copied back here in the same sitting, as the rule below asks.

| | Value | Count / limit |
|---|---|---|
| Before (approved 2026-11-13, the 1.0.1 version page) | `Does she die? You choose when to find out. 2,200+ TV shows with queer women, non-binary and trans characters: worth it or not, where to watch, next episodes. No account.` | 169 / 170 |
| Now (live on 1.0.0) | `Does she die? You choose when to find out. 2,200+ TV shows with queer women, non-binary and trans characters: worth it or not, where to watch. Pay once, no subscription.` | 169 / 170 |

The opening and the coverage are unchanged. The ending trades "next
episodes" and "no account", which the description and the "Data Not
Collected" label already say, for the purchase terms: one-time, no
in-app purchase (DECISIONS 0003, 0011). It names no price (Apple: "avoid
including specific prices in your app description"). The 1.0.1 version
page still carries the 2026-11-13 text while it waits for review; paste
this one there once 1.0.1 is released.

### Version 1.0.2 keywords and description, 2026-11-14

Chelsea approved two changes for the 1.0.2 version page on 2026-11-14.
Keywords and the description change only with a new version, so both go
in with 1.0.2.

| | Value | Count / limit |
|---|---|---|
| Keywords before (1.0.1) | `lgbtq,lgbt,gay,sapphic,wlw,trans,bisexual,characters,spoiler,trigger,warning,bury,death,show,watch` | 98 / 100 |
| Keywords now (1.0.2) | `lgbtq,lgbt,gay,sapphic,wlw,trans,non binary,characters,spoiler,trigger,warning,bury,death,show,watch` | 100 / 100 |
| Description now (1.0.2) | first paragraph ends at "No account." | 1,418 / 4,000 |

`non binary` replaces `bisexual`. The app covers non-binary characters,
and `bisexual` had the fewest Google search impressions of any audience
word on the website. The space is inside one keyword phrase, which Apple
allows; there is no space after a comma. `gay` stays a hidden search term
only, as approved on 2026-11-13. Keywords are never shown, and it is not
a label on any screen (DECISIONS 0027).

The description's first paragraph loses the two words after "No account."
A later paragraph already says "No account. No analytics. No ads. No
third-party SDKs." Nothing else in the description changes. The
promotional text stays the 2026-11-14 text above.

### App Store search (ASO), 2026-11-07

A second pass, one day after Apple approved 1.0.0, against three sources:
the live product page (`https://apps.apple.com/us/app/id6818637465`, read
once on 2026-11-07), the website's Search Console queries for 2026-10-09
to 2026-11-06 (the only measured demand this product has), and the public
App Store pages of eight comparable apps. The findings file with the
evidence is in the portfolio's private notes
(`_agent-tools/growth/qf-app-store-search-2026-11-08.md`).

**What was live on 2026-11-07, and where it differed from this JSON.** The
live subtitle, categories (Entertainment, Reference), price and age rating
(13+) matched the JSON. Two fields did not: the live promotional text was
"Thinking about starting a show? See if it's worth it and whether its
queer characters die, hidden until you tap. Plus where to stream it and
when it airs next." (159 characters, typed in App Store Connect, never in
this file), and the live description was the `v1.0.0` text ("Tropes and
content notes."), from before DECISIONS 0032. This file is the one copy
to paste from, so from here on a change made in App Store Connect should
be copied back here in the same sitting.

**What changed, and why.**

| Field | Value | Count / limit |
|---|---|---|
| Subtitle (unchanged) | `Does she die? Lesbian TV guide` | 30 / 30 |
| Keywords | `lgbtq,lgbt,gay,sapphic,wlw,trans,bisexual,spoiler,trigger,warning,trope,bury,death,show,series,watch` | 100 / 100 |
| Promotional text | `Does she die? You choose when to find out. 2,000+ TV shows with queer women, non-binary and trans characters: worth it or not, where to watch, next episodes. No account.` | 169 / 170 |

- **Subtitle kept.** It is the website's hook ("Does she die?"), it is full
  at 30 characters, and "lesbian" is the one audience word in the index
  that is both high-volume and honest about the data (LezWatch.TV covers
  queer female, non-binary and transgender characters, not gay men). The
  roadmap's rule stands: keep the subtitle, rotate keywords from measured
  queries. If a later Search Console read shows "LGBTQ" winning on the
  website (DECISIONS 0045 put it at the front of every show-page title),
  the alternative is `Does she die? LGBTQ TV guide` (28) with `lesbian`
  moved into the keywords in place of `lgbtq`; that needs a new version.
- **Keywords.** Search Console's top intents were "<show> LGBTQ/gay
  characters" (23 of 50 query impressions), "is <character> gay/lesbian"
  (12) and death (4). So `gay` and `lgbt` join `lgbtq`; `bisexual` and
  `death` are new; `where`, `episode` and `next` are dropped. `next` and
  `episode` together spell a comparable app's name (Next Episode), which
  Apple's keyword guidance rules out ("Competing app names"); `where` was
  a filler word. `bury your gays` becomes `bury` plus `gay`: Apple says it
  treats plurals as duplicates, and `your` was filler. `watch` stays for
  "what to watch" and the where-to-watch links; `series` is added because
  the comparable apps' subtitles use it ("Movies, series & watchlist").
  No keyword repeats a word of the name, the subtitle or either category
  (Apple: "Don't repeat any words included in your app name, subtitle, or
  category"), none is a competitor's name, and none is "free".
- **Promotional text.** Not indexed (Apple: "promotional text doesn't
  affect your app's search ranking"), and the one field App Store Connect
  lets you change without a new version, so it is the one change that can
  go live today. It leads with the question people arrive with, states the
  coverage, and lists what 1.0.0 does: the worth-it verdict, where to
  watch, next episodes, no account. Nothing about "so far" (#127, not
  shipped), nothing about Android, no price (Apple: "avoid including
  specific prices in your app description").
- **Description, first paragraph.** Apple: "The first sentence of your
  description is the most important — this is what users can read without
  having to tap to read more." The new first sentence is the question and
  the spoiler rule; the second is the three things you see before you
  start a show. The widget and reminders line from `APP-STORE-LISTING.md`
  ("Not in the description today") is now in, since both shipped in 1.0.0.
  Everything after the first paragraph is unchanged.

**What the comparable apps lead with** (name, subtitle, from their public
US pages on 2026-11-07): Does the Dog Die? / "Emotional Trigger Database"
(Entertainment, Reference); Next Episode - Track TV Shows / "Movies,
series & watchlist" (Entertainment, Reference); Revry / "LGBTQ+ TV & Film"
(Entertainment, Lifestyle); Lesflicks / "home of lesbian & bi films";
Tello Films / "The best LGBTQ women's content"; SignalTV / "Know what to
watch next"; ShowMe / "Track every show you watch"; Plot Twist / "Lean App
to Track Your Shows". Every one puts its category noun in the subtitle
(database, series, TV & Film, films, content, show); none asks a question.
Queer Frame's subtitle does both. Sapphic Signal, listed in the 2026-09-18
pass, was not found by web search on 2026-11-07 (unverified, not
necessarily gone).

**Rules this pass kept** (App Review Guideline 2.3.7, read 2026-11-07):
"Metadata such as app names, subtitles, screenshots, and previews should
not include prices"; subtitles "should not ... reference other apps, or
make unverifiable product claims". 2.3.10: no "names, icons, or imagery
of other mobile platforms" in metadata, so no Android anywhere in the
listing even once the Play app is live. The repository's own rules
(`AppStoreReadinessTests`): no "only", "first" or "best" in customer copy.

**Which fields need a new version.** Per Apple's product-page guidance and
the App Store Connect "Required, localizable, and editable properties"
table: promotional text "can be updated at any time without having to
submit a new version"; the subtitle, description, keywords and screenshots
change "when submitting a new version", and name, subtitle and the two
categories carry no "Editable" mark in Apple's table. So the promotional
text can be pasted now, and the keywords and description go in with 1.0.1.

### App Store search (ASO), 2026-09-18

The search fields, rewritten against live US App Store data on
2026-09-18. `docs/app-store-listing.json` holds the strings, and
`AppStoreReadinessTests` checks them: Apple's limits, no space after a
keyword comma, no keyword repeating a name or subtitle word, and no
"only", "first" or "best". Counts are Python `len()` on the exact strings.

| Field | Value | Count / limit |
|---|---|---|
| Name (unchanged) | `Queer Frame` | 11 / 30 |
| Subtitle | `Does she die? Lesbian TV guide` | 30 / 30 |
| Keywords | `sapphic,lgbtq,wlw,bury your gays,spoiler,trigger,warning,trope,show,trans,where,watch,episode,next` | 98 / 100 |
| Promotional text | `Before you start a show: is it worth it, and do any queer characters die? That answer stays hidden until you tap. 2,000+ shows, where to watch, no account, no tracking.` | 168 / 170 |

**Description, first paragraph** (the rest is unchanged, except that one
list item no longer repeats it):

> Before you start a show, find out whether it's worth it and whether any
> of its queer characters die. That answer stays hidden until you tap, so
> you find out when you choose to. Queer Frame covers more than 2,000 shows
> with queer women, non-binary and trans characters. No account, no
> tracking.

"More than 2,000" was checked against the live snapshot: 2,272 shows and
7,375 characters in the file generated 2026-09-18T09:44:42Z.

**Spoiler-safe.** Every field asks the question, and none answers it. No
field names a show or a character. The copy says the answer is hidden
until you tap, which is what `SpoilerReveal` does. "Bury your gays" is
only a keyword, and people browsing the App Store never see keywords.

**Honest.** "Does she die" is the question the app answers, and "guide"
is the word the app already uses for itself. Each keyword matches
something on screen:

- "trigger" and "warning": the show screen's "LezWatch.TV trigger-warning level" heading.
- "spoiler": the reveal.
- "trope": the tropes list.
- "where" and "watch": the where-to-watch links.
- "next" and "episode": the next-episode line.

"Tracker" is gone from the old list. The app doesn't record what you've
watched, and someone searching for a tracker expects that.

**Why the subtitle changed.** The old subtitle, "Does she die? Is it worth
it?", put "does", "she", "die", "is", "it" and "worth" into the index.
Only "does she die" was a phrase anyone might search. "TV" was in none of
the indexed fields, so the app could not match "queer TV" or "lesbian TV"
at all. "Worth it" stays in the promotional text and the description.

#### Categories

**Primary: Entertainment** (unchanged). The build declares it
(`LSApplicationCategoryType = public.app-category.entertainment`, checked
by `AppStoreReadinessTests`). It is also where every comparable app is
listed: Sapphic Signal, Does the Dog Die?, Next Episode, Sofa Time, Queue,
JustWatch, Reelgood, Tello Films and Revry (primary genre from the iTunes
Lookup API, 2026-09-18). Serializd and Letterboxd chose Social
Networking, which fits their reviews and follows. This app has neither.

**Secondary: Reference** (new, since there was none). The three closest
comparables all pair Entertainment with Reference: Sapphic Signal ("Track
sapphic TV & film"), Does the Dog Die? ("Emotional Trigger Database") and
Next Episode. The app is a lookup over a database, which is what Reference
means. Lifestyle is the other common pairing (JustWatch, Reelgood,
Revry). In this niche, though, Lifestyle is where the dating apps are
(HER, Spicy, DOWN, Likk), and they already crowd every "lesbian" and
"queer" search. Apple indexes both categories for search, so neither
category's name is repeated in the keywords.

#### Why these terms

[moved to private strategy notes]

### Age rating questionnaire

Moved to [`APP-STORE-LISTING.md`](APP-STORE-LISTING.md) on 2026-10-02 and
rewritten for Apple's current questionnaire, with the plot-note and trope
text measured against the live snapshot. Unrestricted web access stays
**No**: the app never opens a browser in-app; it hands URLs to the system
via `openURL` (no `WKWebView`, no `SFSafariViewController`, enforced by
`SourceTreeGuardTests.testNoOtherNetworkOrWebPrimitives`).

### Screenshots (iPhone 6.9", 1320 × 2868, real data)

Produced by `make -C ios screenshots`. It creates a throwaway iPhone 17 Pro
Max simulator, sets a 9:41 status bar, and runs `AppStoreScreenshotTests` on
the real bundled snapshot. The test refuses the fixture, and every shot
asserts that no death answer is on screen. The shots are then exported:

1. `docs/app-store/screenshots/01-browse.png`: Search, browsing shows with a
   where-to-watch link.
2. `docs/app-store/screenshots/02-show-reveal-closed.png`: a show (Abbott
   Elementary) with "Do any queer characters die?" **closed** and its
   worth-it explanation collapsed.
3. `docs/app-store/screenshots/03-where-to-watch.png`: the same show's
   where-to-watch links, with the LezWatch.TV and TVmaze credits.
4. `docs/app-store/screenshots/04-next-episodes.png`: Favorites with each
   followed show's next episode, credited to TVmaze.
5. `docs/app-store/screenshots/05-privacy-and-sources.png`: About, with the
   privacy posture and the sources.

The shows used have no outcome tropes on screen (their trope list is
"None!"), and every reveal and collapsible stays closed. iPhone only
(DECISIONS 0009): no iPad set. Re-shoot after any UI change or snapshot
refresh; the dates in "next episode" and "Data as of" are real.

## 2. Privacy label

"Data Not Collected" for every category Apple's privacy label asks about.
This is true of the build in this PR:

- **New-episode reminders collect nothing.** They are local notifications
  the device schedules itself, off until the person turns them on: no push
  service, no device token, nothing sent off the device.

- **The host sees request IPs, and the policy says so (DECISIONS 0007).**
  The snapshot is served by GitHub Pages. GitHub's own docs say "the
  visitor's IP address is logged and stored for security purposes". The
  developer never receives that log, and Apple's definition of "collect"
  covers the developer and "third-party partners" (its examples: analytics
  tools, ad networks, SDKs), not a static host. So the label stays true.
  The privacy policy and the About screen both say plainly that GitHub
  serves the file and sees requesting IPs, and that the app collects
  nothing.

- No account, ever (`AppModel` never asks for identity; `FavoritesStore` is
  local `UserDefaults`, never synced).
- **Favorites backup is a file the user holds, so it is not collection
  (#25).** Export favorites (the … menu on Favorites) writes a JSON file of favorite ids
  and dates and hands it to the system share sheet; the user picks where it
  goes each time, and nothing reaches the developer or any partner. Import
  reads a file the user picks. Apple: "'Collect' refers to transmitting data
  off the device in a way that allows you and/or your third-party partners
  to access it for a period longer than what is necessary to service the
  transmitted request in real time", and "Data that is processed only on
  device is not 'collected'"
  (https://developer.apple.com/app-store/app-privacy-details/, read
  2026-09-18). No iCloud key-value sync: it would be Apple-hosted user data,
  which Apple says is not the developer's to disclose ("You are not
  responsible for disclosing data collected by Apple"), but it would still
  break the privacy policy's "never synced", and
  `SourceTreeGuardTests.testNoOtherNetworkOrWebPrimitives` bans
  `NSUbiquitousKeyValueStore` and `CKContainer`.
- No analytics, no crash reporter, no third-party SDK of any kind — enforced
  by `SourceTreeGuardTests.testNoRemotePackagesOrPods` and
  `testImportsAreSystemOrOurs` (only `Foundation`/`SwiftUI`/`Observation`/
  `UIKit`/our own modules/`XCTest` may be imported anywhere in `ios/`).
- Exactly one network call exists in the whole app: a conditional GET of the
  published snapshot file, no cookies, no credentials, no custom headers
  beyond `Accept`/`If-None-Match` — enforced by
  `SnapshotRefresherTests.testConfigurationHasNoCookiesNoCacheNoCredentials`
  and `.testExactlyOneRequestPerRefreshAndNoCookieHeader`, and by
  `SourceTreeGuardTests.testOnlyTheSnapshotHostAppearsInSource` (no host
  other than the snapshot host appears anywhere in `ios/`).
- `PrivacyInfo.xcprivacy` declares `NSPrivacyTracking = false`, an empty
  `NSPrivacyTrackingDomains`, an empty `NSPrivacyCollectedDataTypes`, and
  only the required-reason API entries the code actually uses (UserDefaults,
  reason `CA92.1`) — checked against the real source by
  `SourceTreeGuardTests.testPrivacyManifestDeclaresExactlyTheRequiredReasonAPIsUsed`,
  which fails if the code starts using an API category the manifest doesn't
  declare, or the manifest claims one the code doesn't use.

## 3. App Review clauses (research §7) and how this build satisfies each

Quotes are from research §7, itself quoting
https://developer.apple.com/app-store/review/guidelines/ (fetched
2026-09-13).

- **5.2.2 Third-party terms.** *"If your app uses, accesses, monetizes
  access to, or displays content from a third-party service, ensure that
  you are specifically permitted to do so under the service's terms of
  use."* The app ships on LezWatch.TV's published terms (free reuse, link
  back requested) and TVmaze's CC BY-SA 4.0, with every credit both ask for
  (DECISIONS 0013; audit in `docs/LICENSES-AND-ATTRIBUTION.md`). The review
  note below says so. Keep the dated terms copies in `docs/terms-snapshots/`
  ready if Apple asks for authorization.
- **4.2 Minimum functionality / 4.2.2 "not primarily a collection of
  links."** *"Your app should include features, content, and UI that
  elevate it beyond a repackaged website."* This app bundles the dataset
  offline, adds a spoiler-gated death reveal LezWatch's own site doesn't
  gate, adds filters (worth-it, no-recorded-deaths, has-a-watch-link) and
  local favorites, and works with no network at all after first launch.
  The where-to-watch links are one section of a multi-section detail screen,
  not the whole app.
- **4.3(b) Spam / "indistinguishable from what's already widely
  available."** Sapphic Signal exists in this niche (research §3.1). The
  distinctions research §6 names — offline-first, deaths/tropes/worth-it
  data, no account, no analytics, a privacy label that's actually true
  ([moved to private strategy notes]) — are all visible on screen one: the About screen states
  the posture in the app's own words, and the Search screen's filters
  surface the deaths/tropes data Sapphic Signal doesn't have.
- **1.1.1 / 1.1.4 Content.** *"Overtly sexual or pornographic material"* is
  banned; discussing sexual orientation is explicitly permitted. This app's
  entire data model is LezWatch + TVmaze (research §6 rank 1) — it never
  touches TMDB's `lesbian-fetish`/`queer-porn`/`lesbian-rape` keyword
  branches research §7 flags, because it doesn't use TMDB at all. Keywords
  above exclude them regardless.
- **1.2 User-generated content.** None shipped: no comments, ratings,
  reviews, or submissions anywhere in the app (confirmed by reading every
  screen in `ios/QueerTVGuide/Views`). Favorites are a private, local list,
  not content anyone else sees.
- **5.1.1 Data collection / no login.** *"If your app doesn't include
  significant account-based features, let people use it without a login."*
  There is no login anywhere in this app — no screen asks for identity of
  any kind. The privacy policy link is still required even for "Data Not
  Collected": `docs/site/privacy.html`, published to
  `https://chelseakr.github.io/queer-tv-guide/privacy.html` by the nightly
  workflow and linked from the About screen. It says plainly that GitHub
  Pages, the host, logs the IP address of every request "for security
  purposes", and that the developer never sees that log.
- **5.1.2 / App Tracking Transparency.** No SDK exists to prompt for, and
  none is added (DECISIONS 0002; enforced by the import/host guard tests
  above). A plain outbound link to a streaming service is not "tracking" per
  Apple's own definition (research §7).
- **3.1.1 In-app purchase.** *"Apps may not use their own mechanisms to
  unlock content."* This app has nothing to unlock — no StoreKit purchase
  code at all; StoreKit appears only for the system rating prompt
  (DECISIONS 0017, accepted) (DECISIONS 0003: paid up front, one non-consumable purchase at the
  App Store level, not an in-app mechanism). Owner action: configure the
  paid-app price tier in App Store Connect; no code change is needed.
- **5.2.3 Audio/video.** *"Never play or download from the services
  linked."* Where-to-watch links open via `openURL` (`ShowDetailView`) —
  the system hands off to Safari/the target app. There is no video player,
  no embedded web view, and no download of any media anywhere in `ios/`
  (`SourceTreeGuardTests.testNoOtherNetworkOrWebPrimitives` bans
  `WKWebView`/`SFSafariViewController` as well as lower-level networking
  primitives).
- **2.3.1 Metadata / Notes for Review.** Draft review note (owner to paste
  into App Store Connect): *"This app makes exactly one network request: an
  HTTPS GET of a static JSON file published at https://chelseakr.github.io/queer-tv-guide/snapshot.v1.json, sent when the
  app opens or the user pulls to refresh, to check for a newer dataset
  (conditional on an ETag; a 304 response means no data transfers). No
  accounts, no analytics, no third-party SDKs. The bundled
  snapshot lets the app work fully offline from first launch. Data is a
  nightly mirror of LezWatch.TV (https://lezwatchtv.com/) and TVmaze
  (https://www.tvmaze.com/), attributed on the About screen, per each
  source's published reuse terms."*
- **Storefront availability.** Research §8 could not verify country-level
  restriction history for LGBTQ content on the App Store this session.
  Owner decision, not a code question: research §7 suggests limiting the
  first release to storefronts where the content is uncontroversial rather
  than treating this as a review risk to engineer around. **Decided
  2026-10-02 (DECISIONS 0015): the United States only.**

### App Review note

The paste-ready note is in [`APP-STORE-LISTING.md`](APP-STORE-LISTING.md)
("App Review notes"). It keeps the data-sources and attribution text that
was here and adds how to see the reveal, the local reminders, the widget
and the purchase model.

## 4. Screens this build ships (2 of 2 planned before this PR / 5 total)

The brief's five screens, all present in `ios/QueerTVGuide/Views`:

1. **Search** (`SearchView.swift`, `SearchFiltersView.swift`) — search
   across shows, characters, actors and networks, with punctuation optional
   and words in any order; a filter screen for worth it, where to watch (any
   link, or particular sites), tropes (never "Bury Your Queers"), trigger
   warnings to hide, and no recorded deaths; a count of what the filters
   leave, one-tap clearing, empty states that say why, pull to refresh.
2. **Show detail** (`ShowDetailView.swift`) — "View on LezWatch.TV" (this
   show's page), worth-it/quality/realness/screentime (the worth-it
   explanation collapsed, since some name a death), "do any queer characters die?" behind `SpoilerReveal`
   (closed by default; per listed character, and says when a death may
   belong to another of the character's shows or when LezWatch's own tally
   disagrees), tropes (minus "Bury Your Queers", which moves inside the
   reveal), trigger warnings, characters, where-to-watch as `openURL` links,
   next episode (schedule-known vs schedule-unknown distinguished, and a
   date that has passed is called past, never "next") with TVmaze's credit
   and license link, plot notes behind a
   spoiler disclosure, attribution footer with `generated_at`.
3. **Character detail** (`CharacterDetailView.swift`) — "View on
   LezWatch.TV" (this character's page), identity fields
   (minus the "Dead Queers" cliché, which would answer the reveal),
   "Does <name> die?" behind `SpoilerReveal` (closed by default; VoiceOver
   focus moves to the answer on reveal), shows the character appears in.
4. **Favorites** (`FavoritesView.swift`) — local list with each show's
   next episode, credited to TVmaze with its license, swipe to remove, empty state explains the local-only
   posture.
5. **About & Privacy** (`AboutView.swift`) — the posture statement, every
   `attribution` entry from the snapshot with its source and license links,
   "LezWatch.TV and TVmaze do not endorse this app", the license notice, coverage
   numbers, and the current snapshot's `generated_at`/origin.

Outside the app:

- **Up Next widget** (`ios/QueerTVGuideWidgets/`, small and medium) — the
  next episode of each favorite show, soonest first, from a file the app
  writes into the shared App Group container. No network request, no death
  data and no episode titles (the file cannot carry either; `UpNextTests`),
  the data's date on every size, "Out of date" past the data cards' 48-hour
  promise, and TVmaze named as the schedule's source.
- **Share extension** (`ios/QueerTVGuideShare/`, DECISIONS 0073) — in the
  share sheet for a web link or text. It hands the link to the app and
  closes: no catalog, no storage, no network, no entitlement. The app
  matches it to a show and opens that show with the answer closed, or opens
  Search with the text filled in.
- **Spotlight and Shortcuts** (`SpotlightIndexer.swift`,
  `CatalogIntents.swift`) — catalog shows and characters only, never
  favorites; an entry or an action's result never carries a death.

## 5. Owner steps

Replaced on 2026-10-02 by [`app-store/OWNER-STEPS.md`](app-store/OWNER-STEPS.md),
the one ordered list from here to "Submitted for Review". The steps that
were here had two errors it corrects: they registered the app's ID with no
capabilities, but the app and the widget both need the App Group; and they
uploaded with `altool` and an app-specific password, where Xcode's
Organizer does the same with no password on the command line. A signed tag
and `.github/workflows/ios-release.yml` now verify each release candidate
(unsigned archive, read back) before the owner archives it in Xcode.
