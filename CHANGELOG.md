# Changelog

All notable changes to this project are recorded here, in the
[Keep a Changelog 1.1.0](https://keepachangelog.com/en/1.1.0/) format. The
project will use [Semantic Versioning](https://semver.org/) for the app
(`MARKETING_VERSION`) and the pipeline (`pipeline/pyproject.toml`); the
snapshot contract versions itself separately (`schema/snapshot.v1.json`).

Entries describe what a user of the app, or a consumer of the published
snapshot, would notice.

## [Unreleased]

### Changed

- The app costs $0.99 once in the US (it was $4.99). The website, the store
  listing files and the setup notes say so (DECISIONS 0072).

- The second widening batch's rollback (DECISIONS 0067) was reverted before it went live: the site stays as Google last crawled it while Google's November core update rolls out. Re-read on 2026-12-05.

### Added

- iPhone: Queer Frame is in the share sheet. Share a show's link or title
  from a browser or another app and the app opens on that show, with the
  "does she die" answer still closed. An IMDb or netflix.com link is matched
  by its id. A show the catalog does not hold opens Search with
  the title filled in and says the catalog has no record of it. The shared
  link is read on the phone and dropped (DECISIONS 0073).
- iPhone: shows and characters from the catalog turn up in Spotlight
  search. Favorites are never put there, and no entry says who dies (#71).
- iPhone: three Shortcuts actions, "Open a Show", "Open a Character" and
  "Look Up a Shared Link or Title", and Siri phrases for the first two.
  They open the app and say nothing else, so the answer stays closed (#72).
- iPhone: two more search filters. "Airing now" keeps shows LezWatch.TV
  lists as still running. "Gender" and "Sexuality" keep shows with a
  character recorded that way; a character with nothing recorded is never
  counted as a match.

- Website: while the app is on the App Store, `/llms.txt` (the file written
  for AI assistants) no longer says the app will be linked "once it is on
  the App Store". It links the app, with the price and the rounded show
  count a show page's top line gives, under its own App Store campaign
  token, `llms`, so App Store Connect counts what assistants send. It also
  links the findings page and the press page. With the switch off the file
  is unchanged, byte for byte. It still names no show and no character
  (the owner's wording, approved 2026-11-18).
- Website: the home page names twelve more shows under "Some of the other
  shows", below the hand-picked ones: FROM, Will Trent, The Mentalist and
  nine others that are not hand-picked. Titles only, each linking to the
  show's page (DECISIONS 0065, proposed).
- Website: a show page, the shows index and the airing page now carry
  link-preview tags, so a link pasted into a message or a post shows the
  page's own title and description instead of a bare address. The tags
  repeat what the page already says: no answer, no image (DECISIONS 0064,
  proposed).
- Website: a show page's structured data now also names the show's IMDb
  page and, where the snapshot holds one, its Wikidata item, so a search
  engine can tell which series a title means. Nothing shows on the page
  (DECISIONS 0064, proposed).
- Android: a long press on Queer Frame's icon offers "Search", which opens
  Search with the keyboard up, and "Favorites", which opens Favorites and its
  next episodes. The shortcuts are set on the phone by the app; they need no
  permission and send nothing.
- The website's App Store links now carry the account's provider token, so
  App Store Connect's Campaigns view starts counting which kind of page sends
  people to the listing. The token is in every campaign link and is not a
  credential (DECISIONS 0056).
- Search finds a show by its other titles: "Call My Agent!" finds Dix pour cent.
  The snapshot now fills `alternate_names` and some unknown season counts from
  Wikidata, only where two ids agree, without replacing a LezWatch.TV or TVmaze
  count. A Wikidata outage changes nothing (DECISIONS 0055).
- Every App Store link on the website can now carry Apple's App Store
  Connect campaign tokens, one per page type (home, shows, show,
  show-top, airing, notfound, press), so App Store Connect can count which
  kind of page sends people to the listing. The links stay plain until the
  owner adds the account's provider token. The website still has no
  analytics, no cookies and no requests to other sites (DECISIONS 0056).
- Show pages now say near the top, before the spoiler warning, that Queer
  Frame is also an iPhone app for $4.99 once, with a link to the App Store
  (DECISIONS 0056).
- 44 more show pages are open to search engines: the held-back pages that
  Google showed at least 5 times in the 28 days to 2026-11-08, or for a query
  it reported, or that earned a click. The sitemap goes from 105 to 149
  URLs; the pages themselves do not change (DECISIONS 0057).
- Every show page asks each listed character's question after the sealed
  answer: "Is <name> <label> in <show>?" with LezWatch.TV's own gender and
  sexuality terms ("a lesbian", "bisexual", "a trans woman",
  "non-binary"; "without a stated orientation" when LezWatch.TV records
  none), and "Does <name> die in <show>?", whose answer stays behind the
  same reveal as before. Past 8 characters the rest sit behind a "Show all
  <n> characters" control that needs no script (DECISIONS 0051).
- A show page whose show has a TVmaze next episode now says so in one line
  above the app block, "Next episode: <date>, per TVmaze.", with "Get a
  reminder in the app." when the App Store switch is on. A show with no
  next episode gets no line (DECISIONS 0051).
- Every show page, the shows index, the airing page and the 404 page now
  end with the same "Get the iPhone app" block as the home page: one
  sentence on what the app adds (favorites with next episodes, the Up Next
  widget, new-episode reminders, offline use), Apple's App Store badge and
  the price (DECISIONS 0047). Before, show pages had a plain text link and
  the 404 page had none. Nothing changes while the App Store switch is off.
- A dated findings page, `/findings/finales/`: of queer regulars who die
  and whose death can be placed in an episode, 35% die in a season finale,
  against 8% of episodes; deaths are spread evenly across a show's seasons;
  series finales are a smaller, supporting line (DECISIONS 0042). It names
  no show or character, states its method and caveats, credits LezWatch.TV
  and TVmaze, and offers a counts-only CSV under CC BY-SA 4.0.
- A press page, `/press/`: what Queer Frame is, price, platform, that it
  collects no data, its sources, the findings headline, the contact address,
  and the app icon and screenshots. Both pages are linked from the footer
  and listed in the sitemap.
- The snapshot places each recorded death in a season and, where the air
  date allows, an episode (DECISIONS 0041): `placements` on each
  `death.dates[]` entry, `episode_counts` on each show, and
  `coverage.placements`. They come from TVmaze's episode lists for joined
  shows with a recorded death (season, number, air date and type only). On
  the 2026-11-06 data, 67.5% of death events place at the episode level,
  15.4% in a season only, and 16.8% cannot be placed, which the snapshot
  says with a reason. The fields are optional, `schema_version` stays "1",
  and the apps and the website do not change yet.
- The website has its own look, taken from the app icon: aubergine and
  coral colors in light and dark mode, a condensed title face, the icon as a
  header mark and browser-tab icon, and the answer box drawn as a sealed
  frame (DECISIONS 0038). It still loads nothing from any other site, and a
  closed answer still shows nothing. Addresses with no page get a
  Queer Frame not-found page with links home, instead of GitHub's.
- An "Email support" row in About, on iOS and Android, under "Rate": it
  opens a new message in the person's own mail app to the support page's
  address, with the app and version in the subject (DECISIONS 0039). The app
  sends nothing itself; with no mail app, the row opens the support page.
- Show pages date the next episode from TVmaze in a "Next episode, per
  TVmaze" row ("Season 4 premiere, Friday, November 20, 2026"), and the
  opening sentence says when a listed date is the first episode of a new
  season (DECISIONS 0037). No row when TVmaze lists nothing usable, and no
  episode names.
- Each character on a show page has a link anchor from its LezWatch slug
  (`/shows/pose/#candy-ferocity`) and says who plays her, with the actor
  names LezWatch.TV gives ("Candy Ferocity, played by Angelica Ross"),
  regulars first (DECISIONS 0035). No new pages, no actor pages, and still
  no character years, death dates or clichés outside the closed answer.
- After each nightly deploy, the website's new and changed pages are
  announced to IndexNow (https://www.indexnow.org/documentation), so Bing
  and the other participating engines can crawl them sooner (DECISIONS
  0034). A night with no real change announces nothing but the
  airing-now page, whose date window moves each day. The site root
  serves the IndexNow key file and `lastmod.json`, one fingerprint per
  sitemap page. No page text changes.
- One airing-now page on the website, `/airing/` (DECISIONS 0033): the
  queer shows LezWatch.TV marks on air that TVmaze lists a new episode for
  through the end of the fourth month ahead, with season premieres first and
  soaps and telenovelas under their own heading. Each line gives the
  network, the date ("Friday, November 20, 2026"), the season and episode
  when known, and how many queer characters LezWatch.TV lists, and links to
  the show page. It names no episode and no character. It is in the sitemap,
  and the home page and the shows index link to it.
- Each show page opens with a sentence only that show can have (DECISIONS
  0029), built from the snapshot: the number of listed characters, the
  network and years, two character names (regulars first) and, from
  TVmaze, when the most recent episode aired and when the next is listed.
  For example: "LezWatch.TV lists 61 queer characters in The L Word
  (Showtime, 2004 to 2009), including Shane McCutcheon and Alice
  Pieszecki. Its last episode on TVmaze aired on March 8, 2009 (season 6,
  episode 8)." It says nothing a death record decides and no episode name,
  and a fact the snapshot lacks is left out rather than shown as "Unknown".
  The fixed paragraph after it is shorter and still names the
  bury-your-gays trope.
- A plain-language terms of use page for the website, `terms.html`, static
  like the privacy and support pages and copied into the site by the same
  publish step. Every generated page's footer links it next to the privacy
  policy. It names who runs the site, says it is not affiliated with
  LezWatch.TV or TVmaze, warns about spoilers, says the data can be wrong or
  late and that "unknown" does not mean a character lives, restates the
  CC BY-SA 4.0 terms for reuse, and sets California law. Not reviewed by an
  attorney.
- Show page titles and descriptions answer more of what people searched
  (DECISIONS 0027). The title counts the listed characters ("Do any of the
  61 queer characters in The L Word die?") when it fits in 60 characters;
  the description gives the count, names up to three characters with the
  identity the page already shows ("Lisa Simpson (bisexual)") and says who
  dies, if anyone, is behind a spoiler warning. The home page description
  names LezWatch.TV as the source. No death answer moves out of the closed
  element, and nothing about the App Store switch changes.
- A home page at https://queerframe.app/ (DECISIONS 0026), in place of the
  "Queer Frame snapshot" page: what Queer Frame is, how the closed answer
  works, the privacy and source lines, links to the hand-picked shows and
  to every show A to Z, and a line saying the iPhone app is coming soon,
  with no link until the App Store switch is on. It names no answer. The
  data description moves to https://queerframe.app/data/, linked from every
  page's footer; `snapshot.v1.json` and its `.sha256` keep their URLs. The
  sitemap lists the home page.
- Show pages for about 360 shows, up from 50 (DECISIONS 0025): the
  hand-picked 50, then every show with at least 5 listed characters and a
  TVmaze match, most listed first. The shows index lists the hand-picked
  shows first and then every show A to Z by letter, with a list of letters
  to jump to. The spoiler rule, the credits and the App Store switch are
  unchanged.
- Show pages use the words people search with (DECISIONS 0024): the title
  asks "Do any queer characters die in <show>? Spoiler-free", the
  description names the listed characters (regulars first), the characters
  heading reads "LGBTQ characters in <show>", and one fixed sentence names
  the bury-your-gays trope. The structured data adds a schema.org TVSeries
  (facts and character names only) and the shows index an ItemList. Each
  page links to up to four similar shows (LezWatch.TV's similar shows, then
  shared genres), and, while the App Store switch is off, says without a
  link that the iPhone app is not on the App Store yet. No death answer
  moves out of the closed element.
- Show pages link to the shows before and after them and to the shows
  index, and say "Spoiler warning" before the closed answer (DECISIONS 0023).
  With `APP_STORE_LIVE` on, the show pages and the shows index also carry
  Safari's Smart App Banner and an App Store link with the price; off,
  nothing changes.
- A `greenlight` gate in `make verify` and the pipeline CI job: Greenlight
  v0.2.0's static App Store preflight over the app and widget targets,
  installed at a pinned commit with a module-hash check. A CRITICAL or HIGH
  finding fails it; with no Go it is reported as skipped locally and fails
  in CI. Nothing about the app changes.
- The 50 show pages are a hand-picked list (`pipeline/data/show_pages_pinned.json`,
  DECISIONS 0021) in place of "most listed characters". An entry missing
  from the snapshot or with no listed character is skipped and logged by
  name, and the character-count rule fills the slot; without the file that
  rule is the whole rule.
- A web page for each of the 50 shows with the most listed characters
  (DECISIONS 0019): "does she die in <show>", with the full answer behind a
  closed spoiler control, "Unknown" where LezWatch.TV has recorded nothing,
  and both sources credited. `make site` builds them. The privacy policy has
  a "This website" section.
- The show pages are published on https://queerframe.app (DECISIONS 0020):
  the nightly run builds them into the Pages site beside the snapshot, with
  `sitemap.xml` (dated from the snapshot, not the clock) and a `robots.txt`
  that allows everything. The data index at the site root links to them. If
  the pages cannot be built the run prints a notice and still publishes the
  snapshot.
- A hand-kept store sales ledger (`docs/metrics/store-sales.csv`) and a
  check, run by `make policy`, that refuses a malformed, duplicate,
  out-of-order or premature row. The app has no telemetry, so the stores'
  own monthly reports are the only sales numbers. The ledger starts empty;
  a month with no row is a month nobody recorded, never a zero.
- Queer Frame for Android (DECISIONS 0018): a native app with the
  iPhone app's features, the same data file and the same privacy posture.
  Search and filters, show and character pages with the closed "does she
  die" reveal, favorites with backup files that move between iPhone and
  Android, new-episode reminders set on the device, an Up Next home-screen
  widget, a first-run guide, links that open a show, and a two-pane layout
  on tablets. Not yet on Google Play.
- The path to Google Play: `make playstore` checks the Android app's Play
  listing, and its Data safety and content-rating answers, against the
  build on every change, and `docs/play-store/OWNER-STEPS.md` lists the
  steps only the owner can take, including the closed test a new personal
  Play account must run first.

### Changed

- The 44 show pages of the second widening batch are held back from search
  again (`noindex,follow`, out of the sitemap) after Google stopped showing
  the site from 2026-11-13. The pages are still built and linked
  (DECISIONS 0067).
- The staleness alarm's `incident` issue now speaks only when something
  changes. It comments when the alarm's severity or reason changes, not on
  every run; once the published file is fresh again it says so once and
  closes itself, and an alarm within 72 hours reopens it. Before, the one
  issue stayed open for weeks with a "Fresh again" note every day
  (DECISIONS 0066).
- Website: the two "More shows" links on a show page now lead to the
  nearest shows before and after it whose pages are open to search engines,
  so every open page is linked from at least two other open pages. The list
  still holds show titles only (DECISIONS 0064, proposed).
- The website can publish from a repository of its own. With the
  `DOMAIN_SITE_REPO` variable set, the nightly workflow pushes the website
  there, and this repository's Pages site serves the data file, the privacy,
  support and terms pages, and pointers to queerframe.app, with no custom
  domain, so the app's data request stays on one host. Every queerframe.app
  address is unchanged (DECISIONS 0062).
- The website's sitemap now dates each page by the day its content last
  changed, carried from the live site, instead of the build date on every
  page every night (DECISIONS 0061).
- The website's App Store links no longer name the US storefront, so Apple
  opens the listing in the visitor's own country; the campaign tokens are
  unchanged. The price is named as the US price wherever it appears: "$4.99
  in the US; the App Store shows the local price where the app is sold."
  under the badge, "a one-time purchase ($4.99 in the US)" on a show page's
  top line, and "$4.99 in the US" on the press page (DECISIONS 0058).
- The App Store line on a show page now says what the app does for the
  visitor and sits directly under the opening, above the "Does she die"
  paragraph, so its link is on a phone's first screen. A show with a dated
  TVmaze next episode leads with that episode and the reminder; every other
  show leads with "Checking a show before you start it?". Both give the
  number of shows the app covers, computed from the snapshot and rounded
  down, and the US price (DECISIONS 0059).
- A death date for a character LezWatch.TV lists as alive is no longer counted
  as a death in the apps, as on the website (DECISIONS 0052, 0053). The
  snapshot carries a new optional `death.counted`; the apps say "LezWatch.TV
  records a death date (2019) for <name> but lists the character as alive, so
  it is not counted here." instead of "dies". Older snapshots and 1.0.0 apps
  read as before.
- Show page titles lead with what people search, "<n> LGBTQ characters in
  <show>", then ask "Do any die?" (DECISIONS 0045). Descriptions end with
  "Whether anyone dies stays hidden until you tap." Neither ever depends on
  a death record, and a test checks that.
- 50 more show pages are open to search (DECISIONS 0046): the held-back
  pages that Google already showed in Search Console's 28 days to
  2026-11-07 (at least 5 impressions, a reported query, or a click). They
  join the sitemap and lose `noindex,follow`; their content does not change.
  The sitemap goes from 55 to 105 URLs.
- The iOS and Android apps and their widgets use queerframe.app's aubergine
  in place of blue for links, buttons and the selected tab (#6A2C9C in
  light, #D9B8FF in dark), and the closed Reveal button has a coral edge
  (DECISIONS 0040). Every text use still clears 4.5:1 in both schemes, and
  labels on a filled button are dark in dark mode.
- The Good Wife's show page is open to search again, and The Simpsons' page
  is held back in its place (DECISIONS 0036). The Good Wife earned 9 search
  impressions at position 3 in the 28 days to 2026-11-05 while it was
  noindex; The Simpsons, the one pin no owner list named, earned 2 at
  position 16. Still 50 pinned pages and 52 sitemap URLs.
- Only the 50 hand-picked show pages are open to search for now
  (DECISIONS 0028). The other show pages are still built and linked from
  the shows index, but carry `noindex,follow` and are left out of the
  sitemap, which goes from 365 URLs to 52 on the 2026-11-03 snapshot. A
  build is refused if the sitemap and the robots tags disagree. One list or
  rule in `show_pages.py` widens the set, and the decision says when.

### Fixed

- Snapshot: network names, and the other LezWatch.TV category names, have
  their HTML entities decoded when the pipeline builds the snapshot, so the
  apps and the website show "A&E" and "Seed & Spark" rather than `A&amp;E`
  and `Seed &amp; Spark` (5 shows on the 2026-11-18 snapshot). It takes
  effect with the next nightly snapshot.
- Android: show titles, character names and actor names lose the
  non-breaking space LezWatch.TV's data starts or ends some of them with, as
  on iPhone, so the character screen no longer asks "Does Eva  die?" and
  "Played by" no longer puts a gap before a comma. 4 titles, 16 character
  names and 16 actor names on the 2026-11-15 snapshot; it holds for a
  downloaded file and the bundled one, whatever the pipeline writes.
- Android: a data refresh whose screen goes away before it is answered (a
  pull to refresh, then another tab) no longer leaves "Couldn't reach the data
  server." under the data date. Nothing failed: the check now finishes, and a
  newer file it found reaches the screen at once instead of after a restart.
- Android: the catalog loads after Android has stopped the app in the
  background and the person comes back to it. Before, it showed "Loading
  catalog…" until the app was closed, and turning the phone during the first
  load could leave "Couldn't load the catalog".
- Android: while the catalog loads, Favorites shows the same labeled
  "Loading catalog…" spinner as Search, which TalkBack reads, and if the
  catalog cannot load it says so instead of spinning; a show or character
  opened from a reminder at launch says it is loading instead of "Show not
  found" for a moment. As on iPhone.
- Android: with a search and a filter both on, the count under "N filters on"
  says "Top 50 matches" only when search held more matches back; exactly 50
  matches reads "50 matches". The "Showing the first 50 of …" note's total has
  a thousands separator. As on iPhone.
- Snapshot: show titles and character names are trimmed of leading and
  trailing spaces, including that non-breaking space, when the pipeline builds
  the snapshot, so the website and the Android app lose the gap too. It takes
  effect with the next nightly snapshot.

- One slow LezWatch.TV response no longer costs the night's snapshot: a request
  that fails its three quick tries gets one more try 15 minutes later, once a
  run. If LezWatch.TV stays unavailable the run still fails and yesterday's
  snapshot stays (DECISIONS 0054).

- The Years row, the opening sentence, the structured data and the shows
  index take TVmaze's premiere year when the TVmaze join is by id and the
  gap is one year, or up to 10 years earlier when LezWatch.TV's own
  character years already start before its start year: Chicago Med now
  reads "2015 to present", not "2020 to present", and 9-1-1 "2018 to
  present" (DECISIONS 0049, proposed). A show TVmaze lists as Ended no
  longer says "to present": All American reads "2018 to 2026", in a row
  labeled "per TVmaze". Otherwise LezWatch.TV's years stay.

- A running show's Seasons row no longer shows LezWatch.TV's count when
  TVmaze has aired a later season: For All Mankind now reads "5 so far" in
  a row labeled "per TVmaze", not "1" (DECISIONS 0048). It needs TVmaze's
  premiere year to match LezWatch.TV's start year within a year; otherwise
  LezWatch.TV's count stays.

- The apps count a death on a show only when it falls in that show
  (DECISIONS 0030 and 0032), as the show pages do. The L Word: Generation
  Q's reveal no longer counts Dana Fairbanks, whose recorded death is in
  The L Word; it says the death is not recorded in this show and that one
  death is not counted. The show summary and the "no recorded deaths"
  filter use the same rule. On the 2026-11-05 snapshot this changes 21 of
  2,289 shows.
- The show screen labels the trigger warning as LezWatch.TV's
  trigger-warning level, quotes what LezWatch.TV says the level means, and
  says "Not rated" when there is none, instead of a bare "High" under
  "Trigger warnings". The store listings and the support page say
  "trigger-warning level" instead of "content notes".
- On Android, "Happiness then Tragedy" and "None!" are kept behind the
  reveal, as on iOS.

- Show pages for titles with a non-Latin slug answer at their published URL
  instead of a 404. LezWatch.TV percent-encodes such a slug
  ("the-air-%e0%b9%80..."), and the page was written to a folder named
  with the encoded text, while the host decodes the URL before looking for
  the file. On the 2026-11-03 live site that was 10 of the 365 sitemap
  URLs, all of them linked from the shows index. The page is now written
  under the decoded name and every URL keeps the encoded form. A slug that
  decodes to a separator, a second level of encoding, a dot segment, white
  space, a control character or invalid UTF-8 gets no page, like any other
  unsafe slug.
- One show with an unsafe or repeated slug no longer stops every show page
  from being built (the nightly snapshot then published with none).
  That show gets no page and no link, the build log names it and says why,
  and the rest are built; of two shows with one slug, the first in order
  (hand-picked first) keeps it. A hand-picked show that cannot be built, or
  more than 5% of the chosen shows left out, still refuses the build.
- One TVmaze outage on one show no longer fails the nightly snapshot. When
  TVmaze keeps answering 5xx for a show after the retries, that show keeps
  the schedule fields the last good run mirrored (or, with none, shows its
  schedule as unknown), the run reports how many shows were degraded, and
  the run fails only if more than 5% of the shows asked about were.
- The release workflow's preflight no longer fails on the first release.
  With no earlier `v*` tags its list of earlier builds is empty, and the
  macOS runner's bash 3.2 treated that empty list as an unbound variable
  under `set -u`. The workflow checks now reject that pattern in any
  `run:` step.

## [1.0.2] - 2026-12-07

The second update to Queer Frame for iPhone: version 1.0.2, build 3. Where
a state law may require it, the app asks Apple for the person's age
range when it opens, and does nothing with the answer. The app still
collects no data, and the price, the age rating and the store listing's
promises are unchanged.

### Added

- **App-store age assurance (iPhone).** On iOS 26.2 and later the app asks
  Apple's Declared Age Range for the person's age range when it opens,
  where a state law may require it: when Apple says one applies (Texas now;
  California, Alabama, Utah and Louisiana in 2027) or can't tell. The
  answer stays in memory, is never stored or
  sent, and changes nothing in the app; a missing or declined answer is
  never treated as an adult. iOS 26.5's `confirmed` answer, which replaces
  the payment and ID "checked" answers of iOS 26.2 to 26.4, reads as checked
  by Apple, like those did. The vendored `ios/AgeAssurance` package carries
  the logic, its tests and a negative control; the privacy policy and the
  About screen say so, and the Definition of Done gains the
  significant-change rule.

### Changed

- iPhone app: Export favorites suggests the file name `favorites-backup.json`
  (American spelling) instead of `favourites-backup.json`. The file's format
  tag and JSON key are unchanged, and import never reads the file name, so a
  backup saved by 1.0.1 or earlier under the old name still imports; a test
  covers that.

### Fixed

- iPhone: the Up Next widget hides each show's title and episode line while
  the iPhone is locked (StandBy, the Today view), and VoiceOver reads
  "Hidden while locked" for those rows instead of the show (DECISIONS 0063).
- iPhone: the two search fields turn autocorrection off, so what is typed
  there is not learned by the keyboard or offered as a suggestion in other
  apps.
- iPhone: every link the app opens from its data is an https link. A
  where-to-watch link recorded as plain HTTP opens as https on the same
  host and path (44 of 1,371 on the 2026-11-14 snapshot), and one that is
  not a web link, or whose "Watch on" label would name another site than it
  opens, is left out. A file whose own links (credits, licenses, source
  pages) are not web links is refused, and the last good data stays.
- iPhone: the app's data request stays on one host.
- The privacy policy now says the app keeps the Up Next widget's small file
  whether or not the widget is added, which is what the app has always done.
- iPhone: show titles and character names lose the non-breaking space
  LezWatch.TV's data ends some of them with, so the character screen no longer
  asks "Does Eva  die?" with a gap before "die". 4 titles and 16 names on the
  2026-11-15 snapshot.
- iPhone: a data refresh cancelled before it was answered, which can happen
  when the screen it was pulled on goes away, no longer leaves "Refresh failed:
  cancelled." under the data date. Nothing failed, so the line stays as it was.
- iPhone: with a search and a filter both on, the count under "N filters on"
  says "Top 50 matches" only when search held more matches back; exactly 50
  matches now reads "50 matches".
- iPhone: a character whose only listed actor has no name in LezWatch.TV's
  data no longer shows a bare "Played by" line on the character screen; the
  line is left out, as on Android. 17 characters on the 2026-11-14 snapshot.
- iPhone: the "Showing the first 50 of …" note above a long Search result list
  is drawn in the app's high-contrast gray instead of the system gray (about
  3.4:1 on white, under WCAG AA), and its total has a thousands separator.
- iPhone: while the catalog loads, Favorites shows the same labeled
  "Loading catalog" spinner as Search, which VoiceOver can name, and if the
  catalog cannot load it says so, as Search does, instead of spinning.

## [1.0.1] - 2026-11-13

The first update to Queer Frame for iPhone: version 1.0.1, build 2. It
changes the app's look and what it says about deaths and trigger warnings,
and adds two rows to About. The app still collects no data, and the price
and the store listing's promises are unchanged.

### Added

- About has a "Rate Queer Frame" row, under the version, that opens the
  App Store's review sheet for the app. It is the same for everyone and
  offers nothing in return. The app does not fetch the page; iOS opens the
  App Store app.
- About has an "Email support" row that opens a new message in the
  person's own mail app to the support page's address, with the app and
  version in the subject (DECISIONS 0039). The app sends nothing itself;
  with no mail app, the row opens the support page.
- Queer Frame may ask iOS for its rating prompt, at most once per version
  and 120 days apart, and only after a good moment: coming back from a
  show opened from Favorites, or a third launch with a favorite saved.
  Never on the first launch. iOS decides whether the prompt appears. This
  is the app's first use of StoreKit, for that prompt alone; there is
  still no in-app purchase (DECISIONS 0017, accepted).

### Changed

- The app and its Up Next widget use queerframe.app's aubergine in place of
  blue for links, buttons and the selected tab (#6A2C9C in light, #D9B8FF
  in dark), and the closed Reveal button has a coral edge (DECISIONS 0040).
  Every text use still clears 4.5:1 in both schemes, and labels on a filled
  button are dark in dark mode.
- The show screen labels the trigger warning as LezWatch.TV's
  trigger-warning level, quotes what LezWatch.TV says the level means, and
  says "Not rated" when there is none, instead of a bare "High" under
  "Trigger warnings".

### Fixed

- The app counts a death on a show only when it falls in that show
  (DECISIONS 0030 and 0032), as the show pages do. The L Word: Generation
  Q's reveal no longer counts Dana Fairbanks, whose recorded death is in
  The L Word; it says the death is not recorded in this show and that one
  death is not counted. The show summary and the "no recorded deaths"
  filter use the same rule. On the 2026-11-05 snapshot this changes 21 of
  2,289 shows.
- The app counts a death only when LezWatch.TV also lists the character
  as dead (DECISIONS 0053), as the show pages do. A character with a
  recorded death date whom LezWatch.TV lists as alive now reads "Not
  recorded" and says why, and the show's reveal does not count them. On
  the 2026-11-09 snapshot, 29 of 683 recorded death dates are not counted
  and 23 shows no longer show a counted death.
- "Happiness then Tragedy" and "None!" tropes, which can give away a
  death, are kept behind the reveal with the other death-revealing tropes
  (#112).

## [1.0.0] - 2026-10-02

The first App Store release of Queer Frame for iPhone: version 1.0.0,
build 1, USD 4.99 up front in the United States, with no in-app purchase
and no subscription.

Queer Frame is a guide to TV shows with queer characters, built on
LezWatch.TV's records and TVmaze's episode schedules and crediting both.
Search and filter shows by where to watch, tropes and trigger warnings;
open a show or a character to see the details, the next episode and a
link to the LezWatch.TV page. Whether a character dies, and whether any
queer characters die in a show, stays closed until you tap to reveal it,
and tropes that give a death away are kept behind the reveal too.
Favorites stay on your iPhone and can be backed up to a file without an
account. Optional new-episode reminders and an "Up Next" home-screen
widget are made on the device. The app works offline from the data it
ships with, says how old its data is, and checks for newer data with one
request. It collects no data: no analytics, no tracking, no accounts.
LezWatch.TV and TVmaze do not endorse the app.

The detailed list below covers the app and the nightly pipeline that
publishes its data.

### Added

- A nightly pipeline mirrors LezWatch.TV (shows, characters, deaths, tropes,
  where-to-watch links) and TVmaze (episode schedules) into one attributed,
  schema-validated snapshot file, published at a single static URL, with a
  coverage report of what each source did and did not provide (#1).
- The iOS app: search and browse with filters, show and character screens,
  "does she die?" behind a tap-to-reveal, favorites kept only on the device,
  and a data-as-of footer. It works offline from the bundled snapshot and
  refreshes with one HTTPS request (#2).
- A placeholder app icon (#3, #5).
- A pinned copy of the portfolio standards (v2.0.0) in `docs/standards/` (#7).
- "Do any queer characters die?" on every show, behind the same closed-by-default
  reveal as the character answer. It is never "nobody dies", and it shows both
  numbers where LezWatch.TV's own tally disagrees with its character records (#15).
- A privacy policy page and an in-app link to it; iPad orientations; the
  export-compliance declaration (#17).
- Every show and character screen links to its LezWatch.TV page. A show's
  next episode and the Favorites list credit TVmaze with a link and its
  CC BY-SA 4.0 license. About states that neither source endorses the app.
  The snapshot's Pages index shows the license and every source credit with
  links.
- The app says how old its data is ("Data as of … (5 hours ago)"). Once the
  data is more than 48 hours old, or its age cannot be known because it is
  dated later than the device's clock, Search and Favorites open with a
  plain warning that it is out of date (#25).
- Favorites can be backed up without an account: the … menu on Favorites
  exports a JSON file through the share sheet and imports one you pick.
  Import checks the file and skips shows or characters that are not in the
  data, saying how many (#25).
- A staleness alarm for the published snapshot: `freshness.yml` checks it
  every 6 hours and opens an `incident` issue when it is more than 30 hours
  old, past the 48-hour SLA, unreadable, or the last nightly run failed
  (#25).
- A short first-run screen, skippable at once, on how spoilers stay closed,
  what "Not recorded" means, where the data comes from (LezWatch.TV and
  TVmaze, neither endorsing the app) and what the app does not collect.
  About opens it again.
- A Share button on every show, which hands its LezWatch.TV page (with any
  query or fragment removed) to the system share sheet.
- Pull to refresh on Favorites and About, as on Search, and light haptics
  when a star is toggled or a reveal is opened.
- Search filters for where to watch (particular sites), tropes and trigger
  warnings, on one filter screen that counts the shows they leave. Tropes
  that give away a death are never offered as a filter.
- Optional reminders on the day a favorite show has a new episode listed,
  set on the device with no server, carrying no episode title and nothing
  about any character. They are off until a person turns them on from
  Favorites, and only then, after an explanation, does the app ask for
  notification permission; it never asks at launch. A reminder comes at the
  air time only when TVmaze records one; otherwise it comes at 10 a.m. on the
  listed date and says the date is the network's and no air time is listed
  (#56).
- An "Up Next" home-screen widget (small and medium) with the next episode
  of each favorite show, soonest first. It reads a file the app writes on the
  device, makes no network request, never shows death data or episode
  titles, always shows the data's date, and says "Out of date" past 48 hours.
- The support page lists a contact address.
- The path to the App Store: `make appstore` checks the app's submission
  settings on every change, a release workflow verifies a signed version
  tag by archiving the app unsigned and reading it back, and
  `docs/app-store/OWNER-STEPS.md` lists the steps only the owner can take.

### Changed

- VoiceOver reads a show's years, seasons and networks as one stop, in words
  ("1995 to 2001") rather than punctuation, and each show's and character's
  name is a heading. With Reduce Motion on, the app's own animations are
  dropped. The accessibility audit now covers Search, its results, the
  character screen, Favorites and About at the largest text size too.
- Search no longer needs punctuation or word order: "greys anatomy" finds
  Grey’s Anatomy and "xena warrior" finds Xena: Warrior Princess (both found
  nothing before). Results are worked out off the main thread, and an empty
  result says whether the filters caused it, with a button to clear them.
- A show's worth-it explanation is collapsed behind "Why? (may contain
  spoilers)", because 61 of them name a death outright.
- The app ships the real published snapshot, checksum-verified, instead of the
  test fixture, and loads it off the main thread (#10).
- Trope tags that give away a death ("Dead Queers", "Bury Your Queers") no
  longer appear above the reveal (#15).
- The App Store checklist now requires swapping the test fixture for the real
  snapshot before any archive (#4).
- The app, its code and its docs use American English throughout: the tab and
  its buttons say "Favorites", the About and credit links say "License", and
  the loading message says "catalog". Saved favorites, existing backup files
  and the published snapshot are unaffected: the stored key
  (`favourites.v1`), the backup file's format tag, JSON key and file name, and
  the snapshot's `licence` field names keep their original spelling.
- The app looks for new data when you come back to it after a few days, not
  only when it opens or you pull down: once its data is more than 3 days old,
  and at most once every 6 hours, in the background, with the same single
  request as before and no alert if it fails. And when the app ships newer
  data than an older downloaded copy, it now shows the newer one. The
  out-of-date banner, About, the privacy policy and the support page say so.

### Fixed

- Where-to-watch buttons read "Watch on Netflix" or "Watch on amazon.com"
  instead of a bare "www.amazon.com", which Xcode's accessibility audit
  reported as not human-readable. A service name is
  used only when one of the show's own networks is the site's name;
  otherwise the button names the site.
- A show no longer displays another show's schedule. Where two LezWatch.TV
  shows lead to the same TVmaze show, the app cannot know which one TVmaze
  means, so both now say "Schedule unknown for this show." instead of showing
  the same premiere date and next episode. In the snapshot of 2026-09-19 this
  was four shows: Amar en Tiempos Revueltos and Amar es para Siempre, and A
  Very Peculiar Practice and A Very Polish Practice. The snapshot's coverage
  report counts these shows (`misses.shared_tvmaze_id`) and lists them by
  TVmaze id (`shared_tvmaze_ids`), and the build log names each pair (#52).
- The nightly LezWatch mirror no longer loses new shows and characters. It
  looks back a full day from its cursor (LezWatch compares that cursor with the
  site's local time, so a record edited within a few hours after it was skipped
  for good), fetches by id any record LezWatch lists that the mirror lacks, and
  removes a record only once LezWatch confirms it is no longer published. A run
  that still cannot make the mirror match LezWatch's list fails and names the
  ids, and the last good snapshot stays. The three shows and ten characters the
  published snapshot lacked are fetched by id on the next run. The manual run of
  the snapshot workflow can now start a full mirror (#50).
- The nightly build now enforces the completeness gate the pipeline README
  promised: it refuses to publish when the mirror holds fewer than 99% of the
  shows or characters LezWatch reports, or when either count fell by more than
  2% against the snapshot it would replace (a maintainer can pass
  `allow_shrink` to a manual run for a deliberate removal). A malformed, empty,
  renamed-key or truncated id list now stops the fetch and removes nothing,
  where it used to read as "these records were deleted". In each case the last
  good snapshot stays published (#51).
- VoiceOver now reads a show's network in search results, which it had been
  skipping (#6).
- Text and accent colors meet 4.5:1 contrast. Empty states and show rows no
  longer clip or truncate at large Dynamic Type sizes. VoiceOver moves to an
  answer when it is revealed. A next-episode date that has passed says so
  instead of posing as upcoming (#15).
- Show and character descriptions no longer contain HTML tags or entities;
  a season count LezWatch never filled in reads "not recorded" instead of
  "0 seasons" (#8).
- The saved copy of LezWatch.TV's robots.txt, kept as license evidence,
  matches the bytes as fetched again, and CI checks every saved terms page
  against its recorded checksum (#9).
- An unrecorded death now reads "Not recorded. …" on the character and show
  screens. It used to open with "No death is recorded", and a VoiceOver user
  who moved on after the first word heard "No". Section headings on About,
  and text scrolling toward the tab bar, now meet 4.5:1 contrast, and the
  About rows scale with Dynamic Type (#22, #28).
