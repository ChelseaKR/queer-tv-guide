# Decisions

Numbering: 0001–0004, 0006–0011, 0013, 0015, 0017, 0018, 0019, 0020, 0021 and 0023 live here. 0005, 0012 and
0014 are ADRs in `docs/adr/`, so they are skipped here rather than
duplicated.

## 0001 — Native SwiftUI, not a web shell (2026-09-13)

**Decision.** The app is native SwiftUI over a bundled snapshot. No web view,
no JavaScript runtime, no Capacitor.

**Why.** The product's only differentiator that nobody else in this niche
delivers honestly is that "Data Not Collected" is literally true ([moved to private strategy notes]). A native app
with zero third-party SDKs and one plain GET for snapshot refresh is the
simplest thing that makes that claim auditable. It also answers App Review's
4.2 / 4.3(b) "repackaged website" risk directly — the research's top review
risk — because there is no website to repackage.

**Cost.** Chelsea's day-to-day stack is TypeScript and Python; Swift is a
second language for maintenance. Mitigated by keeping the app thin: all data
shaping lives in `pipeline/` (Python), the app renders a contract.

**Reversible.** Yes, while the app is small.

## 0002 — Data posture: none (2026-09-13)

Per DATA-GOVERNANCE-STANDARD §4a the declared analytics posture is **"none"**.
No analytics, no crash reporting, no telemetry, no accounts. Snapshot refresh
is a GET of a static file from infrastructure Chelsea controls with access
logging minimized and documented in the privacy notice. This is a per-product
choice; the portfolio's other products made the opposite one the same day.

## 0003 — Paid up front, one price (2026-09-13, provisional)

One-time purchase at the App Store, no IAP, no subscription: no StoreKit code,
no receipt validation, nothing to phone home about. [moved to private strategy notes]

## 0004 — Name: undecided

Owner's call. Do not use "Signal". **Resolved by 0006.**


## 0006 — Name: Queer Frame (2026-09-17)

**Decision.** The product is called **Queer Frame**. It is the home-screen
name (`CFBundleDisplayName`), the in-app name (`AppIdentity.displayName`),
the App Store name, and the name on the privacy and support pages.

**Not renamed.** The repository (`queer-tv-guide`), the bundle identifier
(`com.chelseakr.queertvguide`), `PRODUCT_NAME`, the Xcode targets and the
snapshot URL keep their working names. None of them is shown to a user,
and a bundle identifier cannot change once an app is registered. Resolves
0004. Never "Signal".

**Trademark screen (2026-10-02): no conflict found.** The official USPTO
trademark search (`https://tmsearch.uspto.gov/`, a word search typed into
the search box), the US App Store search API, and the Justia, uspto.report
and Trademarkia mirrors found no "QUEER FRAME" mark and no app by that
name. The nearest marks were QUEER EYE (live, classes 41 and 25, Scout
Productions) and the dead QUEER TV and QUEER TELEVISION. This is a screen,
not legal advice; an attorney's clearance search is the standard next step
for certainty.

## 0007 — The snapshot stays on GitHub Pages (2026-09-17)

**Decision.** `https://chelseakr.github.io/queer-tv-guide/snapshot.v1.json`
stays the app's one fetch URL.

**What users are told.** GitHub serves the data file and, by GitHub's own
documentation, logs the IP address of every request "for security
purposes". The privacy policy says so plainly, as does the About screen.
It also says the app itself collects nothing. The developer never receives
that log.

**Supersedes** the clause in 0002 that the file would come "from
infrastructure Chelsea controls with access logging minimized". The rest of
0002 (posture "none") stands. The App Store privacy label stays "Data Not
Collected": the developer collects nothing, and GitHub is a host, not a
partner whose code is in the app.

## 0008 — Ask LezWatch.TV in writing before shipping (2026-09-17)

**Superseded by 0013.** The request was never sent.

**Decision.** The app does not ship until LezWatch.TV gives written OK for
its use.

**Why.** Their terms grant free reuse of the data, but the same page scopes
the service to "any API based services to display data on your own site". A
paid iPhone app is not obviously "your own site". App Review 5.2.2 requires
being "specifically permitted", so the owner chose to ask rather than rely on
a reading.

**How.** The request is drafted in [moved to private strategy notes],
addressed to `contact@lezwatchtv.com` (from their Contact Us page). The owner
sends it; nothing in this repository sends mail. When they reply, save the
reply (dated) beside the draft and update the LezWatch row of
`docs/LICENSES-AND-ATTRIBUTION.md`.

This is a deliberate exception to that document's "nobody is contacted to
ask" rule, for this one question. The nightly mirror and the published
CC BY-SA snapshot continue as before, and the email tells LezWatch.TV about
both.

## 0009 — iPhone only (2026-09-17)

**Decision.** The app targets iPhone only (`TARGETED_DEVICE_FAMILY = 1`), not
iPad.

**Consequences.**
- App Store Connect no longer requires 13-inch iPad screenshots.
- iPads can still run the app in iPhone compatibility mode, and App Review
  may test it there (guideline 2.4.1), so it must still work at that size.
- The iPad-only orientation key is gone.

## 0010 — Support URL: a support page on the same Pages site (2026-09-17)

**Decision.** The App Store Support URL is
`https://chelseakr.github.io/queer-tv-guide/support.html`, published from
`docs/site/support.html` by the nightly workflow alongside `privacy.html`. It
uses the same host, so no new party is involved, and it is linked from the
About screen.

**Still owed.** A contact method on the page. Apple expects the Support URL
to offer "an easy way to contact you", and the page says one will be added
before release.

## 0011 — Price: $4.99, one-time (2026-09-17)

**The figure is superseded by 0072 ($0.99 since 2026-12-07).**

**Decision.** One-time purchase at **$4.99** (US), no IAP, no subscription.
[moved to private strategy notes] The Apple
Small Business Program rate (15%) applies.

## 0013 — Ship on LezWatch.TV's published terms, with full attribution (2026-09-17)

