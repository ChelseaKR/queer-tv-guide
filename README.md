# Queer Frame

(Repository and bundle id keep the working name `queer-tv-guide`; DECISIONS 0006.)

A no-account, no-telemetry iOS guide to queer TV: *does she die, is it worth
it, where to watch, when's the next episode.*

**Status:** Live on the App Store since November 2026 (iPhone, $0.99).
Website: queerframe.app.

The product's premise is that the App Store label **"Data Not Collected"** is
literally true: no accounts, no analytics, no third-party SDKs, favorites kept
on the device. That is a per-product choice, recorded as the analytics posture
"none" in `docs/DECISIONS.md` 0002. (The portfolio control it cites, DG-20 in
DATA-GOVERNANCE-STANDARD §4a, is in the pinned v3.0.1 copy in
`docs/standards/`.)

## Quickstart

```sh
# Every merge-blocking gate, run the way CI runs it.
# Needs uv, git and curl; the Swift lane needs macOS with Xcode.
make verify

# The Python pipeline alone: lint, types, the offline test suite, a wheel build.
make -C pipeline verify

# The app's logic package, then the app with its unit and UI tests in the simulator.
# (Both first fetch the published snapshot the app bundles, checksum-verified.)
make -C ios package-test
make -C ios test
```

Building a real snapshot contacts LezWatch.TV and TVmaze at the pace their
terms allow, and QLever for Wikidata at most once a week; see `pipeline/README.md` before running `qtv fetch`.

## Standards Conformance

Held to the portfolio standards pinned in `docs/standards/` (v3.0.1). Every
gap row names the open issue that tracks it. `docs/ROADMAP.md` carries the
per-control ledger, `docs/capabilities.md` what the project may claim, and
decisions live in `docs/DECISIONS.md` and `docs/adr/` (one number sequence,
`docs/adr/0000`).

| Standard | State |
|----------|-------|
| Responsible-Tech Framework | Applies — gap tracked in #24 (audits drafted in `docs/RESPONSIBLE-TECH-AUDITS.md`; owner sign-offs pending) |
| Code Quality | Applies — gap tracked in #20 |
| Security & Supply-Chain | Applies — gap tracked in #19 |
| CI/CD | Applies — gap tracked in #18 |
| Release & Versioning | Applies — gap tracked in #21 (release-producing: the App Store app, released as `v1.0.0` to `v1.0.2` through `ios-release.yml`, and the nightly snapshot) |
| Observability | Applies — gap tracked in #19 (pipeline: Tier C; the app emits no telemetry by design, DECISIONS 0002; the no-credentials-in-logs gate, OBS-11, is part of #19) |
| Performance | Applies — gap tracked in #36 (scoped conservatively by the portfolio registry; the only hosted route is a static data file and a one-page index, so an N/A is proposed there) |
| Accessibility | Applies — gap tracked in #22 (native app: automated audit, human VoiceOver walkthrough pending; HTML: Pages and privacy pages) |
| Internationalization | Applies — gap tracked in #23 (English-only today, by design) |
| AI Evaluation | N/A — no model, prompt or retrieval component; the product uses no LLM |
| Documentation | Applies — gap tracked in #26 |
| Quality & Metrics | Applies — `DEFINITION_OF_DONE.md`, the PR checklist, and the metrics ledger in `docs/ROADMAP.md` |
| AI Development Measurement | Applies — no per-repository gate; delivery and quality-debt metrics come from the portfolio's `delivery_metrics.py` and are never used as gates |
| Incident Response | Applies — `docs/incidents/` (process, postmortem template checked by `tests/test_incident_postmortems.py`); the `incident` and `sev1`–`sev4` labels exist (#27, closed) |
| Data Governance | Applies — gap tracked in #25 (L1 public data; actor sexuality and gender are never stored) |

The code is licensed under the [Elastic License 2.0](LICENSE). The published
snapshot dataset is licensed separately under CC BY-SA 4.0 (`CITATION.cff`,
`docs/LICENSES-AND-ATTRIBUTION.md`). The dated copies of third-party terms
pages in `docs/terms-snapshots/` belong to their publishers and are kept as
records.


## Shape

- `pipeline/` — Python. Mirrors LezWatch.TV (characters, shows, deaths,
  worth-it/quality, tropes, where-to-watch links) and TVmaze (episode schedule)
  into a versioned, attributed, offline-usable snapshot. Publishes it as a
  static artifact. Never touches a user.
- `schema/` — the snapshot contract the app consumes. Owned by the pipeline;
  versioned.
- `ios/` — SwiftUI. Reads the bundled snapshot; refreshes it with one plain GET
  of a static file; stores favorites locally; links out to watch, never plays.
- `android/` — Kotlin, Jetpack Compose and Material 3 (DECISIONS 0018). The
  same snapshot, the same one GET, and a port of GuideCore held to it by a
  shared parity file (`ios/GuideCore/Tests/Fixtures/parity.golden.json`).
  `make -C android verify` builds and tests it.
- `docs/` — decisions, licenses and attributions, the App Store kit
  (`docs/app-store/`) and the Google Play kit (`docs/play-store/`).

## Not yet cleared to ship

- **iPhone.** `v1.0.0` is tagged, and the release workflow verified it on
  2026-10-02 and left a draft GitHub Release, unpublished. The owner's
  steps from there (archive, upload, TestFlight, App Review) are 11 to 13
  of `docs/app-store/OWNER-STEPS.md`.
- **Android.** Not on Google Play. The Play listing, app signing and the
  Data safety form are the owner's (DECISIONS 0018): the steps, including
  the closed test a new personal Play account must run first, are
  `docs/play-store/OWNER-STEPS.md`, and `make playstore` checks the
  listing against the build.

Settled: the support page lists a contact (DECISIONS 0015, which resolves
the line 0010 left owed), and `make -C ios presubmit-check` passes. Data
use: the app ships on LezWatch.TV's published terms with full attribution
(DECISIONS 0013). The name is **Queer Frame** (DECISIONS 0006). Never
"Signal", which collides with Signal Messenger.
