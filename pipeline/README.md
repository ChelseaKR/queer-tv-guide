# pipeline

Mirrors LezWatch.TV and TVmaze into `snapshot.v1.json` (contract:
`../schema/`), with other titles and some season counts from a weekly Wikidata
read (DECISIONS 0055). Python 3.12, `uv`. There are no users here: nothing in
this directory ever sees a person, and the only network calls are to these
sources.

```
cd pipeline
uv sync --all-groups
uv run qtv terms-check                      # 1 request: the LezWatch ToS still grants reuse
uv run qtv fetch --cache .cache             # incremental mirror (full on first run)
uv run qtv wikidata --cache .cache          # at most weekly; never fails the run
uv run qtv build --cache .cache --out out   # normalize, validate, digest, coverage report
#   add --previous <snapshot> to refuse a snapshot that shrank; --allow-shrink to override
uv run qtv validate out/snapshot.v1.json
uv run pytest
```

`make verify` checks that `uv.lock` matches `pyproject.toml`, then runs ruff
(lint and format), `mypy --strict`, the offline test suite with its 85% branch
coverage floor (the end-to-end tests build a snapshot from fixtures), and a
wheel build. The root `make verify` runs it as `make pipeline`.

## Crawl budget (declared before the first mirror)

| | LezWatch.TV | TVmaze |
|---|---|---|
| Published limit | 100 requests / IP / 10 min | ≥ 20 calls / 10 s / IP |
| robots.txt | `Crawl-delay: 10` (`User-agent: *`) | none on `api.tvmaze.com` (404) |
| Pace | 1 request / 10 s, one connection | 1 request / s, one connection |
| On 429 | wait the 10-minute window, retry (max 3) | back off 5 s, doubling, retry (max 5) |
| On 5xx / network error | retry twice with backoff, then one more try 15 minutes later, once a run (DECISIONS 0054), then **fail the run** | retry twice, then keep that show's cached values and go on; fail the run only past 5% of the shows asked about (at least 2 allowed) |
| Retry-After | waited out on 429 and 5xx; over 15 minutes, stop rather than retry sooner (a LezWatch failure then fails the run) | same; over 15 minutes, handled as a failed show |
| User-Agent | `queer-tv-guide-pipeline/<version> (+https://github.com/ChelseaKR/queer-tv-guide)` | same |
| Full mirror | ~120 requests, ~20 min, ~10 MB | ~2,000 requests, ~35 min, ~4 MB |
| Nightly incremental | ~20 requests | ~670 requests (measured 2026-09-19, run 35434596786) |

Every run prints requests and bytes per host and writes them into
`sources.*` in the snapshot.

What is fetched, and only this:

- LezWatch: `wp/v2/show` and `wp/v2/character` with `_fields` trimmed to the
  data fields; the twelve `lez_*` taxonomies; `lwtv/v1/export/raw/actors/`
  (names only); `lwtv/v1/export/list/{shows,characters}/` (ids, to detect
  deletions); `/tos/` (the license gate). No images, no posts, no comments.
- TVmaze: `/shows/{id}?embed[]=nextepisode&embed[]=previousepisode` per joined
  show; `/lookup/shows?imdb=` as a fallback join; `/updates/shows` to decide
  what to refresh; `/shows/{id}/episodes?specials=1` per joined show with a
  recorded death, to place each death in a season and episode (DECISIONS 0041;
  about 400 requests on a full run, the running shows with a death on a
  nightly one). Only each episode's season, number, air date and type are
  kept. No images, no summaries, no cast.

## Wikidata (DECISIONS 0055)

Other titles and unknown season counts. It is not part of `qtv fetch`, which is
unchanged, and it makes no request to LezWatch.TV or TVmaze.

| | Wikidata, through QLever |
|---|---|
| Host | `qlever.dev/api/wikidata`. Never `query.wikidata.org/sparql` or `www.wikidata.org/w/api.php`, which Wikimedia's robots.txt disallows |
| robots.txt and terms | `qlever.dev/robots.txt` is a 404; no terms or rate limit found on its pages (`docs/terms-snapshots/2026-11-08/`) |
| Pace | 1 request / 10 s, one connection |
| On 429 | wait 60 s, then 120 s, then give up for the night; Retry-After is waited out up to 120 s, and asked for more, it stops |
| On 5xx / network error | one retry after 15 s, then give up for the night. No later retry |
| User-Agent | the same honest one as above |
| Reads | 3 queries, about 2 MB, about 25 seconds, at most once a week. The other nights make no request |

`qtv wikidata` always exits 0. It writes `cache/wikidata/items.json` in one step,
and only after all three queries worked and the read holds at least 90 % of the
items last known, so an outage, a 429 or a short answer leaves the file byte for
byte. The file travels in `mirror-cache.tar.gz` with the rest of the mirror.
`qtv build` reads it, or `data/wikidata_items.json` (committed, read 2026-11-08)
when the cache has none, and contacts nothing. With neither, every value is
absent and the build goes on. To refresh the committed copy, run `qtv wikidata
--cache <dir> --force`, copy the file over and read the diff.