**Decision.** Queer Frame launches on LezWatch.TV's published terms of use
("You are welcome to use, reuse, and extend the data here for no fees … We
do ask you link back to us, or note us by name"), with every credit those
terms and TVmaze's CC BY-SA 4.0 ask for. **Supersedes 0008.** The permission
email drafted under 0008 was not sent, by owner decision, and nobody was
contacted.

**What "full attribution" means, and where each piece is checked:**
- Every show and character screen links to its LezWatch.TV page
  ("View on LezWatch.TV").
- The About screen names both sources with links, links each source's
  license or terms, and says "LezWatch.TV and TVmaze do not endorse this
  app".
- Wherever TVmaze data shows (a show's next episode, the Favorites list),
  a TVmaze link and the CC BY-SA 4.0 license link show with it.
- The published snapshot carries its CC BY-SA 4.0 license, notice and source
  credits, and so does its Pages index.

The full audit is in `docs/LICENSES-AND-ATTRIBUTION.md` ("Attribution
audit"). Removing a credit fails `swift test` or the pipeline tests (both
run in CI) and the UI tests.

**Risk accepted.** The terms scope themselves to "any API based services to
display data on your own site", and a paid app is arguably not that.
App Review 5.2.2 may ask for authorization. The answer is the dated terms
snapshot, the attribution, and the App Review note in `docs/APP-STORE.md`.

## 0015 — First App Store release: 1.0.0, United States only, 13+ (2026-10-02)

**Decision** (owner, 2026-10-02):
- **Version 1.0.0.** `MARKETING_VERSION` is 1.0.0 in
  `ios/Config/Shared.xcconfig`, the only place it is set, and the build
  number stays 1. `CHANGELOG.md` has a `## [1.0.0] - TBD` section that the
  release commit dates; the release workflow refuses it while it says TBD,
  and `make appstore` requires a section for the app's version.
- **Storefronts: the United States only**, so no Digital Services Act
  trader declaration.
- **Age rating: the draft answers in `docs/APP-STORE-LISTING.md` are
  confirmed**, expected to compute 13+.
- **Price confirmed:** $4.99, paid up front, no in-app purchase (0003,
  0011).
- **Support contact:** the support page lists `chelsea@chelseakr.com`
  (resolves the "still owed" line in 0010).

**Still open:** a trademark screen for "Queer Frame" (the owner's).
Update 2026-10-02: done, no conflict found (0006).

**Update 2026-11-13 (0058).** "The United States only" describes the first
release, 1.0.0, and is no longer where the app is sold. The owner widened
availability in App Store Connect on 2026-11-12. As of 2026-11-13 the app is
on sale in 125 storefronts; the 27 EU storefronts and 22 others are switched
off by her choice. With the EU off there is still no Digital Services Act
trader declaration. The version, the age rating answers and the US price are
as decided above.

## 0017 — The system rating prompt may use StoreKit's review API (accepted, 2026-10-12)

**Status: accepted (owner, 2026-10-12). It amends 0003.**
0003 reads: "One-time purchase at the App Store, no IAP, no subscription:
no StoreKit code, no receipt validation, nothing to phone home about." Its
reason is the purchase: nothing to buy inside the app, nothing to verify,
nothing to report. The rating prompt is none of those, but "no StoreKit
code" says no to it as written.

**Decision.** 0003 keeps its purchase rule and loses its blanket
"no StoreKit code": the app may import StoreKit in exactly one file,
`ios/QueerTVGuide/App/ReviewRequest.swift`, for SwiftUI's `requestReview`
action and nothing else. No StoreKit purchase, product, receipt or
store-sheet API may appear anywhere, that file included, and no `.storekit`
file ships. `SourceTreeGuardTests` and `scripts/check_app_store.py` enforce
both halves, with negative controls.

**When the app asks** (`ReviewPromptPolicy` in GuideCore, unit-tested on an
injected clock): never during the first launch; only after a good moment
(a show opened from Favorites in this launch, or the third launch with a
favorite saved); at most once per app version and at least 120 days after
the last ask. iOS decides whether the prompt appears and caps it at three
times a year. Nothing is offered for a rating and nobody is asked how they
feel first (App Review 5.6.1).

**Privacy (0002 stands).** iOS draws the prompt and sends any rating to the
App Store; the app learns nothing, not even whether it showed. The timing
counters (launch counts, the last ask's date and version) stay in
`UserDefaults` on the device under `reviewPrompt.v1`, already covered by the
manifest's `CA92.1` reason. The privacy label stays "Data Not Collected".

**If the owner declines,** revert the commit that adds the prompt. The
About screen's "Rate" row does not use StoreKit and stays either way.

## 0018 — A native Android app with parity to iOS (2026-10-12)

**Status: accepted (owner, 2026-10-12).** The owner asked on 2026-10-12 for
an Android app with full parity with the iOS app, and accepted this record
the same day, with the answers under "Owner answers" below. The Play
listing, signing and the Data safety form are the owner's.

**Decision.** Queer Frame for Android is native Kotlin, Jetpack Compose and
Material 3, in `android/`, not a web shell (as 0001 for iOS). Package name
`com.chelseakr.queertvguide`, the iOS bundle id's stem (0006). Version 1.0.0
(code 1), as iOS. It reads the same snapshot from the same one URL (0007)
under the same contract (`schema/`), bundles the same published file, and
makes the same single conditional GET.

**Parity is tested, not asserted.** `android/core` ports GuideCore's data
layer (decoder rules, search and filters, every absence's wording, the
reminder planner, the widget's lines, the favorites backup format).
`ios/GuideCore/Tests/Fixtures/parity.golden.json` records GuideCore's output
for the shared test fixture in five time zones and at several clocks;
GuideCore's `ParityGoldenTests` fails if GuideCore changes it, and
`android/core`'s `ParityGoldenTest` fails if Kotlin says anything
different: the same reminders at the same instants with the same words, and
the same next-episode sentence in the viewer's time zone. An on-device test
repeats the date checks with Android's own formats. A backup file is the
same bytes on both platforms, so favorites move between them.

**Features.** Everything on main plus the `feat/ios-parity-fg` work: search
and filters (including "No recorded deaths"), show and character pages with
the closed "does she die" reveal, favorites with backup and restore, local
reminders (WorkManager and local notifications; no server push), the Up
Next home-screen widget (Glance), About with both sources' attribution and
the "do not endorse" line, refresh states with Try again, a five-page
first-run pager, `queerframe://show/<id>` links, a tablet list-detail
layout, haptics, TalkBack, font scale and contrast-checked colors, and a
"Rate Queer Frame" row that opens the Play listing.

**Privacy (0002 stands).** No analytics, crash reporting, ads, accounts or
Play services SDK; the only libraries are AndroidX and Kotlin's.
`SourceGuardTest` holds the tree to one network call site, one host, three
permissions (internet, network state, notifications) and no tracking
library. Favorites, the first-run flag and the reminder switch move only in
a device-to-device transfer, never to cloud backup. The Data safety answer
is "No data collected" and "No data shared"; GitHub's request log (0007) is
stated in the privacy policy as on iOS.

**Distribution.** Paid on Google Play at the US price equivalent of $4.99,
no in-app purchase, no ads, United States only (0011, 0015).

**Owner answers (2026-10-12).**
- **Ratings: the About row only.** "Rate Queer Frame" opens the Play
  listing. No Play In-App Review: that library
  (`com.google.android.play:review`) is Google Play code, and the app links
  none, whatever 0017 decides for iOS. The app's libraries are AndroidX and
  Kotlin's open-source ones; no Google Play services, Play Core or Firebase
  library, which `SourceGuardTest` holds the build to.
- **No Google cloud backup for favorites.** Favorites, the first-run flag
  and the reminder switch are excluded from cloud backup and move only in a
  device-to-device transfer (`res/xml/data_extraction_rules.xml`,
  `backup_rules.xml`), as built.
- **Links: the custom scheme only.** `queerframe://show/<id>` and
  `queerframe://character/<id>`. Android App Links (verified https links)
  wait on the universal-links decision for iOS.
- **Privacy policy.** `docs/site/privacy.html` gains an Android section
  (drafted with this record): the same one request, local reminders, no
  cloud backup of favorites, and the one request's User-Agent.
- **User-Agent: the app's own** (owner, 2026-10-12). The one GET sends
  "QueerFrame/<versionName> (Android)" in place of Android's default, which
  names the OS build and the phone's model. `StoreAndRefresherTest` checks
  the header on the wire; `UserAgentDeviceTest` checks on a device that it
  holds no `Build.MODEL`, `Build.VERSION` or build id.

**CI.** The `android` job runs `make android` on Linux on every run; the
emulator tests run locally (`make -C android instrumented`).

## 0019 — A static web page for each of 50 shows, with the answer closed (2026-10-22)

**Status: accepted (owner, 2026-10-22, decision A of the roadmap: the full
answer on the web). It amends 0001 and 0007.**

**Decision.** `qtv_pipeline.show_pages` builds a static page per show from the
same snapshot the app reads: `shows/<slug>/index.html`, a `shows/` index and
a `sitemap.xml`. The first 50 shows are those with the most characters
listed in the snapshot (ties to the lower LezWatch id; shows with no listed
character are never built). The page answers "does she die in <show>" in full,
inside a native `<details>` element that is closed on load, and nowhere else:
not in the title, description, structured data, headings, facts or character
list. A character with no recorded death is "Unknown", never "No" (LezWatch
records deaths, not survival). Every page credits LezWatch.TV and TVmaze with
their license text and links, as the app does (0013), and carries the
snapshot's CC BY-SA 4.0 notice because TVmaze's run status is on it.

**Amends 0001.** 0001 said there is no website to repackage. The site is
not the app and the app is still native; the pages are a free front door to
the same data, and App Review's "repackaged website" worry is about the
app. The app's own claims do not change.

**Amends 0007.** The privacy policy gains a "This website" section: the pages
set no cookies, run no analytics, load nothing from another host and run no
code. GitHub Pages still logs request IPs, as for the data file.

**Not decided here.** Deployment. `snapshot.yml` does not run the generator
and Pages publishes nothing new until the owner wires it in. A custom domain
is the owner's call (the canonical URLs, the sitemap and the privacy page
name the github.io host until then).

**Evidence rule (roadmap, Stage 1).** Eight weeks after the pages are
indexed: any page under position 30 in Search Console and the expansion
stops; the 50 pages stay.

**Reversible.** Yes: delete `show_pages.py`, its templates and tests, and the
privacy paragraph; nothing else depends on them.

## 0020 — The show pages publish on queerframe.app (2026-10-23)

**Status: accepted (owner, 2026-10-23). It settles what 0019 left open.**

**Decision.** The site's address is `https://queerframe.app`. The custom
domain is attached to the Pages site, so Pages answers the old
`chelseakr.github.io/queer-tv-guide` address with a 301. `snapshot.yml` now
builds the 50 show pages, `shows/index.html`, `sitemap.xml` and `robots.txt`
into the Pages artifact beside the snapshot files, and the generator's default
base URL is the domain, so every canonical URL, internal link, breadcrumb item
and sitemap entry names it. The home page (the data index) stays; it gains one
plain link to `shows/` when the show pages were built beside it.

**The pages never block the snapshot.** They are an extra. The workflow policy
forbids `continue-on-error` and `|| true`, so the generator carries the rule:
run with `--notice-on-failure` (as `snapshot.yml` does), any problem prints a
`::notice::` line, writes nothing and exits 0. All files are rendered before
the first is written, and a failed write removes what it wrote. The snapshot
publishing, its freshness alarm and its alerts are unchanged.

**Dates.** A sitemap entry's `lastmod` is the date in the snapshot's own
`generated_at`, never the clock of the machine that builds the pages.

**Not decided here.** The apps' fetch URL, privacy and support constants stay
on the github.io address until a separate change moves them with the next app
release (the 301 serves the shipped apps). The privacy policy is unchanged.

**Evidence rule.** Unchanged from 0019: eight weeks after the pages are
indexed, read Search Console; any page under position 30 and the expansion
stops; the 50 pages stay.

**Reversible.** Yes: remove the workflow step; the pages stop being published
at the next run and nothing else depends on them.

## 0021 — The 50 show pages are a hand-picked list (2026-10-23)

**Status: accepted (owner, 2026-10-23). It supersedes the selection rule in
0019; everything else in 0019 and 0020 stands.**

**Decision.** `pipeline/data/show_pages_pinned.json` names up to 50 shows, each
with its LezWatch id, slug, title and a one-line reason, and a `how_chosen`
header. `qtv_pipeline.show_pages` builds those shows in the file's order (the
order of the sitemap and of the shows index). A pin whose id is not in the
snapshot, or whose show lists no character there, is skipped and named in the
build log, and the slots it frees go to the 0019 rule (most listed
characters, then lower LezWatch id). With no file, that rule is the whole
rule. A file that exists but is wrong (more than 50 entries, a repeated id or
slug, a missing reason, title or slug, no `how_chosen`) fails the build, which
the workflow's `--notice-on-failure` turns into a notice and no pages. A show
with no listed character is never built, pinned or not.

**How the list was chosen.** The owner named about 50 titles. I kept each one
the snapshot has with at least 2 listed characters, in the owner's order, and
filled the one remaining slot with the highest TVmaze weight among shows not
already chosen that list 8 or more characters, excluding soaps (The Simpsons).
Every reason is taken from the snapshot only: the listed-character count,
the TVmaze weight, that the title is a named flagship. Nothing in the file
claims anything about search volume, because there is none to cite.

**Not in the snapshot, so not pinned:** Clea (no show by that title; The
Cleaner and The Cleaning Lady list 2 and 1), Bridgerton, House of the Dragon.
Where a title has several entries only the one named is pinned (Shameless
(US) not (UK); Orphan Black not Echoes; Degrassi: The Next Generation not
Next Class; The Walking Dead not Fear the Walking Dead).

**Why not a rule.** Two rules were tried on the 2026-10-23 data and rejected.
Most listed characters (0019) fills the list with long-running soaps. TVmaze
weight, with or without a floor of listed characters, is general-audience
popularity: 89 shows tie at weight 100, so it picks Grey's Anatomy, NCIS and
Friends over The L Word, Orange is the New Black and Pose, and a floor of 2, 3
or 4 characters does not change that. A list is the one tool that says what
the owner means.

**Cost.** The list does not update itself. A show LezWatch renames or removes
drops out with a log line and its slot goes to the 0019 rule; a new flagship
show gets no page until someone adds it. Merging this after the pages of 0019
are live replaces pages, and each removed URL answers 404.

**Reversible.** Yes: delete the file and the 0019 rule is the whole rule.

## 0023 — Show pages link to each other, warn before the answer, and carry the App Store switch (2026-10-23)

**Status: accepted under decision A of the roadmap (owner, 2026-10-22). It
extends 0019 and 0020 and changes nothing they decided.** Numbered 0023
because 0022 is taken by the snippet change on its own branch.

**Decision.** Each show page gains three things. (1) A "More shows" list:
the shows before and after it in the published order (the order of the shows
index and the sitemap, wrapping at the ends) and the shows index, so every
page is linked from two others as well as from the index. The link text is
the show's title only. (2) A line before the closed answer, outside it:
"Spoiler warning: the answer below says which listed characters LezWatch.TV
records as dying, if any." It names no character and no outcome. (3) When
`APP_STORE_LIVE` is on, Safari's Smart App Banner tag and a link whose text is
`app_store.PRICE_COPY` ("Queer Frame for iPhone. $4.99 on the App Store."),
on the show pages and the shows index, with the same URL and tag as
`app_store.py`. Off, as it stays until Apple approves the app, no page
changes. `app_store.apply` still reads only the top-level pages, so no page
gets the tag twice. The tag is a `<meta>` and the page fetches nothing for it;
Safari itself may look the app up at Apple to draw the banner, as it already
does on the site's top-level pages when the switch is on. The privacy page's
"This website" section does not mention that yet, so it should be updated
before the switch is turned on.

**Why.** The pages had no links between shows, so a visitor or a crawler
reached a show only from the index. The spoiler control was the summary
label alone. The site's top-level pages got the banner when the switch is
on, but the show pages, which are the pages search sends people to, did not.

**Not done.** No badge image on the show pages: they load nothing, and
Apple's artwork license needs the app on sale. No new facts: every word on a
page still comes from the snapshot or is fixed copy.

**Reversible.** Yes: remove the template blocks and `neighbors`.

## 0024 — Show pages use the words people search with (2026-10-29)

**Status: proposed (agent, 2026-10-29), under decision A of the roadmap.
It extends 0019 and 0023 and keeps their spoiler rule.**

**Evidence.** Search Console for `sc-domain:queerframe.app`, 2026-10-22 to
2026-10-27: 23 impressions, 0 clicks, 11 show pages with at least one
impression (average position 6 to 19), and the only queries Google showed
were "lezwatch", "lezwatch.tv" and a misspelling; the rest were withheld as
too rare. That is too little to rank queries, so the wording below follows
the shapes people use for this question ("does <character> die in <show>",
"<show> lgbt characters", "<show> bury your gays"), not measured volume.

**Decision.** (1) Title: "Do any queer characters die in <show>?
Spoiler-free", falling back to shorter forms within 60 characters; the site
name is dropped from show titles. (2) Description: "Does she die in
<show>?", the listed-character count and up to three names, regulars first
and then in page order, never in an order a death could affect. (3) The
heading over the character list is "LGBTQ characters in <show>", and one
fixed sentence on every page names the bury-your-gays trope. LezWatch's own
trope name stays inside the answer, as before. (4) The one JSON-LD block is
an `@graph`: the BreadcrumbList, plus a schema.org TVSeries on show pages
(name, page, LezWatch.TV and TVmaze pages, years, seasons, genres,
countries, character names) and an ItemList on the shows index. No
FAQPage: its answer would put the spoiler in the structured data. (5) Up to
four "Shows like <show>" links: LezWatch.TV's similar shows that have a
page, then the most shared genres. Tropes are never used for similarity.
(6) With `APP_STORE_LIVE` off, one fixed sentence says the app is not on
the App Store yet, with no link; on, the 0023 link replaces it.

**Not done.** No pages beyond the 50 of 0021: the 0019 evidence rule
(eight weeks after indexing) still decides any expansion.

**Reversible.** Yes: restore the old title and description functions,
template lines and `related`.

## 0025 — Show pages for every show with enough to answer (2026-10-29)

**Status: accepted (owner, 2026-10-29: "Expand now"). It supersedes the
evidence rule in 0019 and 0020 (wait eight weeks after indexing before any
expansion) and the "Not done" line of 0024. The hand-picked list of 0021,
and everything 0019 to 0024 decided about what a page says, stand. Partly
reversed by 0028 (2026-11-03): the pages are still built and linked, but
only the hand-picked 50 are in the sitemap and open to indexing.**

**Decision.** After the pinned list, `qtv_pipeline.show_pages` builds every
show with at least 5 characters listed in the snapshot and a TVmaze match (a
TVmaze page URL), most listed first, ties to the lower LezWatch id. On the
2026-10-29 snapshot that is 363 pages: the 50 pins plus 313 others (349
shows meet the rule; 36 of them are pinned). Of 2,287 shows, 2,280 list a
character; most list one or two.

**Why 5 and a TVmaze match.** The point is pages with substance, not one per
show. At 5 or more listed characters the closed answer covers several
characters, the description names three and says there are more, and the
character list is worth reading; the TVmaze match makes the run status,
network and TVmaze credit real rather than "Unknown". The counts on that
snapshot, with a TVmaze match: 3 or more characters, 736 shows; 4, 492; 5,
349; 6, 249; 8, 139. Five gives a few hundred pages; 3 or 4 would add
hundreds of thin pages, and 6 or more would leave out shows with real
casts. No part of the rule looks at deaths.

**Pins stay.** The 50 hand-picked pages keep their URLs, first in the
published order and in their own section of the shows index, even where a
pin lists fewer than 5 characters (14 of them do), so no published page
answers 404.

**Floor and cap.** If the pins and the rule make fewer than 50 pages, the
most-listed other shows fill up to 50 (the 0019 rule); on real data this
does not happen. At most 600 pages are built (`DEFAULT_LIMIT`); a cut drops
the fewest-listed and is logged. The sitemap refuses more than 50,000 URLs.

**Scale.** The shows index lists the hand-picked shows, then every show A to
Z under a letter heading (a leading "The", "A" or "An" is ignored; titles
that start with a digit, a symbol or a non-Latin script go under "#"), with
a list of letters to jump to; the ItemList keeps the published order. The
characters are indexed once per build, so the whole site builds in under a
second locally. The largest page is about 29 KB and the index about 83 KB;
the site is about 4.8 MB.

**Reversible.** Yes: set `MIN_LISTED` high enough that no show meets it, and
the site returns to the 50 pins; the removed URLs answer 404.

## 0026 — The site's root is a home page; the data description moves to /data/ (2026-10-29)

**Status: accepted (owner, 2026-10-29: replace the "Queer Frame snapshot"
page at queerframe.app with a real landing page).**

**Decision.** `qtv_pipeline.site_index` writes two pages. `index.html`, at
https://queerframe.app/, is a home page: what Queer Frame is (a guide to TV
shows with queer women, non-binary and trans characters, with a spoiler-free,
tap-to-reveal answer to "Do any queer characters die?"), how it works (the
closed answer, Unknown is not "lives", no account and no tracking, the two
sources credited with "LezWatch.TV and TVmaze do not endorse this app"), links
into the show pages (the hand-picked list first, then A to Z, and the first
12 hand-picked titles), and one line saying the iPhone app is coming soon,
with no link. The old page's content (license notice, files, this build's
counts) moves to `data/index.html`, at https://queerframe.app/data/, linked
from the footer of every page. The data files keep their URLs at the root:
`snapshot.v1.json` and `snapshot.v1.json.sha256` are unchanged, and the app
fetches the first one there.

**The App Store switch.** The "coming soon" line is `app_store.INDEX_SLOT`.
With `APP_STORE_LIVE` on, `app_store.apply` replaces it with the badge and the
price, so the page never says "coming soon" beside the badge; off, no byte of
the site changes. `play_store.apply` places its link after the badge, or
after the slot while the App Store switch is off.

**Spoiler rule.** The home page names show titles and nothing about any
character: no answer, no character name, no `<details>`, in the body, the
title, the description or the Open Graph tags (tested, with a negative
control). It has no script at all, not even structured data, and no image:
Open Graph carries no `og:image`.

**Links that resolve.** The home page links into `/shows/` only when the
shows index was published beside it, and names only hand-picked shows whose
page exists, since the show-pages step may be skipped. The sitemap lists the
home page first.

**Reversible.** Yes: restore the old `render_index` and the anchor after the
heading; `/data/` would then answer 404.

## 0027 — Show page titles and descriptions answer the searched question (2026-10-30)

**Status: proposed (agent, 2026-10-30). It amends the title and description
parts of 0024 and keeps the spoiler rule of 0019 to 0026.**

**Evidence.** Search Console for `sc-domain:queerframe.app`, all days to
2026-10-30: 46 impressions in a week, average position about 9, 0 clicks,
20 pages with an impression. The queries Google showed: "who dies in the l
word" (2), "is lisa simpson a lesbian", "the 100 lesbian", "adriana
delgadillo grey's anatomy", and "lezwatch", "lezwatch.tv" and a misspelling
on the home page. That is too few to measure a click rate, so this is a
wording change toward the questions people asked, not a tested result.

**Decision.** (1) Show title: "Do any of the <n> queer characters in <show>
die?" when there are at least two listed characters and it fits in 60
characters; otherwise the 0024 forms. The count is of listed characters,
never of deaths. "Spoiler-free" leaves this form, since someone searching
"who dies in <show>" wants the answer, and the description says where it
is. (2) Description: "LezWatch.TV lists <n> LGBTQ characters in <show>,
including <name> (<identity>) ...", then "Who dies, if anyone, is behind a
spoiler warning." Names are still regulars first and never in an order a
death could affect. The identity comes from the gender and sexuality terms
the page's character list already shows (`show_pages.identity`), trusting
LezWatch.TV's scope (queer women and non-binary characters; owner,
2026-10-30): "Homosexual" or "Lesbian" with a gender term of "Cisgender" or
one ending in "Woman" is "lesbian"; with a non-binary, genderqueer, agender
or other gender term it is never "lesbian" and the gender term is used
("non-binary"); other named sexualities as given ("bisexual", "queer",
"pansexual"); otherwise a gender term that is not cisgender or unknown
("trans woman", "non-binary", "trans man"); anything else, no label. Never
"gay". Labelled names come
before more names, then bare names if a long title leaves no room. (3) The
home page description names LezWatch.TV as the source, since the searches
that reached it were for LezWatch.TV; the footer still says LezWatch.TV
does not endorse the site.

**Not changed.** No answer, death count, death year or death trope in a
title, description, heading or structured data; no FAQPage; the App Store
switch is off and the pages keep saying, with no link, that the app is not
on the App Store yet.

**Reversible.** Yes: restore the 0024 `show_title` and `show_description`
and the old home description.

## 0028 — Only the hand-picked show pages are open to search, for now (2026-11-03)

**Status: accepted (owner, 2026-11-03). It partly reverses 0025 ("Expand
now"): every page 0025 builds is still built and linked, but only the
hand-picked list of 0021 is in the sitemap. What a page says (0019 to 0027)
does not change.**

**Evidence.** Search Console for `sc-domain:queerframe.app`, 10-22 to
11-03: 96 impressions, 0 clicks, average position 9.3. Every impression
went to a hand-picked page (28 of them), the home page or /shows/; none
went to the 313 pages 0025 added on 10-30. URL Inspection called 9 of 9
sampled added pages "URL is unknown to Google". Google last read the sitemap
on 10-29, when it listed 51 URLs; it now lists 365. The added pages share
most of their text: at the median, about 68% of a page's words are
sentences found on at least 30% of pages. A young domain that suddenly
shows Google hundreds of similar template pages is the most plausible cause
of Trout Truck's fall of about 97% in impressions on 10-22. That cause was
never confirmed, so this is a hedge, not a measured fix.

**Decision.** `show_pages.indexed_show_ids` is the one place that decides
which show pages may be indexed: the hand-picked shows that were built
(without a pinned list, the first 50 pages in the published order). The
sitemap lists the home page, /shows/ and those pages, and no other show
page. Every other show page carries `<meta name="robots"
content="noindex,follow">`. It stays built, keeps its URL and canonical, and
is still linked from the shows index (which the home page links to) and
from the pages next to it, so search engines can still reach it and follow
its links. On the 2026-11-03
snapshot the sitemap goes from 365 URLs to 52: 50 show pages are indexed and
313 are held back. Privacy, terms, support and /data/ carry no robots tag
and stay out of the sitemap, as before. The site has no IndexNow key and
pings nothing, so the sitemap is the only list search engines are given.

**The check.** `show_pages.index_problems` runs on every build and refuses
it if the sitemap and the robots tags disagree: a page in the sitemap with a
robots tag, a page left out without exactly `noindex,follow`, a sitemap URL
that is not a built page, or a sitemap without the home page or /shows/.
`tests/test_show_pages_indexing.py` has negative controls that break each
side and assert the build is refused.

**How to widen.** In `show_pages.py`, add LezWatch ids to `INDEX_EXTRA_IDS`
(by list), or set `INDEX_MIN_LISTED` so every built show with at least that
many listed characters is indexed (by rule). Both go through a reviewed PR,
and the check keeps the sitemap and the tags in step. Setting
`INDEX_MIN_LISTED` to `MIN_LISTED` (5) undoes this decision.

**When to widen.** After Google has read the 52-URL sitemap, the
hand-picked pages need steady clicks for 4 weeks: at least one click in
each of 4 weeks in a row in Search Console, with weekly impressions not
falling. Then open the held-back pages in batches of about 50, most listed
characters first, and wait 2 weeks between batches. Stop and roll back the
last batch if the hand-picked pages' impressions fall. Next look: about
11-17.

**Not changed.** Page content, titles, descriptions, structured data, the
shows index, the app and the App Store material. Do not resubmit the
sitemap in Search Console until this is live; after that, resubmitting is
fine.

**Reversible.** Yes, with one constant (see "How to widen").

## 0029 — Each show page opens with a sentence only that show can have (2026-11-04)

**Status: proposed (agent, 2026-11-04). It extends 0024 and 0027 and keeps
the spoiler rule of 0019 to 0028. Indexing (0028) does not change.**

**Evidence.** The 2026-11-03 search review found that the opening paragraph
of every show page was the same except for the show's name, and that at the
median about 68% of a page's words are sentences found on at least 30% of
pages. Measured again on the 2026-11-04 snapshot (363 pages, sentences split
on end punctuation, the same 30% threshold): the median repeated share falls
from 65.0% to 60.6%, and the median of show-specific words rises from 215 to
248. Most of what remains is the shared credits and license block, which
this change does not touch (shortening it needs a licensing sign-off).

**Decision.** `show_pages.opening` writes the page's first paragraph, right
under the heading: "LezWatch.TV lists <n> queer characters in <show>
(<network>, <years>), including <name> and <name>." then, from TVmaze, "Its
most recent episode on TVmaze aired on <date> (season <s>, episode <e>),
and the next is listed for <date>." ("last" instead of "most recent" when
TVmaze says the show has ended and lists no next episode). The count is of
listed characters, as in the title. The names are the first two in the
description's order (regulars first, then the page's order), never an order
a death could affect. The network is LezWatch.TV's, then TVmaze's only when
the schedule is known, as in the facts list. The fixed paragraph after it is
shorter and still names the bury-your-gays trope (0024).

**What it never says.** No death, death count, death year or death trope,
and no episode name (one can give the answer away: "Dead Air"). A test swaps
every death record and death tally and asserts no opening changes.

**Absence.** A fact the snapshot lacks is left out of the sentence, never
printed: no years, no network, no TVmaze match, an unreadable date or a
missing season or episode number each make the sentence shorter. A show
with none of them gets "LezWatch.TV lists one queer character in <show>:
<name>." A start year with no end year and no "on air" flag says "from
<year>", never "to present". The facts list keeps saying "Not recorded"
where a value is missing, as before.

**Not changed.** The title, description, structured data, the closed answer,
the facts list, the credits and license block, the sitemap and robots tags,
the shows index, the home page and the app.

**Reversible.** Yes: restore the old first paragraph in `show.html.j2` and
drop `opening`.

## 0030 — A death counts for a show only when it falls in that show (2026-11-05)

**Evidence.** The 2026-11-05 quality audit found show pages counting a
death from another show. The L Word: Generation Q said "Yes. 1 of 42 listed
characters dies: Dana Fairbanks." Her recorded death (2007) is in The L
Word; LezWatch.TV links her to Generation Q only as a 2022 guest. Supergirl
counted Sara Lance (Arrow and Legends) and Nora West-Allen (The Flash), and
Batwoman counted Sara Lance. LezWatch.TV records a death on the character,
not on a show.