A value is used only when the item's LezWatch.TV id (P7107) names this show and
the show's TVmaze id (P8600) or IMDb id (P345) leads to that same item and no
other. `alternate_names` takes the English label and aliases and, for a show in
one language other than English, its title in that language, after the rules in
`wikidata.py` and the names read by hand and rejected in
`data/wikidata_title_rejects.json`. `seasons` is filled only when LezWatch.TV has
no count and TVmaze has none or the same one; a different TVmaze count leaves it
null. `show.wikidata` records the item, the ids that matched, the read date and
each name's source. `coverage.wikidata` counts what was taken and what was
rejected, by reason. No death field is read from Wikidata, ever.

## Incremental fetch and the cursor

`cache/lezwatch/cursor.json` holds the newest `modified_gmt` seen per post
type. The next run asks `modified_after=<cursor minus 24 h>` (`CURSOR_OVERLAP`
in `lezwatch.py`). The overlap is not just tidy: LezWatch compares
`modified_after` with the site's local time (four hours behind GMT in
September), so the bare cursor skips a record edited within that offset after
it. Refetching a record is harmless because records are keyed by id. The stored
cursor itself is never padded and never moves backward. A cursor that does not
parse means a full fetch.

The cursor is a hint about what changed; `export/list/{shows,characters}/` is
the authority on what exists, and every run reconciles the cache against it
(`lezwatch.reconcile`):

- an id the list has and the cache lacks is fetched by id (`wp/v2/<type>?include=`,
  a hundred ids a request), whatever the cursor says, so a record the cache
  lost or never received is healed on the next run;
- an id the cache has and the list lacks is removed only after the site confirms
  it is no longer published (the same `include` request with `status=publish`
  comes back without it). A record the site still publishes stays: the list
  can lag by a moment;
- if a listed id is still not in the cache after that, the run fails and names
  the ids, and nothing is published.

The list is checked before any of this (gate 2 below), so a list that is empty,
shaped differently or cut short can never read as "everything was deleted".
When the cache already agrees with the list, reconciling costs no requests. A
`--full` run ignores the cursor; the workflow's manual `full` input starts one.