**Decision.** For a character linked to more than one show, the death
counts for a show only when a death year is one of the character's years in
that show (the link's `years`, already in the snapshot). Otherwise the
character's line says Unknown, names the recorded death year, and says it
is not in a year the character appears in this show; a note under the
headline says how many such characters are not counted. A death with no
year, or a link with no years, is also Unknown for a multi-show character:
the snapshot cannot place it, so the page does not guess either way. A
character linked to one show keeps its death, as before. On the 2026-11-04
snapshot this changes the headline on 7 of 363 pages (Batwoman, Scandal,
Steven Universe, Supergirl, The L Word: Generation Q, The Vampire Diaries,
Vis a Vis); 3 of them move from "Yes" to "Unknown".

**Also.** Every show page now says, beside its credit to LezWatch.TV, that
LezWatch.TV covers queer women, non-binary and trans characters, so the
page does not list cisgender gay and bisexual men. The characters heading
says "Queer women, non-binary and trans characters in <show>" instead of
"LGBTQ characters in <show>". The answer element carries `data-nosnippet`,
so a search engine does not quote it.

**Not changed.** The app (the same rule goes into `Presentation.showDeaths`
in a later build), the title, description, opening and selection.

**Reversible.** Yes: drop the `show_years` check in `_death_status`.

## 0031 — Show-page facts: TVmaze's season count for an ended show, the trigger level, one survival sentence (2026-11-05)

**Status: accepted (Chelsea, decision D6, 2026-11-05).**

**Evidence.** The 2026-11-05 quality audit found LezWatch.TV season counts
that are wrong for ended shows: Wentworth "11" (it had 8 by most sources;
TVmaze's last season is 9), Cobra Kai "4" (6; it ended February 13, 2025),
Bad Girls "5" (8), and 69 pages saying "Seasons: Not recorded" two lines
under an opening that names the latest season from TVmaze. It also found
that no page showed LezWatch.TV's trigger-warning level, and that 150
"Yes" answers printed "LezWatch.TV records deaths, not survival." twice in
a row.

**Decision.**

- Seasons (`seasons_fact`). TVmaze's season number is the season of the
  latest aired episode it lists (`schedule.previous_episode.season`, already
  in the snapshot; no new request to TVmaze). For a show TVmaze lists as
  Ended, when that number differs from LezWatch's count, the page shows
  TVmaze's, in a row labeled "Seasons, per TVmaze". When LezWatch has no
  count, TVmaze's number fills it, as "3" for an ended show and "3 so far"
  for any other. A running show keeps LezWatch's count, since a next season
  may be announced before TVmaze lists it. A TVmaze season number of 1900 or
  more is a year (soaps and anime numbered by year), not a count, and is
  never used; a show with neither stays "Not recorded". The schema.org
  `numberOfSeasons` uses the same number. There is no hand-kept override
  file: the rule is the only source of a changed number.
- Trigger warning. A facts row, "Trigger warning, per LezWatch.TV", shows
  LezWatch.TV's level (Low, Medium or High), or "Not rated" when none is
  recorded. The three levels rate how intense a show is and name no event,
  so they can sit outside the answer. Any other trigger term is not printed
  anywhere on the page (it could name a death); the row then says "See
  LezWatch.TV". On the 2026-11-05 snapshot all 192 recorded trigger terms
  are one of the three levels, and 50 of the 363 pages show one.
- The note under a "Yes" answer now says only "For the other N, the answer
  is unknown." The fixed line under it already says why.

On the 2026-11-05 snapshot the Seasons row changes on 93 of 363 pages.
The four record errors found in LezWatch.TV's own data (Wentworth's and
Cobra Kai's season counts, Buffy on The CW, and the year of Dana Fairbanks's
death) are to be reported to LezWatch.TV by Chelsea; this rule does not wait
for them.

**Not changed.** The network. It stays LezWatch.TV's stations first, then
TVmaze's only when LezWatch.TV lists none, in both the facts row and the
opening sentence, as in 0029. Chelsea chose this on 2026-11-05 after a trial
of TVmaze's network showed TVmaze names a show's current home (The L Word:
"Paramount+ with Showtime"). Buffy's "The CW" is left to LezWatch.TV to
correct. Also not changed: the app, the years row, the title, description
and selection. A season count from TVmaze can still differ from a show's
official count where TVmaze numbers seasons differently (Wentworth's final
20 episodes are season 8 in most sources and seasons 8 and 9 on TVmaze); the
label says whose number it is.

**Reversible.** Yes: `seasons_fact` returns LezWatch's count, and the
trigger row is dropped from `_facts`.

## 0032 — The apps follow 0030, and say what a trigger-warning level means (2026-11-05)

**Evidence.** 0030 changed the show pages only. The iOS and Android apps
still counted a death from another show: The L Word: Generation Q's reveal
said "1 of 42 listed characters has a recorded death" (Dana Fairbanks, who
dies in The L Word). The show screen also printed LezWatch.TV's trigger
level as a bare word under "Trigger warnings" ("High"), and the store
listings promised "content notes".

**Decision.** `Presentation.deathPlacement` (GuideCore) and its Kotlin
port apply 0030's rule to the reveal, the show summary and the "no recorded
deaths" filter. A death the snapshot places in another show (no death year
among the character's years in this show) is not counted. The reveal says
it is not recorded in this show, and a note says how many are left out. The
filter is stricter than the reveal: a death the snapshot cannot place at
all (no death year, or a link with no years) still keeps the show out, so
the filter never admits a show on a guess. On the 2026-11-05 snapshot the
reveal changes for 21 of 2,289 shows; 13 of them move from "Yes" to "Not
recorded".

The show screen's heading is "LezWatch.TV trigger-warning level". The level
is followed by LezWatch.TV's own description of it, quoted from its page
for that level, or "Not rated" with a line saying that does not mean the
show has no difficult content. The store listings and the support page say
"trigger-warning level" instead of "content notes". The Android app also
gets "Happiness then Tragedy" and "None!" behind the reveal, as on iOS
(#112).

**Not changed.** No link to LezWatch.TV's level pages: the app source names
one host (SourceTreeGuardTests), so adding one is a separate decision.

**Reversible.** Yes: `deathPlacement` returning "only show" for every
recorded death restores the old count.

## 0033 — One airing-now page, /airing/, open to search (2026-11-05)

**Status: proposed (agent, 2026-11-05), from the Stage 2 web plan
(`qf-stage2-plan-2026-11-05.md`, section 4.2) with the owner's choice of
"indexable, soaps under their own heading". It adds one URL and keeps the
spoiler rule of 0019 to 0030. 0028's hold on the show pages does not change.**

**Evidence.** On the 2026-11-05 snapshot, 43 shows have a TVmaze next
episode between November 5, 2026 and March 31, 2027. 42 of them are marked
on air by LezWatch.TV. The odd one is Law & Order: LezWatch.TV ends it in
2010 and TVmaze lists the revival (the issue #52 pattern). 9 of the 42 are
season premieres (Shetland, Yellowjackets, P-Valley, Only Murders in the
Building, Emily in Paris, The Rookie, Your Friendly Neighborhood
Spider-Man, Common Side Effects, High Potential) and 11 are soaps or
telenovelas. 22 of the 42 have a show page. New-episode reminders and the Up
Next widget are the app's features this page leads to.

**Decision.** `airing_page.py` builds `airing/index.html` inside
`show_pages.render_site`, from the snapshot and nothing else (no request).
A show is listed when LezWatch.TV marks it on air, its LezWatch end year
(if any) is not before the episode's year, TVmaze has a schedule for it,
and its next episode falls between the snapshot's date and the last day of
the month four months later. The window rolls with each nightly build. The
page groups season premieres (episode 1 of a numbered season), then other
new episodes, then soaps and telenovelas (LezWatch.TV genres `soap-opera`
and `telenovela`), each by date and then A to Z. A line gives the title
(linked to its show page when one is built, otherwise to LezWatch.TV), the
network, the date as "Friday, November 20, 2026" in a `<time>` element, the
season and episode when TVmaze gives both (never for a soap), and how many
queer characters LezWatch.TV lists. Shows left out by the on-air rule are
named in the build log.

**What it never says.** No episode name ("Dead Air"). No character at all,
so no character's years, which would say who is still there in the new
season. No trope, death record, death count or answer element, and no
order a death could change. A test swaps every death record and asserts not
a byte of the page changes; negative controls plant an episode name, a
character, her years and a trope and assert the check catches each.

**Absence.** A show with no TVmaze date is not listed, and one sentence says
that does not mean it is not coming back. A missing network, season or
episode number, or character count shortens the line. A build with no
TVmaze schedule at all says so, never "nothing airs".

**Indexing and links.** `/airing/` is in the sitemap after `/shows/` and
carries no robots tag. `index_problems` now also refuses a build where the
page is built but not listed, listed but not built, or tagged. The home
page's "Find a show" list and the shows index link to it. It is one page, not
a family of templates, so 0028's reason for holding pages back does not
apply.

**The app and privacy.** Switch off: one sentence says the iPhone app does
new-episode reminders and the Up Next widget and is not on the App Store
yet, with no link. Switch on: the plain App Store URL from `app_store.py`,
with no campaign or tracking parameter, and the Smart App Banner tag, as on
the show pages. No script, image, analytics or request to another host. The
page credits TVmaze under CC BY-SA 4.0 for the dates, and the footer carries
every source credit.

**Not changed.** The show pages, their selection and indexing, the app,
the workflow (the page is built by the existing show-pages step) and the
privacy page.

**Reversible.** Yes: `render_site(..., airing=False)` drops the page, its
sitemap entry and both links.

## 0034 — Announce new and changed pages to IndexNow after each deploy (2026-11-05)

**Evidence.** IndexNow is how a site tells Bing (which ChatGPT search leans
on) and the other participating engines that a page is new or changed,
instead of waiting for the next crawl. Trout Truck, Next Home Game, Lake
Notice and Tide Hours run the same `indexnow.py`; their runs on 2026-11-04
and 2026-11-05 got HTTP 200 or 202. 0028 said this site has no IndexNow key
and pings nothing; this entry changes that, and nothing else in 0028.

**Decision.** Every page's footer carries the build date and the sitemap's
`lastmod` is that same date, so neither says whether a page changed. A new
step in `snapshot.yml`, after the site is assembled and before the Pages
upload, copies the key file to the site root and writes `lastmod.json`: a
SHA-256 of each sitemap page with the one footer sentence "It was last
built from the sources on <date>." taken out. Any other date on a page
still counts as content. It then compares that with the live
`lastmod.json` and keeps the sitemap pages that are new or whose
fingerprint changed. A separate `indexnow` job, which needs `deploy` and
has read-only permissions and no secret, submits the list. A rebuild of
unchanged data announces nothing and sends no request, except the
airing-now page (0033): its window starts on the build day, so a build on
a new day changes it and it is announced, one URL a night. Only https URLs on
queerframe.app, only built pages without a robots noindex (so the held-back
show pages are never sent), at most 10,000 a request. If the live
`lastmod.json` cannot be read, nothing is sent. The first deploy finds no
live copy (404) and announces every sitemap page once. The script exits 0
on any problem and prints a notice, so the snapshot always publishes.

**The check.** `tests/test_indexnow.py` builds the fixture site twice with
only the build date changed and requires identical fingerprints for every
page but `/airing/`, and an empty submission for a same-day rebuild, so a
reworded footer fails CI instead of announcing every page every night. A changed show title in the same test does select
pages.

**Not changed.** No analytics, no third-party request from any page, no
page text. The key file is public by design.

**Reversible.** Yes: delete the two build steps, the `indexnow` job and the
key file.

## 0035 — Show pages list each character with an anchor and "played by" (2026-11-05)

**Status: accepted (Chelsea approved the Stage 2 plan's character-list change, 2026-11-05).**

**Evidence.** Of the 17 Search Console impressions from 2026-10-20 to
2026-11-05 that came with a named query, 8 were for a character ("candy
ferocity", "sense8 lila", "molly milkovich gender", "adriana delgadillo
grey's anatomy", "faking it lauren", "is lisa simpson a lesbian"), at
positions 8 to 50. Every one of those characters is already on a hand-picked
show page, as a bare line with no actor.

**Decision.** On existing show pages only (no new URL), the character list
outside the answer gives each character, regulars first:

- a link anchor from the character's LezWatch slug (`#candy-ferocity`). It
  is the same from build to build and unique on the page: a slug that is not
  a plain slug, is reserved (`main`) or repeats one earlier on the page
  falls back to `character-<LezWatch id>`, then a `-2` suffix;
- "played by <actor>", with the actor names exactly as LezWatch.TV gives
  them. An actor id that did not resolve to a name is left out, and a
  character with no named actor gets no clause, never a placeholder. Actor
  names are plain text; there are no actor pages.

The list never shows a character's years in the show (of the 711
dead-character links that have years, 63% end before the show does, so
years give a death away), a death date or year, or any cliche or trope. The
answer stays in the closed `<details>`. LezWatch.TV attribution and the
no-analytics rule are unchanged.

**Tests.** `test_show_pages_characters.py`: a planted character year, a
death date and a death-revealing cliche must each be caught by the leak
checker when sabotaged into the list; swapping every death record leaves the
list byte for byte the same; anchors are unique per page, and a repeated
anchor is caught.

**Reversible.** Yes: the template's list goes back to the plain line.

## 0036 — The Good Wife takes the one filled pin from The Simpsons (2026-11-05)

**Status: accepted (owner, 2026-11-05: option A of the indexing review).
It changes one entry of the hand-picked list of 0021. Indexing (0028) and
the cap of 50 do not change.**

**Evidence.** Search Console for `sc-domain:queerframe.app`, pages, 28 days
to 2026-11-05 (`dataState: all`), read with the read-only Search Console
scope. The Good Wife's page earned 9 impressions at an average position of
3 while it carried `noindex,follow`, the most of any held-back page (the
next ones have 1 or 2 each). Its noindex is now taking it out of Google's
index. The Simpsons, the one pin that no owner list named (0021 gave it the
last slot by TVmaze weight), earned 2 impressions at an average position of
16. The snapshot lists 12 queer characters for The Good Wife and 25 for The
Simpsons.

**Why this pin.** Nineteen of the 49 named flagships earned no impressions
in those 28 days, so by impressions alone several pins are weaker than The
Simpsons. They are on the owner's list of flagship titles, and the site's
search data starts on 2026-10-22, so a few quiet weeks say little about
them. The
Simpsons is the one slot that a rule filled rather than the owner, which
makes it the one this data can overrule without second-guessing that list.

**Decision.** In `pipeline/data/show_pages_pinned.json`, entry 50 is The
Good Wife (LezWatch id 69) in place of The Simpsons (id 4082), in the same
position. The Good Wife's page is in the sitemap and carries no robots tag;
The Simpsons' page is still built (25 listed characters meet the inclusion
rule of 0025), keeps its URL and links, and carries `noindex,follow`. The
sitemap stays at 52 URLs. `index_problems` keeps the sitemap and the tags in
step, as before.

**Not changed.** Page content, titles and descriptions, the other 49 pins,
`INDEX_EXTRA_IDS`, `INDEX_MIN_LISTED`, the app.

**Reversible.** Yes: restore the entry. When the held-back pages open in
batches (0028, "When to widen"), The Simpsons comes back on its own.

## 0037 — Show pages date the next episode, and name a season premiere (2026-11-05)

**Status: proposed (agent, 2026-11-05). It adds one facts row and one
clause to the 0029 opening, and keeps the spoiler rule of 0019 to 0035.
Selection (0021, 0025) and indexing (0028, 0036) do not change.**

**Evidence.** On the 2026-11-05 snapshot, 9 shows have a TVmaze season
premiere from November 2026 through February 2027 (the airing page's
season-premiere group, 0033). Three have a show page: Yellowjackets
(season 4, November 20, 2026; pinned and indexed), Only Murders in the
Building (season 6, December 8, 2026) and The Rookie (season 9, January 6,
2027), both held back with `noindex,follow`. Each page has its character
list with "played by" (0035) and full facts, but said only that "the next
is listed for <date>", never that the date opens a new season, and the
facts list had no date at all. The other six (Shetland, P-Valley, Emily in
Paris, Your Friendly Neighborhood Spider-Man, Common Side Effects, High
Potential) list 1 to 3 characters, under the 5 of 0025, so they get no page
and the airing page links them to LezWatch.TV.

**Decision.** A facts row, "Next episode, per TVmaze", follows the run
status (`show_pages.next_episode_fact`): "Season 4 premiere, Friday,
November 20, 2026" for episode 1 of a numbered season, "Season 10, episode
4, Thursday, November 5, 2026" otherwise, and only the date for a soap or
telenovela (0033's genres) or when a number is missing or is a year. The
opening says "and the first episode of season 4 is listed for November 20,
2026" in place of "and the next is listed for" when the next episode is a
premiere. Both come from the snapshot's TVmaze schedule; there is no new
source and no new request. On the 2026-11-05 snapshot 22 of 363 show pages
change; the airing page does not.

**Absence.** No row when TVmaze has no schedule, lists no next episode,
gives an unreadable date or a date before the snapshot's day (a stale
listing). "No next episode listed" is not a value, so the row is left out
rather than printed as "Not recorded".

**What it never says.** No episode name, no "final season" or other claim
TVmaze's schedule does not carry, and nothing a death record decides (a test
swaps every death record and asserts the row and opening do not change).

**Not changed.** Which shows get pages, and which pages are indexed. The
premiering held-back pages stay `noindex,follow` until 0028's "When to
widen" test is met; opening them early is Chelsea's call. Also not changed:
the airing page, the pins, the app.

**Reversible.** Yes: `_facts` without `today`, and the old opening clause.

## 0038 — The website gets its own look: the app icon's colors, a condensed title face, a sealed answer (2026-11-05)

**Status: proposed (agent, 2026-11-05). Visual and structural only: no URL,
`<title>`, H1 or meta description changes, and the spoiler rule of 0019 to
0037 holds. It replaces the "system colors only" rule the stylesheet test
held since 0019.**

**Why.** The pages used the browser's own colors and font, so they looked
like an unstyled document and like nothing else Queer Frame makes. The app
icon (aubergine, coral, a diagonal split, a cream play triangle) is the one
brand mark Queer Frame has; the site did not use it anywhere, not even as a
browser-tab icon. The portfolio also has a live App Store 4.3(a) "template"
problem, so each product's identity is chosen from its own subject.

**Decision.** One stylesheet, still inline and still loading nothing:
- Palette from the icon. Light: paper #f6f1fa, ink #2b1740, links #6a2c9c,
  coral #ff6f4f for bars and edges only (never text on paper). Dark: paper
  #1d1027, ink #f3ecf7, links #d9b8ff, coral #ff8a6b. Every text pair is
  WCAG AA (4.5:1) and every border and focus ring 3:1, in both schemes,
  checked by `tests/test_site_identity.py` with negative controls.
- Type: system fonts only. Titles in a heavy condensed face (Avenir Next
  Condensed on Apple devices, Roboto Condensed elsewhere, then the system
  font); body text in the system font. No web font, so no request.
- The one bold element is the answer box: a thick aubergine frame (coral in
  dark mode) whose summary bar carries the icon's diagonal corner. The CSS
  never styles a closed answer's content: no `::details-content`, no
  generated text, no display or position rule on the answer body (tested).
  Opening it fades the answer in, only when reduced motion is not asked for.
- A header mark: the icon drawn as a 32 px inline SVG, `aria-hidden`, next
  to the unchanged "Queer Frame" link. The same drawing is `/favicon.svg`,
  named by a `<link rel="icon">` on every generated page, served from this site.
- Forced-colors mode (Windows high contrast) hands every color back to the
  system's, as the old rule did.
- A not-found page, `/404.html`, which GitHub Pages serves for any address
  with no page: `noindex`, no canonical, absolute links home and, when they
  are published, to the A to Z list and the airing page.
- The privacy, support and terms pages share the palette, the mark and a
  link home. Their words do not change, and they still have no `<link>`:
  privacy and support are the App Store's URLs, and GuideCore's
  AppStoreReadinessTests hold them to no requests of their own.

**Not changed.** Titles, headings, descriptions, structured data, which
pages exist (apart from the 404), indexing, the app. Every page's bytes
change, so the next IndexNow run (0034) announces every sitemap page once.

**Reversible.** Yes: the previous `style.css`, base template and static
page styles; delete `404.html.j2`, `mark.svg` and the two `write_site`
lines.

## 0039 — About gets an "Email support" row, on iOS and Android (2026-11-06)

**Status: proposed (agent, 2026-11-06). Branch only; it merges when
Chelsea decides, since the app may be in or near App Review.**

**Evidence.** The 2026-11-05 app parity audit found no in-app way to write
to the developer (0 `mailto:` in the app). About had a "Support" button that
opens the support page in the browser, and that page lists the address
(0015), so reaching a person took two apps and a copy. Family Greenhouse,
the portfolio's reference app, has a direct help path.

**Decision.** A row, "Email support", follows "Rate <app name>" in About's
Version section on both platforms. It hands a `mailto:` link to the system
(iOS `openURL`, Android `ACTION_SENDTO`), so the person's own mail app opens
a new message to `chelsea@chelseakr.com` with the subject "<app name>
<version>". The link is built in one tested place per platform (GuideCore
`SupportEmail`, the Android core's `SupportEmail`), and a test checks the
address against the support page and the Play listing. When no mail app
can take it, the row opens the support page instead.

**Privacy.** The app sends nothing: a `mailto:` link names no host and makes
no request (the one-host guards are unchanged), and the draft carries only
the app name and version, never the device model, OS version, favorites or
anything else. The person can edit the subject or not send it.

**Absence.** With no version available, the subject is the app name alone,
not a placeholder.

**Not changed.** The privacy label and Data safety answers, the App Store
and Play copy, the screenshots (the Version section is below the fold on
both About screenshots), and the purchase model: paid up front with no
in-app purchase (0003, 0011, 0018), so there is nothing to restore and no
"Restore purchases" button, by design.

**Reversible.** Yes: remove the row and the two `SupportEmail` files.

## 0040 — The apps take the website's aubergine accent, with coral as an edge (2026-11-06)

**Status: proposed (agent, 2026-11-06), for 1.0.1. Chelsea chose this on
2026-11-06 (option a): keep blue through App Review, then move the apps to
the website's look. 1.0.0 shipped blue; this changes no store copy.**

**Evidence.** queerframe.app's identity (0038, PR #121) is the app icon's
aubergine and coral: links #6A2C9C in light and #D9B8FF in dark, coral only
for bars and edges. The apps still used the blue chosen for contrast in
`AccessibleStyle.swift` (#0057B3 / #73B8FF), so the site and the app it
sells looked like two products. The app parity audit (2026-11-05) ranked
matching the site's look as QF's fourth gap, and the 4.3(a) template risk
says each app should take its own site's palette rather than a shared one.

**Decision.** One accent pair everywhere the apps draw one: the iOS tint
(`accessibleAccent`), the iOS widget (`WidgetColors.accent`), the Android
theme (`QfColors`, used as Material `primary`) and the Android widget.
Light #6A2C9C (8.6:1 on white, 6.9:1 on the darkest Android surface),
dark #D9B8FF (12.3:1 on black, 7.7:1 on the lightest dark surface). On an
accent fill, iOS `.borderedProminent` labels and Android `onPrimary` are
white in light and #1D1027 in dark, because white on the lilac is only
1.7:1 (the old blue's white label was 2.1:1). Android's containers (the
selected tab's indicator, the Reveal button) become lilac #ECE3F4 with
#2B1740 in light and #3A2650 with #F3ECF7 in dark. Coral (#FF6F4F light,
#FF8A6B dark) appears once per app, as a 2-point edge around the closed
Reveal control, as the site frames its sealed answer. It is never text: it
is under 3:1 on white.

**Tests.** `tests/test_app_accent_contrast.py` (in `make policy`) reads the
colors from the Swift and Kotlin sources and asserts the same pair on all
four surfaces with no blue left, 4.5:1 for every accent text, link and
selected-tab pair and every label on a fill in both schemes, and coral only
in a stroke or border. Each checker has a negative control that sabotages
the real source. The iOS accessibility audit (`make a11y`) still measures
the drawn screens.

**Not changed.** The app icon, backgrounds, text and subdued colors, the
spoiler rule (the edge is drawn on the closed button; nothing of the answer
is built until the tap), layout, App Store and Play listing text. No new
in-app mark: the apps had none to update. The App Store and Play
screenshots show blue until they are re-shot (an owner step).

**Reversible.** Yes: the four color definitions and the two edge modifiers.

## 0041 — The snapshot places each recorded death in a season and episode (2026-11-06)

**Status: proposed (agent, 2026-11-06). Step 1 of the 1.1 "so far" feature
Chelsea approved on 2026-11-06 (growth/qf-progress-and-stats-2026-11-06.md,
decisions 1A to 4A). Data only: no app screen and no website page changes.
0040 is the 1.0.1 app accent.**

**Evidence.** LezWatch.TV records a full date for every recorded death, and
the date is the episode's air date. On the 2026-11-06 snapshot with TVmaze's
episode lists for the 390 joined shows that have a death, this pipeline's
matcher places 470 of the 696 death events (character x date x show, under
0030) at the episode level (67.5%): 435 one episode, 33 "episode 7 or 8"
(two aired the same day) and 2 specials. 107 (15.4%) place in a season only,
mostly streaming seasons released at once, 117 (16.8%) cannot be placed (56
of them are on shows with no TVmaze join and 23 fall in none of the
character's shows), and 2 crossover dates land on an episode of the other
show. On the 50 pinned shows it is 77 of 91 (84.6%) at the episode level, 12
season only and 2 not placed. Moving every date 3 days later, only 6.3% of
the 617 dates with an episode list still place at the episode level, against
76.2% as recorded.

**Decision.** `qtv fetch` also fetches `/shows/{id}/episodes?specials=1` for
each joined show with a recorded death, through the same paced client (one
request a second), and caches only `season`, `number`, `airdate` and `type`
(no names, summaries or images). It refreshes a list the way it refreshes a
show: always on a full run, otherwise only for a running show or one TVmaze's
`/updates/shows` lists. The first run is about 400 requests; a nightly run
adds only the running shows with a death. `qtv build` matches each death date
to the list (`pipeline/src/qtv_pipeline/episodes.py` has the rules) and adds
three optional fields: `placements` on each `death.dates[]` entry (precision
`episode`, `episode_pair`, `special`, `season`, `unplaced` or `other_show`,
with the season, the episode numbers and the reason), `episode_counts` on
each show (numbered regular episodes per season; null when no list was
fetched), and `coverage.placements` with the counts above.

**The placebo control is a gate.** Every build also runs the matcher on each
date moved 3 days later. When at least 50 dates have an episode list and 10%
or more of the moved dates still place at the episode level, the build
refuses: a matcher that matches anything would otherwise pass as accurate.

**Edge cases.** A whole-season drop (3 or more episodes of one season on one
day) is the season, never episode 1. A crossover date stays in the show where
it lands on an episode, when exactly one does, and is `other_show` in the
rest. A character with several death dates gets a placement for each; a date
says the character died at some point, and nothing in the snapshot says
"still dead". A shared TVmaze id (`schedule_known: false`) is not matched, for
the same reason its schedule is not shown.

**Schema version.** Stays "1". The fields are optional and additive, which
schema/README.md says does not bump the major version, and the 1.0.0 apps
refuse any version but "1". GuideCore's `Snapshot.swift` and
`SnapshotDecoder.swift` are unchanged since the v1.0.0 tag; its
PlacementFieldsCompatibilityTests and Android's PlacementFieldsCompatibilityTest
decode the v1 fixture with the new fields and get the same snapshot as without.

**Not changed.** The website (a test renders every page with and without the
new fields and compares them byte for byte), the apps, the 0030 rule, and
TVmaze's terms (CC BY-SA 4.0, which the snapshot already carries).

**Reversible.** Yes: drop the `sync_episodes` call and `_place_deaths`. A
reader treats the absent fields as "not computed".

## 0042 — A dated findings page on when queer characters die, and a press page (2026-11-06)

**Status: approved by Chelsea (2026-11-06) for findings A to C, on one dated
page, without the non-binary result. Branch only until she merges it.**

**Evidence.** The 2026-11-06 research
(`_agent-tools/growth/qf-progress-and-stats-2026-11-06.md`) matched LezWatch.TV
death dates to TVmaze episode air dates. Recomputed here from the snapshot of
2026-11-06T23:21:02Z and the TVmaze episode lists read that day: of 142 regulars'
deaths placed in an episode, 50 (35%) fall in a season finale, against 8% of
their shows' episodes; guests 11 of 165 (7%), against 8%. The first season holds
27% of placed deaths and 28% of episodes. In ended shows, 32 of 329 deaths (10%)
fall in the series finale, against 3%. LezWatch.TV publishes no statistic that
uses episode or season structure, so these need TVmaze and are new.

**Decision.** `/findings/finales/` states findings A (the headline), B (spread
across seasons) and C (series finales, a supporting line with its sample size),
with the date, method, definitions and caveats on the page, and a counts-only
CSV, `/findings/finales/finales.csv`. Page and CSV are adapted from TVmaze's
CC BY-SA 4.0 data, so both are CC BY-SA 4.0; LezWatch.TV and TVmaze are named
and linked in the text as well as in the footer. `/press/` gives a one-paragraph
description, key facts (price, platform, no data collected, sources), the
findings headline, the contact address, and the app icon and App Store
screenshots from this repository. Both are in the sitemap and linked from the
footer of every generated page.

**Frozen, not nightly.** `qtv_pipeline.findings compute` writes
`pipeline/data/findings_finales.json` from a snapshot and a directory of TVmaze
episode lists; the site build renders the pages from that file. Published
claims change only when the owner regenerates it, and a test pins the approved
figures so a regeneration is a visible change. The templates hold no typed
number (a test fails on any digit outside a template expression).

**Never on the page.** No character, show or episode name, and no list of
deaths (one would be a spoiler list); the data file holds counts only and a
test checks every string in it. Not the non-binary result, which may reflect
recording practice and is sensitive. Not the streaming-versus-broadcast death
rate, which showed no clear difference.

**Reversible.** Yes: drop the two templates, `findings.py`, the data file, the
two sitemap entries and the footer links.

## 0045 — Show page titles lead with the LGBTQ characters, then ask the question (2026-11-06)

**Status: proposed (agent, 2026-11-06). It amends the title and description
wording of 0027 and keeps the spoiler rule of 0019 to 0027.**

**Evidence.** Search Console for `sc-domain:queerframe.app`, 10-09 to 11-06:
397 impressions, 4 clicks, impression-weighted position 7.8, 118 pages. 278 of
the impressions came on 11-05 and 11-06. Google reported a query for 50 of
them: 23 were show-level ("the mentalist lgbt characters", "are there gay
characters in vampire diaries"), 12 asked about one character ("is amanda
wagner gay", "is julie gay in from"), 7 were a character name, 4 asked about
deaths ("who dies in the l word") and 4 were for LezWatch.TV. The 0027 title
("Do any of the 7 queer characters in Will Trent die?") led with the shape of
4 of those 50. The sample is small, so this is a wording change toward the
searches, not a tested result.

**Decision.** (1) Title: "<n> LGBTQ characters in <show>. Do any die? No
spoilers" when there are at least two listed characters and it fits in 60
characters; then "<n> LGBTQ characters in <show>. Do any die?"; then the same
without the count; then "<show> LGBTQ characters", with or without "no
spoilers". The count is of listed characters, never of deaths. (2)
Description: as 0027 (count, up to three names with the identity the page
shows, regulars first), ending with one fixed sentence, "Whether anyone dies
stays hidden until you tap." A description under 120 characters gets a second
fixed sentence, "Names and identities from LezWatch.TV.", when it fits in 155.
Never "gay" as a label (0027); "LGBTQ" is the word LezWatch.TV's scope allows.

**The check.** `pipeline/tests/test_show_pages_snippets.py`: for every show
with a recorded death, no title or description holds an answer word ("died",
"dead", "survives" and the like) or a recorded death year, outside the fixed
sentence and the show's own name; and every title and description is the same
when every listed character dies and when none does. Negative controls make a
description name who died, put a death year in a title, and make a
description depend on deaths, and assert each sabotage changed the output and
was caught. On the 2026-11-06 snapshot: 363 pages, 141 with a recorded death,
0 problems; titles at most 60 characters (one clipped), descriptions 133 to
155.

**Not changed.** The heading, the opening, the structured data (it uses the
show's name, not the page title), the home page, the sitemap and the robots
tags (0028).

**Reversible.** Yes: restore the 0027 `show_title` and the old description
sentence.

## 0046 — Open the 50 held-back show pages that Google already shows (2026-11-07)

**Status: proposed (branch `feat/sc-missing-shows`). Needs Chelsea: it opens
the first widening batch of 0028 before that decision's click criterion is
met. Merging it is the decision.**

**Evidence.** Search Console for `sc-domain:queerframe.app`, 2026-10-10 to
2026-11-07 (`dataState: all`), read with the read-only scope. 806
impressions and 9 clicks in all. Of those, 670 impressions and all 9 clicks
went to show pages that carry `noindex,follow` (121 pages); the 50
hand-picked pages had 123 impressions and no click. 16 of the 20 pages with
the most impressions are held back, led by Will Trent (63), FROM (61), The
Mentalist (49) and The Owl House (33). These pages were open to search from
10-30 to 11-03 (0025), Google indexed them then, and they drop out as
Google rereads the tag, as The Good Wife's page did (0036). The impressions
began to climb on 11-05 (176) and 11-06 (417).

**What the searches ask, and whether the page answers.** Google reported a
query for 121 impressions (85 query and page pairs). Every one landed on a
page that exists and answers 200; none named a show without a page. Every
named character in them is on its show's page with LezWatch.TV's gender and
sexuality: Julie Matthews in FROM ("is julie gay in from" and three variants,
11 impressions; bisexual), Asra Hadami in The Mentalist (5), Eda Clawthorne,
Josie Saltzman, Isobel Flemming, Bradley Jackson, Barbie Wire, Simone
Clark, Cherry Peck, Molly Milkovich, Lisa Simpson, Sandy Lopez, Amanda
Wagner. Two cannot be answered from the sources: "is will trent gay" (the
title character is a man, and the page already says LezWatch.TV does not
list cisgender gay and bisexual men) and "is supergirl gay in the tv show"
(LezWatch.TV lists no character by that name for Supergirl, and nothing in
the sources says who the searcher means). So the gap is not missing pages
or missing answers: it is that the pages that answer are held back.

**Decision.** `show_pages.INDEX_EXTRA_IDS` lists 50 LezWatch ids: every
held-back page that in that window Google showed at least 5 times (38), or
for a query it reported (33), or that earned a click (9); 50 pages in all,
with 525 of the 670 held-back impressions and all 9 clicks. They join the
sitemap and lose the robots tag. On the 2026-11-07 snapshot the sitemap goes
from 55 to 105 URLs (100 show pages); 263 pages stay held back. Page
content, titles and descriptions do not change. `index_problems` keeps the
sitemap and the tags in step, as before; the IndexNow step (0034) announces
the 50 pages because they are no longer noindex.

**Why now and not at 0028's criterion.** 0028 asked for a click in each of
4 weeks in a row on the hand-picked pages. They have had none, while the
held-back pages have had all 9. Waiting means the pages Google already
ranks (median position about 7) are taken out of its index first. The
batch is the size 0028 named (about 50), and its order is by evidence, not
by listed characters.

**The check.** At 2 weeks (about 11-21): if the hand-picked pages' weekly
impressions fall, or the site's weekly impressions fall below the week to
11-07, revert this batch. Otherwise the next batch follows 0028.

**Reversible.** Yes: empty `INDEX_EXTRA_IDS`.

## 0047 — Every page offers the app the same way: one sentence, Apple's badge (2026-11-07)

**Status: proposed on `feat/web-to-app`. It extends 0023 and changes
nothing else it decided.**

**Decision.** With `APP_STORE_LIVE` on (set 2026-11-06, the day Apple
approved 1.0.0), the home page, every show page, the shows index, the airing
page and the 404 page carry one "Get the iPhone app" block,
`app_store.get_app_block`: one sentence on what the app adds over the website
(favorites with each show's next episode, the Up Next widget, new-episode
reminders, offline use, no account, no ads, no subscription), then Apple's
"Download on the App Store" badge as the link, with
`app_store.PRICE_COPY`. Before this, only the home page had the badge; the
show pages, the shows index and the airing page had a text link
("Get the app: Queer Frame for iPhone. $4.99 on the App Store.") that said
nothing about what the app does, and the 404 page had no link at all.

- The badge is the same unedited file (`BADGE_SHA256`) at Apple's 40px
  on-screen minimum with 10px of clear space and Apple's own words as its
  alt text. Pages below the root name it by absolute URL on this site, so
  `/shows/<slug>/` and the 404 page (served at any depth) find it.
- The block's rules (`BADGE_STYLE`) travel with it, in the head of the
  pages that carry it, so a page with the switch off has no trace of the
  app, byte for byte as before. `app_store.apply` still adds the banner tag
  to the top-level pages and the block to the home page; the 404 page
  renders the block itself and leaves the banner to `apply`.
- The block is never inside the spoiler answer. The link is the plain
  listing URL, with no campaign token or any other parameter; the site
  still has no analytics.
- Every claim is a feature of the approved 1.0.0 build (the listing
  description, `UpNextWidget.swift`, `ReminderScheduler.swift` at the
  `v1.0.0` tag). The iPhone is the only platform named.

**Why.** Search brings people to show pages, not the home page. A visitor
who arrives from Google and reads the answer had no reason given to buy the
app, and no recognizable way to get it. One honest sentence and the
badge people know, once per page, is the least that does both.

**Cost.** A show page now loads one image from its own site (10.8 KB, the
same file on every page, so cached after the first). The privacy page's
"load nothing from any other site" stays true. The Smart App Banner is
unchanged.

**Reversible.** Yes: switch off, or revert the block to a text link.

## 0048 — A running show shows TVmaze's higher season count, "N so far" (2026-11-07)

**Status: accepted (Chelsea, option A of the 2026-11-07 fact-check).**

**Evidence.** The 2026-11-07 fact-check of the 50 pages #130 opens to search
(`_agent-tools/growth/qf-index50-factcheck-2026-11-07.md`) found four running
shows whose Seasons row is LezWatch.TV's stale count, under an opening that
names a later season from TVmaze: For All Mankind 1 (5 aired), The Loud House
3 (10), The Pitt 1 (2), Father Brown 6 (13). Each was confirmed by TVmaze and
Wikipedia. 0031 kept LezWatch's count for every running show.

**Decision.** `seasons_fact` extends 0031. For a show LezWatch.TV marks on air
(`years.on_air` is "yes") and TVmaze does not list as Ended, when TVmaze's
latest aired season is higher than LezWatch's count, the page shows TVmaze's,
as "5 so far" in the row "Seasons, per TVmaze", and schema.org
`numberOfSeasons` uses the same number. TVmaze can lag a running show's count
but not overshoot it. The TVmaze join is by id (LezWatch's stored TVmaze id or
an IMDb lookup), never by title; as a second check against a join to a
same-named show, TVmaze's premiere year must be within one year of LezWatch's
start year. When either year is missing, the years disagree, TVmaze has no
match, or TVmaze's number is a year (0031), LezWatch's count stays. A higher
LezWatch count stays. Ended shows follow 0031 unchanged. No new request to
TVmaze: the season and premiere date are already in the snapshot.

On the bundled snapshot of 2026-09-18 the rule changes the Seasons row on 28
pages and holds none back on the year check.

**Not changed.** The years row. All American ("2018 to present" while TVmaze
says Ended), Chicago Med (LezWatch starts it in 2020; it premiered in 2015) and
9-1-1 (2017; it premiered in 2018) are LezWatch year fields that 0031 left
alone; using TVmaze's dates there is a separate rule. Rookie Blue's network
and Holby City's undone death are LezWatch.TV corrections.

**Reversible.** Yes: `_running_count_lags` returns False.

## 0049 — The Years row takes TVmaze's dates when the join is safe, and never says "present" for an ended show (2026-11-07)

**Status: proposed (agent, 2026-11-07). Not chosen by Chelsea yet; it extends
0048 and leaves 0031 and 0048 unchanged.**

**Evidence.** The 2026-11-07 fact-check
(`_agent-tools/growth/qf-index50-factcheck-2026-11-07.md`) found three Years
rows copied from LezWatch.TV that are wrong: Chicago Med "2020 to present"
(it premiered November 17, 2015; the page's own death answer is from 2016),
9-1-1 "2017 to present" (premiered January 3, 2018), and All American "2018
to present" two rows above "Run status, per TVmaze: Ended" (its final season
ended September 28, 2026). On the bundled snapshot of 2026-09-18, TVmaze's
premiere year and LezWatch's start year differ on 65 of the 1,802 shows
TVmaze knows (1,735 agree, 2 lack a year): 42 by one year, 12 by two or
three, 11 by four to 21. On the 361 show pages they differ on 13. Wikipedia's
article pages (/wiki/ only, 6 seconds apart) for 11 of those 13 shows found
TVmaze right on 8 (Chicago Med, 9-1-1, NCIS, Coronation Street, Home and
Away, Degrassi: Next Class, Harlots, Orphan Black: Echoes) and LezWatch.TV
right on 3: Amar es para siempre (TVmaze's 2005 is the show it continued),
Servir y proteger (2017) and Midsomer Murders (1997; TVmaze lists 1998).
Spanish Wikipedia confirms Chica busca chica began in 2007, as TVmaze says.
The only two gaps of 2 or more years on a page that LezWatch.TV's own
character years do not back are wrong matches on TVmaze's side: Amar es para
siempre (above) and Club Friday The Series (TVmaze's record premiered in
2022, after LezWatch.TV's characters from 2015, so it is one later season).

**Decision.** One function, `shown_years`, gives the years every part of a
page uses: the facts row, the opening sentence, the schema.org `startDate`
and `endDate`, and the shows index.

- Start year. TVmaze's premiere year replaces LezWatch.TV's only when all of
  these hold: the TVmaze join is by id (LezWatch's TVmaze id, its manual
  override, or LezWatch's IMDb id), never by title, and no other LezWatch show
  shares it; both years are known; no year LezWatch.TV records for a
  character in this show is earlier than TVmaze's premiere year (a character
  cannot appear before a show begins); TVmaze's year is not after
  LezWatch's end year; and either the gap is one year, earlier or later (the
  usual production-year or airdate gap), or TVmaze's year is 2 to 10 years
  earlier and LezWatch.TV's own character records already place a character
  in the show before LezWatch's start year. N is 1 for an uncorroborated gap
  because both uncorroborated gaps of 2 or more years on a page are wrong
  TVmaze matches; the corroborated limit of 10 is the largest corroborated gap
  on a page (Home and Away, 1988 not 1998). Only the earliest character year
  is read: it says when someone was first in the show, never when anyone
  left or died, so the row still cannot answer the question.
- End. LezWatch.TV's end year stays when it has one. When it has none and
  TVmaze lists the show as Ended, with an id join and a premiere year within
  one year of the start year shown, the show is ended: the row shows
  TVmaze's end year when TVmaze has one and it is not before the start
  ("2018 to 2026"), else "2018, ended (end year not recorded)". When TVmaze
  says Ended but its premiere year is further off, the two sources disagree,
  so the row says "2012 (end year not recorded)": neither "present" nor
  "ended". A show LezWatch.TV marks not on air with no end year also reads
  "ended (end year not recorded)". An end year is never invented.
- The row is labeled "Years, per TVmaze" whenever TVmaze supplied any part of
  it, as 0031 does for Seasons. No new request to TVmaze: the premiere date,
  status and end date are already in the snapshot. No hand-kept overrides.

On the bundled snapshot of 2026-09-18 the rule changes the Years row on 9 of
361 show pages, and the shows index: 9-1-1, Chica busca chica, Chicago Med,
Coronation Street, Degrassi: Next Class, Harlots, Home and Away, Midsomer
Murders and NCIS. Eight are confirmed right; Midsomer Murders becomes wrong
(1998), because TVmaze's own premiere date is a year late; its row says
"per TVmaze", and the fix is a TVmaze edit, not an override here. On the
snapshot published 2026-11-07 it changes 12 of 363 pages: the same 9, plus All
American ("2018 to 2026"), BIFL ("2019 to 2020") and Club Friday The
Series ("2012 (end year not recorded)", not "2012 to present"). It holds back
Amar es para siempre and Servir y proteger, where LezWatch.TV is right, and
Orphan Black: Echoes, where TVmaze is right (2024) but LezWatch.TV's own
character years start in 2023.

**Choices for Chelsea.** A (this branch): both directions, as above. B:
only TVmaze's earlier year, which avoids Midsomer Murders but leaves 9-1-1,
Degrassi: Next Class and Harlots wrong. C: the end rule only, leaving every
start year as LezWatch.TV records it.

**Not changed.** The Seasons rule (0031, 0048), including 0048's year check,
which still compares with LezWatch.TV's start year. The apps. The airing page
still selects by LezWatch.TV's on-air flag.

**Reversible.** Yes: `shown_years` returns `show["years"]` unchanged.

## 0051 — Show pages ask each character's question, and name the next episode above the app block (2026-11-07)

**Status: proposed (agent, 2026-11-07, branch
`feat/show-page-questions-next-episode`). It adds to a show page after the
sealed answer and keeps the spoiler rule of 0019 to 0049, the title and
description rules of 0045, the death display and placement rules of 0032 and
0041, and the next-episode facts row of 0037 unchanged.**

**Evidence.** Search Console for `sc-domain:queerframe.app` to 2026-11-06
(`qf-search-console-2026-11-06.md`) and the 2026-11-07 fact-check
(`qf-index50-factcheck-2026-11-07.md`): the queries Google reports are mostly
about one character, in question form, "is julie gay in from" and three
variants (11 impressions), "is asra gay the mentalist", "eda clawthorne
sexuality", "is amanda wagner gay", "molly milkovich gender". Each character
is on its show's page, but only as one item in the character list, under a
show-level heading; the page's headings answer "do any queer characters die",
not "is Julie gay". The pages also carried the next episode only as a facts
row (0037), two screens below the app block that sells new-episode reminders.

**Decision.**

- Character questions (`show_pages.character_questions`). After the sealed
  answer and before the app block (0047), a section "Questions about the
  characters in <show>" gives one block per listed character, regulars first
  (the character list's order, never one a death could set). Each block has
  two real `<h3>` headings: "Is <name> <label> in <show>?" and "Does <name>
  die in <show>?". The label is the one `identity` (0027) reads from
  LezWatch.TV's own gender and sexuality terms, with its article: "a
  lesbian", "bisexual", "pansexual", "queer", "a trans woman", "non-binary".
  When neither term gives a label, the question asks "Is <name> LGBTQ in
  <show>?", the word 0045 allows for LezWatch.TV's scope. No label is ever
  invented, and "gay" is never used (0027). The identity answer names both
  terms as LezWatch.TV records them, "Yes, per LezWatch.TV: sexuality
  Bisexual, gender Cisgender.", links "LezWatch.TV" to the character's own
  page, and ends with the role and "played by" from the character list. A
  sexuality LezWatch.TV leaves empty or records as "Undefined" reads
  "LezWatch.TV lists <name> without a stated orientation" (431 of 7,453
  characters on the 2026-11-07 snapshot are "Undefined"). With no label and a
  stated term the answer is "LezWatch.TV lists <name> with the sexuality Not
  Straight and the gender Cisgender." The death block carries no status: it
  says the answer is sealed above and links to the one `<details
  class="answer">`, which now has the id `answer` (reserved from character
  anchors). The answer stays behind the same reveal as before; nothing in a
  block reads a death record.
- Past 8 characters (`QUESTIONS_VISIBLE`) the rest sit in a second, closed
  `<details>` whose summary reads "Show all <n> characters". It is a native
  element, so it works with no script, and it hides nothing from a search
  engine, so the test probe counts its text as outside the sealed answer and
  the leak checks still see it. On the 2026-11-07 snapshot 111 of 363 pages
  collapse; The L Word has 61 characters and 122 H3s.
- The next-episode line (`show_pages.next_episode_line`). A page whose show
  has a TVmaze next episode says, just above the app block, "Next episode:
  <date>, per TVmaze." in a `<time>` element, and with the App Store switch
  on adds "Get a reminder in the app.", which the block under it offers
  (0047 names new-episode reminders as a 1.0.0 feature). The date is the
  calendar day TVmaze gives (`airdate`), which is the network's own time
  zone, never converted. An episode TVmaze lists with no date reads "date to
  be announced": TVmaze's own statement, not a guess (0 such shows on the
  2026-11-07 snapshot). On that snapshot 24 of 363 pages gain the line.
- The 0045 title and description, the single H1, the structured data (the
  TVSeries already names every character the blocks ask about) and the 0037
  facts row do not change. No FAQPage is added: Google stopped showing FAQ
  rich results on 2026-05-07, and its answer would be the spoiler.

**Absence.** No next episode, no TVmaze schedule, an unreadable date or a
date before the snapshot's day: no line at all, never "no upcoming
episodes"; when TVmaze marks the show Ended, the Years row already says so
(0049). A character with no actor or role gets no clause. A block never
prints "Unknown", "Dies", a death year, a cliche or a trope.

**Tests.** `pipeline/tests/test_show_pages_questions.py`: the label table from
LezWatch.TV's terms; a show with labels; an empty and an "Undefined"
orientation; a 30-character show showing 8 and collapsing 22 behind the
control, both details elements closed, one H1 and no skipped heading level; a
show with a next episode, an Ended show with none, a running show with none, a
dated-but-undated ("to be announced") episode and a stale date; the line
prints TVmaze's day even when the airstamp's UTC moment is the next day; a
negative control plants a death status into a visible and into a collapsed
block and asserts the leak checker catches each; swapping every death record
leaves every block byte for byte. `tests/htmlprobe.details_problems` now
requires exactly one `<details class="answer">` and no details open on load.
`test_a_few_hundred_pages_from_the_real_snapshot` derives the sitemap count
from `indexed_show_ids` (55 before 0046's batch, 105 after it).

**Not changed.** The apps, the airing page, the shows index, the home page,
the sitemap and robots tags, the pins and `INDEX_EXTRA_IDS`. The site still
has no analytics, no affiliate link and no third-party script.

**Reversible.** Yes: drop the question section and the line from
`show.html.j2`, and `character_questions` and `next_episode_line` with them.

## 0052 — A death date for a character LezWatch.TV lists as alive is not a yes (2026-11-08)

**Status: proposed (branch `fix/death-claims-rule`). Needs Chelsea.**

**Evidence.** The 2026-11-08 cross-check of every death claim on the 100
indexable show pages (growth/qf-death-crosscheck-2026-11-08.md) found four
pages answering "Yes" on a death LezWatch.TV itself does not count. Holby
City said "Bernie Wolfe: Dies (2019)"; LezWatch.TV's record says she "was
believed to have died in an explosion" and was alive in Spain, and she is
back on screen in 2021 and 2022. Warrior Nun said Ava Silva dies (2020); she
is dead before the first scene and resurrected in it. Legends of Tomorrow
and The Flash said Sara Lance dies; The Flash also Nora West-Allen, restored
after Crisis. LezWatch.TV keeps two things on a character: death dates, and a
status it shows as "Status: Dead" or "Status: Alive" and counts on its show
pages. For all four shows its show page says "none are dead". The status is
the "Dead Queers" cliché (slug `dead`): on the 2026-11-07 snapshot 654 of
the 683 dated deaths carry it and 29 do not, and every one of those 29 shows
"Status: Alive" on LezWatch.TV (checked on 8 of them, including Daenerys
Targaryen and Rashida of Swarm, where the status itself looks wrong and the
fix is LezWatch.TV's). The pipeline read a death date as a death, so the page
contradicted its own source, and the page's note already showed the
disagreement ("LezWatch.TV's own tally for this show is 0 deaths; its
character records list 1").

**Decision.** `show_pages.marked_dead` reads the marker from the snapshot's
`cliches` (no new request). A character with a death date and no marker is
never a yes: the character's line says "Unknown. LezWatch.TV records a death
date (2019) for this character but lists the character as alive, so it is
not counted here" (or "death dates (2014, 2016, 2021)", or "a death but no
date"); it is not counted in the headline or in the comparison with
LezWatch.TV's tally; a note under the headline says how many such characters
there are; and when no counted death remains the headline says "LezWatch.TV
does not list any of the N listed characters as dead" instead of "has no
death on record", because a date is on record. The status rule is applied
before 0030's cross-show rule, so a multi-show character LezWatch.TV lists as
alive gets this sentence and not 0030's. A character carrying the marker is
unchanged, whatever its other clichés ("Undead" with "Dead" stays a yes: The
Countess). On the 2026-11-07 snapshot the rule touches 11 of the 363 built
pages: 6 headlines go from "Yes" to "Unknown" (Holby City, Warrior Nun,
Legends of Tomorrow, The Flash, Star Trek: Discovery, Harley Quinn), 3 stay
"Yes" with one name fewer (Hinter Gittern, Charmed (2018), Game of Thrones),
Supergirl's Unknown headline takes the new wording, and Batwoman's note
changes (Sara Lance). No page moves toward "Yes". On the 100 pages open to
search, 4 headlines change, all from "Yes" to "Unknown". A negative control
test switches the marker check off and asserts all four flip back to "Yes"
while a marked death does not move.

**Not changed.** The snapshot (`death.died` still means "LezWatch.TV records
a death date"), the apps (they follow in a later build, as 0032 followed
0030), the findings page (0042, which counts dated deaths; its totals would
move by at most 29 of 696 events), and the template. The 29 records are a
list for LezWatch.TV's maintainer to sort into intended (Nora West-Allen's
page says the date is kept on purpose) and missing markers.

**Reversible.** Yes: `marked_dead` returns True.

## 0053 — The snapshot says whether a death is counted, and the apps follow 0052 (2026-11-08)

**Status: proposed (branch `fix/death-marker-apps`). Needs Chelsea. Follows 0052 as 0032 followed 0030.**

**Evidence.** 0052 made the website stop counting a LezWatch.TV death date unless LezWatch.TV also lists the character as dead (the `dead` cliché). Four indexed pages went from "Yes" to "Unknown" (Holby City, Warrior Nun, Legends of Tomorrow, The Flash). The iOS and Android apps, and the findings page, still read a date as a death: Holby City's reveal said "1 of N listed characters has a recorded death" for Bernie Wolfe, so the app and the site disagreed for the same show.

**Decision.** The pipeline writes the decision into the snapshot instead of each app deriving it. `death.counted` (boolean, optional, additive; schema version stays "1") is present when `died` is true: true when the character carries the marker, false when LezWatch.TV records a date but lists the character as alive. `died` still means "a date is recorded" and `dates` are untouched, so episode placement (0041) and the recorded date still work. The marker list (`DEAD_STATUS_CLICHES`) now lives in `normalize.py` and the site imports it, so site and snapshot cannot drift. No show-level count was added: a count is per show under 0030, which both apps already compute from the characters. GuideCore and the Android core read `counted`: a character with a date and `counted == false` gets its own placement (`listedAlive`), checked before 0030's rules as on the site. The character screen says "Not recorded. LezWatch.TV records a death date (2019) for Bernie Wolfe but lists the character as alive, so it is not counted here." (the site's sentence, opened with the apps' "Not recorded."). The show reveal's headline, when no counted death remains, is "Not recorded. LezWatch.TV does not list any of the N listed characters as dead." with one note counting such characters. The "no recorded deaths" filter keeps such a show out, since a date is on record. The findings page leaves these dates out of its death events (at most 29 of 696 events on the 2026-11-07 snapshot).

**Compatibility.** A 1.0.0 app ignores the field and reads the file as before (the Android decoder ignores unknown keys; GuideCore's `Death` decoder ignores unlisted keys). An app that finds no `counted` (an older file) keeps the old reading. Old snapshots validate unchanged.

**Not changed.** The 0052 website rule, `died`, `dates`, `years`, the placements, and the 0030 rule.

**Reversible.** Yes: stop writing `counted` (readers fall back to the old reading) or have `is_marked_dead` return True.

## 0054 — One later retry for a failed LezWatch.TV request, and Retry-After is honored (2026-11-08)

**Status: proposed (branch `fix/snapshot-timeout-resilience`). Changes the declared crawl budget.**

**Evidence.** Run 42466572132 lost the night to three 60-second read timeouts on `wp/v2/trope` inside about three and a half minutes. That endpoint is small (37 terms, 3.3 KB in the mirror) and was the run's first JSON request after the license gate, so nothing points at the endpoint itself. Three tries in one slow stretch all land in that stretch, and a longer timeout would only hold a volunteer site's worker longer.

**Decision.** After its quick retries, a failed LezWatch.TV request (5xx or network error) waits 15 minutes and is tried once more, at most once a run. A second failure in the same run fails the run. The timeout stays 60 seconds, the 10-second pace stays, the connection stays single, and the User-Agent is unchanged. Retry-After is now honored on 429 and 5xx for both sources; asked to wait more than 15 minutes, the client stops instead of retrying sooner.

**Cost.** A healthy night is unchanged. A night that recovers makes the failed tries plus one, and only the failed request is repeated. A full outage makes 4 tries instead of 3 and fails after about 19 minutes instead of about 3.5. A full mirror plus this wait fits the 90-minute job timeout.

**Not changed.** A failed run publishes nothing and the previous snapshot stays. TVmaze has no later retry.

**Reversible.** Yes: set `later_retry_wait` back to 0 on `LEZWATCH_POLICY`.

## 0055 — Other titles and unknown season counts from Wikidata, where two ids agree (2026-11-08)

**Status: accepted (Chelsea, 2026-11-08: option A of `_agent-tools/growth/qf-data-sources-2026-11-08.md`, "Yes, both, only where two IDs agree", and option A below for the 241 shows where Wikidata and TVmaze agree).**

**Evidence.** `alternate_names` was empty on all 2,290 shows while search on both apps reads it. Someone who knows *Call My Agent!* had to type *Dix pour cent*. `seasons` was null on 424 shows.

**The 329 and 237 in the report measure something else.** The report counted `seasons` null and no `episode_counts`: 329, of which Wikidata had 216 under the two-id rule. `episode_counts` exists only for shows with a recorded death. TVmaze's `previous_episode.season` already gives the website a count for most of them (0031), so on the website only 83 are truly unknown, and Wikidata can fill 22 of those. The apps read `seasons` alone, so they say "Seasons not recorded" on all 424.

**Decision.**

- Which item. Only when the item's P7107 names the show and the show's TVmaze id or IMDb id leads to that item and no other: 1,910 shows on the 2026-11-07 snapshot, with 3 conflicts refused.
- `seasons`. Null from LezWatch.TV is the only slot it can fill, so 0031, 0048 and 0049 are untouched. With no TVmaze count, Wikidata's fills it if it fits in the years LezWatch.TV records, plus one: 20 shows. With the same TVmaze count it fills it too: 241 shows. A different TVmaze count leaves it null: 34 shows. The count is unusable if two values disagree, if it is not whole, or if it is a year, and for an item that is one season, an episode, a film or a franchise.
- The Seasons row. `seasons_fact` treats a Wikidata count as no LezWatch.TV count, so a show TVmaze has a number for reads exactly as before. A website row changes only when TVmaze has none: "Seasons, per Wikidata", with "N so far" for a running show. That is 6 of 367 pages (EastEnders, General Hospital, Gute Zeiten schlechte Zeiten, One Piece, Tatort, The Bold and the Beautiful). The Years row reads no season value.
- `alternate_names`. The English and `mul` label and aliases and, for a show in one language other than English, its label and title in that language. Labels in other languages are how other markets translate a title, and they are not names this app's users know. Rejected, by rules set from reading every candidate: the same as the title once folded as search folds it, no word the title lacks, a trailing parenthesis, "TV series" and the like, a bare qualifier ("reboot", "live action"), an abbreviation of six characters or fewer, season or episode words, spoiler words the title lacks (die, death, finale, muerte and the like), another show's exact title, and a name two shows claim. English aliases are the dirtiest field: *Star Trek* carries "Those Old Scientists" (an episode of another show), *Call the Midwife* a stray Arabic word, *BoJack Horseman* "nepe", *Goliath* "Trial", so on an English-language show a name with no word in common with the title goes, and one bare word goes; on a show in another language a one-word alias under 8 letters goes. That loses some real ones (*Murdoch Mysteries*' "The Artful Detective", *Coronation Street*'s "Corrie"): a missing title costs a search, and a wrong one sends someone to the wrong show.
- Rejected by hand. All 587 names that passed the rules were read, and 14 were wrong or could not be confirmed. They are in `data/wikidata_title_rejects.json`. An example is *La Reina del Sur*'s "Queen of the South", which is also a different show LezWatch.TV does not list.
- Result: 573 names on 371 shows, 205 of them in the show's own language, from 3,461 candidates. Search-only: no screen or page shows them, which also limits what a spoiler could do.
- Delivery. `qtv wikidata` is its own workflow step after `qtv fetch`, reads QLever at most weekly, always exits 0, and replaces its cached file only after a whole read. `qtv build` reads the cached file, or the committed `data/wikidata_items.json`. `qtv fetch` and its requests do not change. Nothing is added to the app: it still makes one GET, and "Data Not Collected" stays true.
- Credit. `licence.notice` names Wikidata. No `attribution[]` entry, because `schema/README.md` makes an enum change a major version. The schema version stays "1".

**Spot checks.** A random 40 of the names (seed 20261108), read against the show: 37 right, 1 wrong-show risk ("Queen of the South", now rejected), 1 unconfirmed and rejected ("Al Badeel"), 1 unconfirmed and left ("Living Passion", *Paixão*). Checked by knowledge of the show and, for the doubtful ones, Wikipedia; not each against a source. The report's kill line was 2 wrong in 30; this is 1 in 40. For seasons, all 22 counts with no TVmaze number and 15 random of the 241: 2 wrong for the show as LezWatch.TV lists it (*Guiding Light* 72 counts its radio years, per Wikipedia; *Tales of the City* 3 counts later miniseries), and the years check now refuses both. That rule was written after seeing them.

**1.0.0.** `SearchIndex` and `Snapshot` at tag v1.0.0, run against a real build: the file decodes, "Call My Agent" finds Dix pour cent as the first hit, EastEnders reads "42 seasons", and the About notice names Wikidata. Unknown keys are ignored. No app release is needed.

**Chelsea's choice on the 241 shows.** Where Wikidata and TVmaze agree, the fill only helps the apps; the website is unchanged. She chose A: fill them, since nothing is overwritten and both sources give that number. B, not chosen, would have filled only the 20 with no TVmaze count and left the apps at "Seasons not recorded" on those 241.

**Not changed.** Requests to LezWatch.TV and TVmaze, the later retry (0054), the apps' code, App Store copy, `death.*`. No Wikidata death field is read.

**Reversible.** Yes: delete the workflow step and have `load_mirror` return None. Every value is then absent on the next build.

## 0056 — App Store links carry Apple's campaign tokens, one per page type, and a show page names the app near the top (2026-11-09)

**Status: proposed (branch `feat/web-app-store-campaign-links`). Needs Chelsea: the provider token. Replaces the "no campaign token" sentence in 0033 and 0047; nothing else they decided changes.**

**Evidence.** The website is the app's only funnel: Search Console shows queerframe.app at about 600 impressions a day since 11-07 (176 on 11-05, 417, 570, 615), with 16 clicks in 7 days, and every impression in the 5 days to 11-09 landed on a show page (FROM 199, Will Trent 182, The Mentalist 122). The site has no analytics and never will, so nothing says whether a visitor who reads a show page ever reaches the App Store. On the live show pages the only App Store link is the badge, after the character questions (five to eight blocks of two headings each on the top pages), well below a phone's first screen; the Smart App Banner shows only in Safari on iOS.

Apple's App Store Connect Analytics help, "Campaign links" (developer.apple.com/help/app-store-connect-analytics/acquisition/campaign-links, read 2026-11-09): "When a user clicks a campaign link, they are redirected to your app's product page on the App Store. Analytics captures the impressions, product page views, downloads, usage, sales, and subscriptions tied to each campaign token." The campaign token "can use up to 30 alphanumeric characters and spaces". "Your provider token identifies your developer account ... it stays the same across all your campaigns", and "You must generate a campaign link in App Store Connect first to obtain your provider token. You can't create one manually." A metric shows only "if the metric meets a minimum threshold of 5 in the date range selected". Apple's "Metric definitions" page says usage data (sessions, active devices) comes from "users who have opted in to share their analytics with you", and describes impressions, product page views and downloads without that condition.

**Decision.** Every App Store link the site publishes is built by `app_store.app_store_link(campaign)`, which adds `pt` (the account's provider token), `ct` (the page type) and Apple's `mt=8` to the listing URL. The campaign tokens are one per page type, never per page, so the Campaigns list stays short and each row reaches Apple's floor of 5 sooner: `home`, `shows` (the shows index), `show` (a show page's badge), `show-top` (the new line on a show page), `airing`, `notfound` (the 404 page) and `press`. A token outside that set, or one Apple would refuse, raises. The provider token, `APP_STORE_PROVIDER_TOKEN`, ships as `None` because only App Store Connect shows it; until it is filled in, every link stays the plain listing URL, so no half-measured link or invented number is ever published.

A show page also gets one line under its opening, before the spoiler warning and never inside the answer: "Queer Frame is also an iPhone app: $4.99 once, no subscription, no in-app purchases. See it on the App Store." The price is `app_store.PRICE`, which matches the live US listing (read 2026-11-09: $4.99, no in-app purchases). Its own token (`show-top`) shows whether the top line or the badge sends people.

**Privacy.** Apple counts what happens on Apple's own pages. The site still runs no script but structured data, sets no cookie, loads nothing from another host and sends no beacon. A test builds the whole site with a token set and refuses any script, any element or `<link>` that loads from another host, and any analytics, cookie or beacon marker; its negative controls plant a tag-manager script, a beacon, a pixel and a preconnect and assert each is caught.

**Not changed.** The Smart App Banner keeps `app-id` only: Apple's campaign help says tokens can be added to a banner, but its Smart App Banner page documents only `app-id` and `app-argument`, so the syntax is not confirmed. The badge, its block, the 0047 copy and the LezWatch.TV and TVmaze credits are unchanged.

**Where to read it.** App Store Connect > Apps > Queer Frame > Analytics > Acquisition > Campaigns. Expect a lag of a day or two before a click shows up, and a campaign shows a number only once it reaches 5 in the selected date range (Apple: "Data for a particular campaign will appear in the dashboard once it has generated first-time downloads from at least five individual users"), so read it over weeks, not days.

**Reversible.** Yes: set `APP_STORE_PROVIDER_TOKEN` back to `None` (links go plain) or drop `app_store_line` from `render_show`.

## 0057 — Open the next 44 held-back show pages that Google already shows (2026-11-09)

**Status: proposed (branch `seo/qf-more-show-pages`). Needs Chelsea: it opens
the second widening batch of 0028 before 0046's two-week check (about
11-21). Merging it is the decision; holding it until that check passes is the
other choice.**

**Rolled back by 0067 (owner, 2026-11-21).** The list stays in the code as a
record; its 44 pages are held back again.

**What decides a page.** Two rules, and this changes only the second. A show
gets a page when it has at least 5 characters listed in the snapshot and a
TVmaze match, or is hand-picked (0021, 0025). That is the quality bar, and it
stays: on the 2026-11-09 snapshot it builds 364 pages. A built page is open to
search only when it is hand-picked or in `INDEX_EXTRA_IDS` (0028, 0046); every
other page carries `noindex,follow` and is left out of the sitemap. Before
this, 100 show pages were open (the live sitemap has 105 URLs) and 264 were
held back.

**Evidence.** Search Console for `sc-domain:queerframe.app`, 2026-10-12 to
2026-11-08 (`dataState: all`), read with the read-only scope: 1,898
impressions and 16 clicks. Daily impressions were 176, 417, 570 and 615 from
11-05 to 11-08. The 100 open show pages had 1,459 impressions; 103 of the
held-back pages still had 425, and 2 clicks. Google reported a query for 316
impressions. Every one landed on a show page that is built, except three
searches for LezWatch.TV itself, which landed on the home page. No query named
a show without a page, so the gap is again held-back pages, not missing ones.
The 90 shows with 5 or more listed characters and no TVmaze match have no page
and drew no impression; they stay below the bar.

**Decision.** `show_pages.INDEX_SECOND_BATCH` lists 44 LezWatch ids, by the
same rule as 0046, applied to the pages still held back: Google showed the
page at least 5 times (35), or for a query it reported (18), or it earned a
click (2). Together they had 303 of the 425 held-back impressions and both
clicks, led by Charmed (2018) and BoJack Horseman (15 each), Shortland Street
(12), The Chi (11), True Blood, Élite and Amphibia (10 each). `INDEX_EXTRA_IDS`
is now `INDEX_FIRST_BATCH | INDEX_SECOND_BATCH` (94 ids). On the 2026-11-09
snapshot the sitemap goes from 105 to 149 URLs (144 show pages); 220 pages
stay held back. Every sitemap entry keeps the snapshot date as its lastmod,
which is the date each page states. Page content, titles and descriptions do
not change. `index_problems` keeps the sitemap and the tags in step, and the
IndexNow step (0034) announces the 44 pages because they are new to the
sitemap.

**The check.** Same as 0046, at 2 weeks after this goes live: if the pages
open before it lose weekly impressions, or the site's weekly impressions fall
below the week to 11-08, revert this batch (empty `INDEX_SECOND_BATCH`).

**Reversible.** Yes: empty `INDEX_SECOND_BATCH`.

## 0058 — App Store links name no country, and the price is named as the US price (2026-11-13)

**Status: accepted (Chelsea, 2026-11-13: "Approve all of it", the wording
below as written). It updates the storefront line of 0015 and the price
sentences of 0047 and 0056; nothing else they decided changes.**

**What changed outside the repository.** 0015 put 1.0.0 on sale in the
United States only. The owner widened availability on 2026-11-12, and as of
2026-11-13 the app is on sale in 125 storefronts, with the 27 EU storefronts
and 22 others switched off by her choice (recorded under 0015). Apple sets
each storefront's price from the US price, in that storefront's currency and
with its tax, so the figure differs by country.

**Evidence.** Search Console for `sc-domain:queerframe.app`, 2026-10-15 to
2026-11-11 (`dataState: all`, read-only scope): 16 of 25 clicks came from
outside the United States. Every App Store link on the site was
`apps.apple.com/us/app/id6818637465`, which on a desktop or an Android phone
shows the US page and the US price wherever the visitor is. Every page that
named a price said "$4.99" with no country. Canada, Australia and New
Zealand also write prices with a dollar sign, so there the site's figure
read as a lower price than the App Store then showed.

**Decision.**

- `app_store.APP_STORE_URL` is `https://apps.apple.com/app/id6818637465`,
  the listing with no country in its path, which Apple opens in the
  visitor's own storefront. `app_store_link` still adds the same `pt`, `ct`
  and `mt` parameters (0056), so the provider token and every campaign token
  are unchanged and Apple's counts compare before and after.
- The site never prints the price without its country. `app_store.PRICE_US`
  is "$4.99 in the US". Under the badge, on every page that carries it:
  "Queer Frame for iPhone. $4.99 in the US; the App Store shows the local
  price where the app is sold." On a show page's top line: "Queer Frame is
  also an iPhone app: a one-time purchase ($4.99 in the US), no
  subscription, no in-app purchases." On `/press/`: "iPhone, $4.99 in the
  US, one-time purchase."
- No page says where else the app is sold, or that it is sold everywhere.
  The list of storefronts is Apple's to show and the owner's to change; a
  copy of it on the site would go stale.

**Not changed.** The Smart App Banner (`app-id` only, so it never named a
country), the badge and its block, the 0047 sentence on what the app adds,
the campaign and provider tokens, the spoiler control, every title and
description, and the Android copy and its planned countries (0018). The
site still has no analytics, no cookie, no script but structured data and
no request to another host.

**Tests.** `pipeline/tests/test_app_store_country_neutral.py` builds the
whole site with the switch on and fails on an App Store link with a
storefront in its path, on any currency figure that is not the listing's US
price followed by "in the US", and on a sentence about the app that says
"worldwide", "everywhere" or the like. Its negative controls plant a `/us/`
link, a bare "$4.99", a hand-typed "C$6.99" and three such claims, and
assert each is caught. `test_app_store.py` pins the new URL and badge copy.

**Reversible.** Yes: restore `/us/` in `APP_STORE_URL` and the two
sentences.

## 0059 — The show-page App Store line says what the app does for this visitor, on a phone's first screen (2026-11-13)

**Status: accepted (Chelsea, 2026-11-13: "Approve all of it", the wording
below as written). It replaces the line's sentence (0056, as 0058 left it)
and the position 0056 gave it; the campaign token and everything else 0056
decided stay.**

**Evidence.** Search Console for `sc-domain:queerframe.app`, 2026-10-15 to
2026-11-11 (`dataState: all`, read-only scope): 25 clicks, every one on a
show page; 8 landed on a show with a next-episode line and 17 on a show
without one. The line 0056 added gave the price and not what the app does, and on a phone its link sat just below the first screen.
Measured here on the 2026-11-09 snapshot (364 show pages) in headless
Chrome, a 390 by 664 viewport with 375 px of layout width: the link ended
704 to 886 px down, below the first screen on all 364 pages.

**Decision.**

- Two sentences, by what the visitor can use
  (`app_store.app_line_text`). A show with a dated TVmaze next episode:
  "Next episode: <date>, per TVmaze. Queer Frame for iPhone can remind you
  when it airs, and it covers <count> shows offline: a one-time purchase
  ($4.99 in the US), no subscription." Every other show, ended or between
  seasons: "Checking a show before you start it? Queer Frame for iPhone
  covers <count> shows offline: a one-time purchase ($4.99 in the US), no
  subscription." Then the link, "See it on the App Store", as before. The
  date is `show_pages.next_episode_line`'s, the day TVmaze gives. An episode
  TVmaze lists with no date gets the second sentence: the app sets a
  reminder only for a dated episode, so the line never promises one.
- The count is computed on every build from the snapshot's number of shows,
  rounded down to a whole hundred with a plus sign
  (`app_store.catalog_phrase`), so it is never above the real count and
  never typed: 2,293 shows on the 2026-11-09 snapshot reads "2,200+", the
  figure the store listing's promotional text gives. Under 100 shows there
  is no round number, and the sentence says "works offline" with no count.
- The line moves from after the "Does she die in <show>?" paragraph to
  before it, directly under the opening. On the same build and viewport its
  link now ends 503 to 680 px down: inside the first 664 px on 362 of 364
  pages, and 16 px past it on two pages with long titles, where the link's
  first row is still on screen. On that snapshot 24 pages lead with a next
  episode and 340 with the checking sentence.
- Every claim is one the site already makes about the approved build:
  new-episode reminders and offline use (0047), one price, no subscription
  (0003, 0011). The price is the US price, named as such (0058). The
  sentence "no in-app purchases" leaves the line to keep it short; it is
  still true, and the press page still says it.

**Not changed.** The campaign token (`show-top`) and the link, so Apple's
counts compare before and after. The spoiler control: the line is above the
spoiler warning, never inside the answer, and reads no character and no
death record. The "Next episode" line and the badge block lower on the page
(0047, 0051), where "Get a reminder in the app." stays unlinked. Every
title, description and heading. The site still has no analytics, no cookie,
no script but structured data and no request to another host.

**Tests.** `pipeline/tests/test_show_pages_top_line.py`: the rounding table
and that the count is never above the snapshot's; that neither
`app_store.py` nor the template holds a typed count; both sentences word
for word; a running show with a dated episode, an ended show, a show with
no schedule, a running show between seasons and an undated episode; the
count on the page following the snapshot at 3, 150, 2,293 and 2,300 shows;
the line directly under the opening and above the question paragraph, the
spoiler warning and the answer; the lower line and the badge block
unchanged; swapping every death record leaves the line byte for byte, and
a negative control moves the line into the answer and asserts the probe
sees it; no label for a person, no tracking, review, rating or sales claim,
and nothing that says the app is sold everywhere.

**The check.** Read App Store Connect > Analytics > Acquisition > Campaigns
for `show-top` against the days before, once a row passes Apple's floor of
5. The volumes are small, so a flat result in two weeks says "too few to
tell", not "it did not work".

**Reversible.** Yes: restore the one sentence in `get_app_line` and the
line's place in `show.html.j2`.

## 0061 — The sitemap's lastmod is the day a page last changed (2026-11-14)

**Status: proposed (branch `seo/qf-honest-sitemap-lastmod`). Numbered after
0060, which is proposed on another branch; renumber whichever merges second
if needed. It touches no page text and no app file.**

**Evidence.** Every sitemap entry's `lastmod` is the snapshot's date (0034,
0057), so all 149 dates move every night whether or not a page changed.
Google says it uses `lastmod` only when it is consistently accurate. URL
Inspection, read-only, on 2026-11-14: the last crawl of every one of the
top 60 open show pages was 2026-11-04 or 2026-11-05, and of the hand-picked
pages 2026-10-24 to 2026-11-05. Since then the pages changed for real
(0058 and 0059 on 2026-11-13, new titles on four pages proposed), and Google
has not looked. The fingerprints that tell a real change from a rebuild
already exist: 0034's `lastmod.json`.

**Decision.** `indexnow.py manifest --carry-dates`, in the same workflow
step as before (after the site is built, before the Pages upload), reads
the live `lastmod.json`. A page whose fingerprint is the same as live keeps
the live `changed` day; a new or changed page gets the snapshot's day. The
day is written into `lastmod.json` (a new `changed` field next to
`fingerprint`, same schema 1) and into that page's `lastmod` in
`sitemap.xml`. The airing page changes every build (0033), so it is dated
every build. An unreadable or malformed live file, a day later than the
snapshot's, or anything that is not a plain day dates the page with the
snapshot's day, which is what the sitemap said before: a failure can make a
date newer, never hide a change. The first deploy with this finds no
`changed` field and dates every page that night; from the next night the
dates are carried. IndexNow's selection compares fingerprints only, as
before, and the footer's "last built" sentence stays.

**Expected effect, honestly.** Indirect and not measurable on its own: it
gives Google a date it can trust, so a real change (a new title, a new
batch) is more likely to be recrawled soon. No click estimate. The faster
way to get the changed pages read is the owner's "Request indexing" in
Search Console's URL Inspection, a few pages a day.

**Tests.** `pipeline/tests/test_sitemap_lastmod.py`: an unchanged page
keeps its day, a changed or new page gets today; eight doubtful live files
all date today; only covered sitemap entries change; two real builds a day
apart with the same data keep the first day everywhere but the airing page,
and the manifest agrees with the sitemap; negative controls: a renamed show
is dated today, an unreadable live site dates every page today, and without
the flag every date is the snapshot's.

**Reversible.** Yes: drop `--carry-dates` from `snapshot.yml`.

## 0062 — The website publishes from a repository of its own; this one serves the data file (2026-11-17)

**Status: accepted (owner, 2026-11-17). It replaces 0020's "the custom domain
is attached to the Pages site". The site's address, the pages and everything
else in 0020 stand.**

**Decision.** There are two Pages sites.

- **The website's repository** (named by the `DOMAIN_SITE_REPO` repository
  variable) holds the custom domain and serves `https://queerframe.app`: the
  home page, the show pages, `sitemap.xml`, `robots.txt`, the privacy,
  support and terms pages, and a copy of the data file. It publishes from
  its `gh-pages` branch. `snapshot.yml` replaces that branch with each
  run's website as one commit.
- **This repository's Pages site** has no custom domain. It serves, at
  `https://chelseakr.github.io/queer-tv-guide/`: `snapshot.v1.json` and its
  `.sha256` byte for byte; `privacy.html`, `support.html` and `terms.html`,
  each the website's own page with one line added to its head; and for
  every other page of the website a small page at the same path that points
  to that page on the domain (`qtv_pipeline/github_io.py`).

**Why.** The data file's address is fixed in the shipped apps (0007), and so
are the privacy and support addresses the apps and the store listings open.
A Pages site that has a custom domain serves everything on that domain. With
the website in a repository of its own, the app's data request stays on one
host, and the data file does not depend on the domain's registration, DNS
or certificate.

**Search.** Every queerframe.app URL is unchanged, and so are the sitemap,
`robots.txt` and each page's canonical URL. Nothing on github.io is an
indexable second copy:

- the three kept pages name their queerframe.app address as canonical. The
  build adds that one `rel="canonical"` line to the github.io copy; the
  pages in `docs/site/` are unchanged and still load nothing. Canonical, not
  `noindex`: the two together send a search engine opposite signals, and
  the canonical is the one that files the page under the domain;
- a pointer page carries the same canonical URL as the page it stands for
  and a refresh of 0 seconds to it, which search engines read as a permanent
  move. It has no script, style or image;
- `404.html` links to the domain and carries `noindex`;
- there is no sitemap or `robots.txt` on github.io (a robots file below a
  host's root is not read).

**How the workflow keeps both sites safe.**

- Unset, `DOMAIN_SITE_REPO` changes nothing: one site, as before.
- The push uses a deploy key (`DOMAIN_SITE_DEPLOY_KEY`) that can write to the
  website's repository only. The key goes from the secret into `ssh-agent`
  on stdin and is never written to disk, and github.com's host key is
  pinned.
- The domain is set in the website repository's Pages settings, which keep
  it as a `CNAME` file on the branch. The push never removes a domain and
  never sets one by itself: it carries the `CNAME` file over when the branch
  has one, and writes one when the owner has set `DOMAIN_SITE_LIVE` to
  `true`. It is refused if the branch moved after it was read.
- This repository's Pages site becomes the small one only in a run where
  the domain serves that run's own data file, byte for byte, over HTTPS and
  without a redirect. In any other run it gets the full website, as before,
  so the domain is never left pointing at the small site.
- The data file never waits on the domain. If the website's repository
  holds the domain and the domain does not serve the run's website within
  11 minutes, the deploy still happens and a `domain-site` job turns the run
  red afterwards.

**Not changed.** The apps' addresses (0020's "not decided here" is settled:
they stay on github.io). The data file's bytes, its checksum and its
`ETag`-based refresh. The privacy policy's wording. The rolling release.

**Tests.** `pipeline/tests/test_github_io.py`: the data file byte for byte,
each kept page equal to the website's page plus its canonical line, a page
at every path of the website, no page that could
be indexed as a second copy (with negative controls), nothing but the data
file and pages published, and a refusal that writes nothing when a file the
apps rely on is missing. `tests/test_domain_site_workflow.py`: the wiring,
each rule with a negative control; the push step's own script run against a
local repository (a first push, a replaced branch, a domain saved in the
settings kept, another domain refused, a branch that moved not overwritten,
the key never printed); and the wait step's own script run against a
stand-in for the domain (this run's file, the previous deploy, a matching
checksum over other bytes, no answer).

**Reversible.** Yes: unset `DOMAIN_SITE_REPO`, run the workflow so this
repository's Pages site is the full website again, then move the domain back
in the two repositories' Pages settings.

## 0063 — iPhone 1.0.2: what someone follows or looks up stays out of sight, and every link is https (2026-11-17)

**Status: accepted (owner, 2026-11-17: all five, with tests). The wording
marked below is the owner's to approve.**

**Decision.** Five small changes to the iPhone app, none of which adds a
feature or a request.

1. **The data request stays on one host.** The app's one `URLSession` has a
   delegate, `SameHostRedirects`, that follows a redirect only when it
   stays on the endpoint's own scheme, host and port. Any other redirect is
   not followed: no request is made to the other host, and the refresh is
   "no update" (the stored data stays, and nothing is shown as an error). It keeps 0002's "the app talks to one host" true whatever
   a server answers.
2. **The Up Next widget on a locked iPhone.** A show's title and its
   episode line are `.privacySensitive()`, so the system draws them as
   blank bars while the iPhone is locked (StandBy, the Today view). The
   header, the counts and the data's date name no show and stay.
   VoiceOver reads "Hidden while locked" for a hidden row *(new spoken
   wording, for the owner's approval)*.
3. **Search and the keyboard.** Both search fields set
   `.autocorrectionDisabled()`, so a title or a name typed there is not
   learned by the keyboard.
4. **Links from the data file.** The app only hands links to the system
   (`openURL`); it never fetches them. From 1.0.2 every one is https
   (`SecureLink`):
   - an `https` link is kept as recorded;
   - an `http` link opens as `https`, same host and path. On the 2026-11-14
     snapshot 44 of 1,371 where-to-watch links are recorded as plain HTTP
     (amazon.com, youtube.com, cwtv.com and others). Leaving them out would
     tell the person a show has no where-to-watch link when LezWatch.TV
     records one, so they are kept and opened over https; a site that does
     not answer over https shows Safari's own error;
   - anything else (a phone number, a message, another app's scheme, a
     file, a link with a user name in it) is not opened. For a
     where-to-watch entry it is left out and the show's other entries
     stand. For the file's own links (the credits, the licenses, a source
     page, a TVmaze schedule page) the file is refused whole and the last
     good data stays, as for any other broken file.
   - a where-to-watch entry's `host`, which the "Watch on …" label is built
     from, must be the host its link opens (case ignored). An entry
     labelled with another host is left out.
5. **The privacy policy's widget sentence.** The app writes the widget's
   small file whether or not the widget is added (so a widget added later
   has something to show at once). The policy said "If you add the Up Next
   widget"; it now says "whether or not you add the widget" *(wording for
   the owner's approval)*. The code is unchanged: writing the file only
   when a widget exists would leave a newly added widget empty until the
   app is next opened.

**Not decided here.** Whether favorites and the widget's file should be
kept out of device backups (the owner decides after 1.0.2). A size limit
on the downloaded file and a signature on it. Pinning the sources' own
links to their hosts in the app (the pipeline's license gate already does).
The Android app, which is not part of this release.

**Tests.** `RedirectTests` runs the refresher against a real HTTP server on
the loopback interface that answers with a real redirect to another host
name: one request is made, the outcome is "no update", the stored file and
its ETag are untouched; a redirect on the same host is followed; and a
control shows a plain session following the same redirect to the second
host. `LinkSafetyTests` holds every link field of the fixture to https
(found by reflection, so a field added later is covered), refuses a file
for each field in turn, and checks that no where-to-watch link in the
bundled snapshot is lost. `PrivacySurfaceGuardTests` reads the widget and
search sources, with negative controls. `WidgetRenderTests` draws the
widget as a locked iPhone does.

**Reversible.** Yes, each on its own.

## 0064 — Three search and sharing fixes that add no sentence to any page (2026-11-17)

**Status: proposed (branch `seo/traffic-2026-11`). Needs Chelsea: merging it
is the decision. Numbered 0064 because 0060 and 0061 are taken by open pull
requests and 0063 by the 1.0.2 privacy branch. Site generation only: no app
code, no workflow, no snapshot field.**

**Why now.** Search Console shows the site's Google impressions falling from
about 500 a day to almost none between 2026-11-12 and 2026-11-13, on every
page at once, with no deploy in that window. The cause is on Google's side
and this change does not claim to fix it. These three are the changes that
are worth having whatever Google does next, and none of them adds or changes
a sentence a visitor reads.

**1. "More shows" links lead to open pages.** A show page's two "More shows"
links were the shows before and after it in the published order, held back
or not (0023). They are now the nearest show before it and the nearest after
it whose page is open to search engines, the same set the sitemap lists
(0028's `indexed_show_ids`). On the 2026-11-17 snapshot, 144 show pages are
open: before, 29 of them were linked from no other open show page and 52
from fewer than two, and 309 of the 863 show-to-show links on open pages led
to a held-back page; after, every open page is linked from at least two
other open pages and 165 links lead to a held-back page (all of them
"Shows like" links, whose rule is unchanged). A held-back page links on to
two open pages. With fewer than three open pages the plain neighbors are
used. The list still holds show titles only.

**2. Link-preview tags on the show pages, the shows index and the airing
page.** The home, findings and press pages carried Open Graph tags; the
pages people are most likely to share did not, so a pasted show link drew a
bare address. Each of these pages now carries the same six tags and
`twitter:card`, filled from the page's own title, description and canonical
address. The spoiler rule holds because the title and the description
already hold no answer (0027, 0045); a test checks the tags against the
sealed answer as well. As on the home page (0026), there is no `og:image`.

**3. `sameAs` names IMDb and Wikidata.** The TVSeries structured data
already named the show's LezWatch.TV and TVmaze pages. It now also names the
show's IMDb page, built from the IMDb title id LezWatch.TV records
(`external_ids.imdb`, only when it has the form of a title id), and the
show's Wikidata item where the snapshot holds one (0055: only where two ids
agreed). On the 2026-11-17 snapshot that is all 364 built shows for IMDb and
89 for Wikidata. It tells a search engine which series a title such as
"FROM" or "Ghosts" means. Nothing is matched by title. The page shows no
IMDb or Wikidata link and loads nothing from either.

**Not done, on purpose.** No new page, no page opened to search and no
sitemap change: adding template pages while Google is showing none of them
is the wrong direction. No FAQPage (0051 stands). No image. Nothing about a
real person is added: the structured data still names characters only.

**Tests.** `pipeline/tests/test_show_pages_open_links.py`,
`test_show_pages_link_previews.py` and `test_show_pages_same_as.py`, each
with negative controls.

**Reversible.** Yes, each part alone: call `neighbors` and `related`
without the open set; remove the tag block from the three templates; drop
`imdb_url` and `wikidata_url` from `_series`.

## 0065 — The home page names twelve more shows, "Some of the other shows" (2026-11-17)

**Status: proposed (branch `seo/home-other-shows-2026-11`). The owner chose
the heading and the twelve titles on 2026-11-17; merging it is the last
step. It extends 0026 and changes nothing 0026 decided.**

**Decision.** Below "Some of the hand-picked shows" the home page gains a
second list under the heading "Some of the other shows": FROM, Will Trent,
The Mentalist, The Fosters, The Owl House, The Vampire Diaries, Helluva
Boss, SWAT, Elsbeth, Manifest, The Loud House and Craig of the Creek, in
that order. The list is fixed in the repository as LezWatch.TV ids
(`site_index.OTHER_ON_HOME`). Each title is read from the snapshot, so it is
spelled exactly as the show's own page spells it.

**Why.** These twelve pages drew the most searches of any page that is not
hand-picked, and Google stopped showing most of them on 2026-11-12. The home
page is the one page Google still indexes and re-reads, and until now it
linked by name only to hand-picked shows. This gives the twelve a direct
link from it. It is a link, not a promise that Google will index them again.

**Rules.** A show is named only when it is in the snapshot and its page was
published, so every link resolves. A hand-picked show is never named a
second time. With no show to name there is no heading. With no hand-picked
list above it there is no second list, since "other" means other than those.
On the 2026-11-17 snapshot all twelve pages are built, open to search
engines and in the sitemap, and none is hand-picked.

**Spoiler rule.** Unchanged from 0026: the list holds show titles and
nothing about any character.

**Tests.** `pipeline/tests/test_home_other_shows.py`, read with
`html.parser`, with negative controls.

**Reversible.** Yes: empty `OTHER_ON_HOME`, or remove the template block.

## 0066 — The freshness incident issue closes itself and speaks only on a change (2026-11-19)

**Status: accepted. Chelsea approved it on 2026-11-19 (delivery audit,
problem 4). It changes how `freshness.yml` handles its issue, not what
counts as stale.**

**Why.** The alarm opened #91 on 2026-10-21 for one failed nightly run. The
file was fresh again the next morning, but the old steps added a "Fresh
again" comment every time a new snapshot was published and left closing to
a person after the postmortem. Four weeks later #91 had 36 comments, and a
real alarm (two on 2026-11-08) sat between daily recovery notes where it
was easy to miss.

**Decision.** `scripts/freshness_issue.py` decides, and the workflow only
carries out its answer. At most one `snapshot freshness:` issue is open. An
alarm with none open opens one, or reopens the last one this workflow closed
if that was under 72 hours ago, since a relapse that soon is most likely the
same incident. While it is open, a comment goes up only when the state
changes: a new severity or a new set of reasons. Another failed nightly run
for the same reason, or a file that is merely older, is not news. A move to
SEV2 swaps the `sev3` label for `sev2`; a move back keeps `sev2`. When the
file is fresh again the issue gets one comment and closes itself.

**What this departs from.** INCIDENT-RESPONSE-STANDARD IR-03 says an
incident is not closed until its postmortem is committed. Here the issue
closes on recovery, so its open and close times measure the outage, and the
postmortem is still owed afterwards, within IR-06's cadence. The standard's
weekly check flags a closed `incident` issue with no postmortem, so a
missing one is still caught.

**Tests.** `tests/test_freshness_issue.py`: one issue, quiet on a repeat,
one comment per change, close on recovery, reopen inside the window and not
after it, never reopen an issue a person closed, issues written before this
change, the command line, and that the workflow acts on every answer, with
negative controls.

**Reversible.** Yes: revert the workflow step and the script.

## 0067 — Roll back the second widening batch (2026-11-21)

**Reverted before it deployed (owner, 2026-11-21, 16:50 PT).** A Search Console read the same afternoon found the site-wide drop (3,458 impressions in the 7 days to 11-11, 3 in the 7 days to 11-21) began on 11-12, during Google's November 2026 core update, and Google had last crawled the batch-2 pages on 11-04/05, before the hold-back went live. Rolling the batch back would change pages Google has not yet re-read, mid-update, and muddy the recovery read. The site stays as Google last saw it; the decision below is kept for the record and re-read on 2026-12-05 (`_agent-tools/growth/qf-visibility-2026-11-21/README.md`).

**Status: accepted (owner, 2026-11-21: "Roll back batch 2"). It reverses the
indexing in 0057 under 0028's own rule ("Stop and roll back the last batch if
the hand-picked pages' impressions fall"). It keeps 0057's list as a record.**

**Evidence.** Search Console for `sc-domain:queerframe.app` (`dataState: all`,
read-only scope). Daily impressions: 616 on 11-08, 607, 556, 519, 259 on
11-12, then 21, 17, 1, 1 and 1 from 11-13 to 11-19; no click since 11-12.
URL Inspection on 2026-11-21 over the 60 open show pages with the most
impressions: 57 "Crawled - currently not indexed" (32 on 11-14) and 3
indexed. None of the 60 had been crawled since 2026-11-04 or 2026-11-05.
Live on 11-21: `robots.txt` allows all, the pages checked return 200 with a
self-canonical and no robots tag, and the sitemap lists 149 URLs, so no
technical fault on the site explains it. Google dropping a young site's
similar template pages without a recrawl is the risk 0028 hedged against.
Not known: whether a Google update landed near 11-12, or whether Search
Console shows a manual action (only the owner can read that page).

**Decision.** `INDEX_EXTRA_IDS` is `INDEX_FIRST_BATCH` again (50 ids);
`INDEX_SECOND_BATCH` stays in `show_pages.py`, unused. Its 44 pages are
still built and linked, carry `noindex,follow` and leave the sitemap. On the
current snapshot the sitemap goes from 149 to 105 URLs. Page content does
not change. The proposed small-cast batch (0060, PR #149) and the proposed
third batch of 46 stay unmerged.

**The check.** Read Search Console and URL Inspection again on about
2026-12-05. Reopen the batch only after the remaining pages are indexed and
earning again.

**Reversible.** Yes: `INDEX_EXTRA_IDS = INDEX_FIRST_BATCH | INDEX_SECOND_BATCH`.

## 0072 — Price: $0.99, one-time (2026-12-07)

**Status: accepted (owner, 2026-12-07). It replaces the figure in 0011 and
0015, and the one the sentences of 0058 and 0059 quote. Everything else in
those entries stands.**

**What changed outside the repository.** The owner permanently changed the
US price in App Store Connect from $4.99 to $0.99. The US listing showed
$0.99 the same day, while queerframe.app still said "$4.99 in the US".

**Decision.**

- One-time purchase at **$0.99** (US), no in-app purchase, no subscription
  (0003).
- The site still names the figure as the US price (0058). Only
  `app_store.PRICE` changes, so every sentence keeps its wording.
- Google Play keeps the App Store's price (0018): `play_store.PRICE_COPY`
  and `docs/play-store/play-listing.json` say $0.99. The app is not on
  Google Play, so no live page changes there.
- Earlier entries and CHANGELOG sections keep the figure that was true when
  they were written.

**Search.** The figure is on every page that mentions the app, so those
pages' fingerprints change once and their sitemap `lastmod` moves with them.
No title, description, heading or URL changes.

**Reversible.** Yes: set the price in App Store Connect, then the same
constants.

## 0073 — iPhone 1.1: ask from another app (2026-12-16)

**Status: proposed. The owner approved the scope on 2026-12-16 (the 2.0
plan, part 3, every recommended option); the sentences below and the review
risk under "Share" are hers to accept before this merges.**

Four ways in from outside the app, none of which adds a request, a host, an
account or anything kept (0002).

**Share.** A share extension, `ios/QueerTVGuideShare`, puts the app in the
share sheet for a web link or plain text, and for nothing else (its
activation rule lists those two types). It reads the shared link and title,
hands them to the app on the app's own URL scheme (`queerframe`), and
closes. It has no catalog, no entitlement, no App Group and no storage. Its
privacy manifest declares nothing.

- The app does the matching, in GuideCore (`ShareIntake`), as a pure
  function. An IMDb id in the link must equal a show's `external_ids.imdb`.
  A Netflix title id must be one a show's `watch_links` holds. Otherwise the
  shared title must equal a show's `title` or one of its `alternate_names`,
  whole, ignoring case and accents.
- A match opens that show with the answer closed. Sharing a link never
  opens a reveal.
- No match opens Search with the shared text filled in and a sentence
  saying the catalog has no record. It never says the show has no queer
  characters: LezWatch.TV not listing a show is absence of a record, and it
  is worded as that.
- An id or a name that more than one show carries is not guessed at (two
  IMDb ids and five names in the 2026-12-16 snapshot). It opens Search with
  the text filled in and says there is more than one.
- The link is read and dropped. It is not written to UserDefaults, a file
  or the pasteboard, and it is not sent anywhere. `SourceTreeGuardTests`
  fails if the extension gains storage or a network call, with a control
  that proves the check can fail.
- **Review risk.** A share extension has no public call that opens its
  containing app. `NSExtensionContext.open` returns false there (measured,
  iOS 26.5). The extension therefore asks the application object up the
  responder chain to open the link, the long-standing way share extensions
  do this. Apple does not document it. If review objects, or a later iOS
  stops honoring it, the extension shows one sentence telling the person to
  open the app and search, and the Shortcuts action below ("Look Up a
  Shared Link or Title") is the documented route to the same matcher. The
  extension can be removed without touching the rest of this entry.
- The scheme is not a secret and any app can call it. What arrives on it is
  treated as untrusted: only `share` is understood, only http and https
  links are read, the text is cut to 2,000 characters before matching and
  80 before it reaches Search, and the only thing it can do is open a show
  or fill in Search.

**Spotlight (#71).** The app indexes every show and character in the
catalog on the device (Core Spotlight, an index of its own named
`catalog`), so a search from the Home Screen finds them and opens the app
on that screen, answer closed. An entry carries the name, other names, and
one line: "TV show · years · network" or "Character in … · Played by …".

- The index is built from the snapshot alone. Favorites and anything a
  person follows are never indexed, so nothing in Spotlight says what
  someone looks at (0063). A test reads the indexer's source for it.
- No entry carries a death, a death-revealing tag or the show's "worth it"
  verdict. A test changes every death record in a snapshot and requires the
  entries to come out byte-identical.
- The index is rebuilt only when the snapshot's digest changes.

**Shortcuts and Siri (#72).** Three actions (App Intents): "Open a Show",
"Open a Character", and "Look Up a Shared Link or Title". Each opens the
app and returns nothing: no dialog, no snippet, no value for a later action
to read. So nothing sealed can be spoken by Siri or shown on a locked
phone. `SourceTreeGuardTests` fails on an intent that returns a value or a
dialog. Siri is given phrases without a show's name in them and asks
"Which show?", because suggested names would have to come from somewhere,
and what a person follows is the one place they must not come from. This
is new work on main. The old `feat/siri-shortcuts` branch is not used.

**Two filters.** In the existing filter sheet:

- "Airing now" keeps shows LezWatch.TV lists as still running (`on_air` is
  yes: 206 of 2,299 shows on 2026-12-16). It does not mean an episode this
  week, and the sheet says so. A show whose status is not recorded is not
  "not airing": it is simply not in a list that requires a recorded yes.
- "Gender" and "Sexuality" keep shows with a listed character LezWatch.TV
  records that way. Pick from both and one character has to match both.
  LezWatch.TV's own placeholders ("Unknown" gender, "Undefined" sexuality)
  are what it writes when nothing is recorded. They are never offered as a
  choice and never match one (the portfolio's absence rule). Romantic
  orientation is not offered: 7,415 of 7,506 characters have none recorded.

**Android.** None of this is built for Android. 0018's "parity with iOS"
is amended for 1.1: iPhone first, Android follows only if Google Play
reopens (owner, 2026-12-16, decision B of the 2.0 plan). The shared golden
file is unchanged, so the ported search still agrees with GuideCore for
every filter Android has.

**Guards.** The product name is now allowed in a third file, the
extension's build settings, because the share sheet shows the extension
under the app's name. `make appstore`, `make greenlight` and the release
workflow's read-back of the archive cover the extension: its version and
build match the app's, its privacy manifest is present and empty, and its
binary references no required-reason API. Three Apple frameworks join the
import allowlist: CoreSpotlight, AppIntents and UniformTypeIdentifiers.

**The Netflix app is unverified.** A netflix.com link is matched, and every
netflix.com where-to-watch link in the 2026-12-16 snapshot that carries a
title id (263; two more are vanity addresses with none) opens its own show
in the tests. What the Netflix app itself hands to
the share sheet has not been seen: nobody on this project has an account to
try it with. If it shares a link of another shape, the share falls back to
the title in the shared text, or to Search. No listing, release note or
screen says the Netflix app works until someone has tried it.

**Not yet seen working.** Spotlight results, and a run from the Shortcuts
app or Siri. In the iOS 26.5 simulator the system's index service never
answered the app, for this index or for a write to the default one, and no
result appeared. Shortcuts listed both shortcuts but could not run them
("Couldn't find AppShortcutsProvider"), while the app's own lookup of that
type succeeded and the system's link service refused the app's connection.
`CatalogIntentsTests` runs each action inside the app instead. Both need a
check on a device (a TestFlight build) before 1.1 is submitted; if either
fails there, it is a defect in this entry's work, not a simulator quirk.

**Owner steps.** A new App ID, `com.chelseakr.queertvguide.share`, with no
capabilities, and a distribution provisioning profile for it, in the Apple
developer portal. The App Store privacy label does not change. The privacy
page on the website gets no new sentence from this entry: whether it should
say that a shared link is read on the phone and dropped is hers to decide.

**Reversible.** Yes. Each of the four is separate: remove the extension
target and the URL scheme, delete the index (`deleteAllSearchableItems`),
remove the intents file, remove the filter rows.