TVmaze is refreshed for a show (`tvmaze._needs_refresh`) when it has never been
fetched or its last attempt found no TVmaze show, when its cached status is
anything but `Ended`, `Canceled` or `To Be Determined`, or when its TVmaze id is
in `/updates/shows?since=week`, the shows TVmaze changed in the last seven days.
The run does not compare `updated` stamps. A `--full` run refreshes every show
and does not ask `/updates/shows`. Two limits follow (#57): an ended show whose
TVmaze record changed during a gap of more than seven days between successful
runs is not refreshed until it changes again, and an `/updates/shows` answer
that is not a JSON object is read as "nothing changed". The tests in
`tests/test_tvmaze_refresh.py` pin this rule.

The cache directory is the mirror. In CI it is restored from and saved to the
rolling release as `mirror-cache.tar.gz`, so a nightly run is incremental and a
lost cache costs one full mirror, nothing else.

## Build gates (any one fails the run; nothing is published)

1. The LezWatch ToS still contains the sentence "You are welcome to use,
   reuse, and extend the data here for no fees." (`terms.py`).
2. Every source fetch completed: no request ended in an unrecovered error, and
   each `export/list/{shows,characters}/` answer is a non-empty list of records
   with numeric `uid`s that holds at least 99 % of the collection's
   `X-WP-Total` (`lezwatch.validate_id_list`). An empty, renamed-key, truncated
   or non-list answer stops the fetch, removes nothing from the mirror and
   leaves the last saved list in place.
3. Mirror completeness (`build._check_completeness`): cached shows and
   characters ≥ 99 % of the source's `X-WP-Total` as recorded in `run.json`
   (`COMPLETENESS_FLOOR_PERCENT`, `lezwatch.py`), and ≥ 1 of each. The failure
   prints both numbers. A total the source did not report fails the gate: an
   unchecked mirror is not published. Because the fetch reconciles the cache
   with the id list, the expected result is equality; the 1 % is room for
   records published between two requests, not for a gap.
4. The snapshot validates against `schema/snapshot.v1.json` (which forbids
   `died: false`).
5. Referential integrity: every `show_id` a character or show references
   exists in the snapshot.
6. No shrink (`build._check_no_shrink`): shows and characters have not fallen
   by more than 2 % (`MAX_SHRINK_PERCENT`, `build.py`) against the snapshot this
   build replaces, given as `qtv build --previous <file>`. The workflow passes
   the copy on the rolling release and, when there is none, prints a warning and
   skips this gate. `--allow-shrink` (the workflow's `allow_shrink` input)
   publishes a deliberate removal, and the build log says it was overridden.

The join rate to TVmaze is reported, not gated: it is a property of the sources.
Measured on the first full mirror (2026-09-13): 1,800/2,272 shows joined
(79.2%); misses were 37 with no join key at all and 435 where LezWatch's
stored/manual TVmaze id or IMDb id did not resolve on TVmaze (`not_found`) --
LezWatch's own docs describe hand-fixing exactly this class of mismatch via a
"TVmaze Names" override, which this pipeline does not yet search by show name
as a fourth fallback; that is the natural next improvement to the join rate.

The join is checked, not trusted. A TVmaze show that more than one LezWatch show
resolves to is the schedule of at most one of them, and the build cannot tell
which, so every one of those shows gets `schedule_known: false` rather than a
schedule that may be another show's (`build._attach_schedules`). They are
counted as `misses.shared_tvmaze_id`, listed by TVmaze id in
`coverage.tvmaze.shared_tvmaze_ids`, and printed one line per TVmaze id in the
build log (`tvmaze 26865 claimed by lwtv:show:1992, lwtv:show:1995; schedule
unknown for each`). The snapshot published 2026-09-19 had two such TVmaze shows
and four LezWatch shows (#52). The fix belongs at the source (a manual TVmaze id
or `lezshows_tvmaze_ignore` on LezWatch); once only one show claims the TVmaze
show, its schedule comes back on the next build.

## Publishing

`.github/workflows/snapshot.yml` runs nightly and on dispatch. It restores the
mirror, fetches incrementally, builds, and then:

1. uploads `snapshot.v1.json`, `snapshot.v1.json.sha256`, `coverage.json` and
   `mirror-cache.tar.gz` to the rolling release **`snapshot-latest`**
   (`gh release upload --clobber`), and
2. deploys `snapshot.v1.json`, its `.sha256`, the home page `index.html`
   (what Queer Frame is, with links into the show pages) and `data/index.html`
   (the file's license, credits and build counts; DECISIONS 0026) to
   **GitHub Pages**, together with the
   per-show web pages, `sitemap.xml` and `robots.txt` on
   https://queerframe.app (DECISIONS 0020). That step is an extra: if the
   pages cannot be built it prints a `::notice::` and the snapshot still
   publishes.

Two Pages sites (DECISIONS 0062). With the `DOMAIN_SITE_REPO` repository
variable set, the workflow also pushes that same website to the `gh-pages`
branch of the repository the variable names, which serves it on
https://queerframe.app. Once the domain is seen to serve the run's website
from there, this repository's Pages site becomes a small one
(`qtv_pipeline/github_io.py`): `snapshot.v1.json` and its `.sha256` byte for
byte, the privacy, support and terms pages, and for every other page a
pointer to the same page on the domain. It has no custom domain, so
the app's data request stays on one host. With the variable unset, the
workflow publishes one site, as before.

| Name | Kind | What it is |
|---|---|---|
| `DOMAIN_SITE_REPO` | variable | The website's repository, `owner/name`. Unset: nothing is pushed. |
| `DOMAIN_SITE_DEPLOY_KEY` | secret | The private half of a deploy key with write access to that repository only. |
| `DOMAIN_SITE_LIVE` | variable | `true` once that repository's Pages settings hold the domain. The push also keeps a `CNAME` file it finds on the branch, so the domain survives if this is forgotten. |

Why both. Pages gives the app one plain static URL with an ETag, chosen while
the repository was private (a release asset on a private repository needs a
token to download), and publishing the file openly is also what CC BY-SA's
ShareAlike asks for (`docs/LICENSES-AND-ATTRIBUTION.md`). The
release keeps the cache and gives the app lane `gh release download` during
development. A rolling tag rather than dated tags because the app needs one
URL that never changes and dated releases would pile up 365 a year; the
deployment history on the Pages environment is the audit trail.

The one URL:

```
https://chelseakr.github.io/queer-tv-guide/snapshot.v1.json
```

## Absence discipline

- Character with no recorded death: `died: null`, `death_known: false`. Never
  `false`; the schema rejects it.
- Show with no watch link: `watch_links: []`. Never a guessed link.
- TVmaze not joined, or joined to a TVmaze show another LezWatch show also
  joined to: `schedule_known: false` and every schedule field null.
  Joined with nothing scheduled: `schedule_known: true`, `next_episode: null`.
- Rating 0 in LezWatch means unrated and becomes `null`.
- Season count 0 in LezWatch means never filled in and becomes `null`.
- Prose fields (`summary`, `notes.plot`, `notes.queer_episodes`,
  `ratings.worth_it_details`) are HTML stripped to plain text: tags dropped,
  entities decoded, list items as `- ` lines. An inline `<img>` has no text,
  so no image URL reaches the snapshot.
- A failed fetch is a failed run. The previous snapshot stays current.

## Layout

```
src/qtv_pipeline/
  http.py       paced client: one connection, min interval per host, UA, counters, backoff
  terms.py      the LezWatch ToS gate
  lezwatch.py   mirror LezWatch into the cache (incremental, cursor, deletions)
  tvmaze.py     join and mirror TVmaze into the cache
  wikidata.py   the weekly Wikidata read, and the rule for which values are used
  normalize.py  cache records -> snapshot records (all the absence rules)
  build.py      assemble, digest, validate, write
  coverage.py   two numbers everywhere, printed on every build
  cli.py        qtv
tests/          offline, httpx.MockTransport; negative controls assert the sabotage landed
```
