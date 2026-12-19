"""The genre pages, /genres/ (genre_pages.py).

Off by default, so the published site does not change until the owner turns
them on. Held, they are built with ``noindex,follow`` and left out of the
sitemap; open, they are listed and untagged, and ``index_problems`` refuses
any disagreement. They never name a character, never change with a death
record, and never print an absent year. Every negative control asserts that
its sabotage changed the files before it asserts that the check caught it.
"""

from __future__ import annotations

import copy
import html
import json
import re
from pathlib import Path

import pytest

from qtv_pipeline import genre_pages, show_pages
from qtv_pipeline.app_store import app_store_link
from tests import htmlprobe

REPO = Path(__file__).resolve().parents[2]
FIXTURE = REPO / "ios" / "GuideCore" / "Tests" / "Fixtures" / "snapshot.fixture.json"
BASE = "https://example.test"
HUB = "genres/index.html"
PAGE = "genres/example/index.html"
REAL_GENRES = genre_pages.GENRES  # before the autouse fixture swaps it


@pytest.fixture
def doc() -> dict:
    """The fixture, with Harbor Lights filed under Period Drama as well as
    Drama, so Period Drama holds two shows that list characters (Harbor
    Lights and The Cartographers)."""
    snapshot = json.loads(FIXTURE.read_text(encoding="utf-8"))
    for s in snapshot["shows"]:
        if s["slug"] == "harbor-lights":
            s["genres"].append({"slug": "period-drama", "name": "Period Drama"})
    return snapshot


@pytest.fixture(autouse=True)
def fixture_genres(monkeypatch):
    """Period Drama (two shows, see ``doc``) gets a page at a floor of two;
    Comedy, with one show at most, stays under it."""
    monkeypatch.setattr(
        genre_pages,
        "GENRES",
        (
            ("period-drama", "example", "Queer example shows"),
            ("comedy", "another", "Queer other shows"),
        ),
    )
    monkeypatch.setattr(genre_pages, "MIN_SHOWS", 2)


def _files(doc: dict, **kw) -> dict[str, str]:
    return show_pages.render_site(doc, base_url=BASE, **kw)


def _visible(text: str) -> str:
    page = htmlprobe.parse(text)
    return " ".join([*page.outside, *page.inside, page.title, page.description, *page.ld_json])


def _lines(text: str) -> list[str]:
    """The text of each list item, tags dropped."""
    return [
        re.sub(r"<[^>]+>", "", html.unescape(item))
        for item in re.findall(r"<li>(.*?)</li>", text, flags=re.S)
    ]


def _robots(text: str) -> list[str]:
    probe = show_pages._HeadProbe()
    probe.feed(text)
    return probe.robots


def _locs(files: dict[str, str]) -> list[str]:
    return show_pages._sitemap_locs(files["sitemap.xml"])


# --- the switch ---------------------------------------------------------------


def test_off_by_default_builds_links_and_lists_nothing(doc):
    assert genre_pages.MODE == "off"
    files = _files(doc)
    assert not [p for p in files if p.startswith("genres/")]
    assert "/genres/" not in files["shows/index.html"]
    assert not [u for u in _locs(files) if "/genres/" in u]


def test_off_is_the_same_bytes_as_no_argument(doc):
    assert _files(doc, genres="off") == _files(doc)


def test_an_unknown_mode_is_refused(doc):
    with pytest.raises(genre_pages.GenrePagesError):
        _files(doc, genres="on")


def test_held_pages_are_built_linked_tagged_and_not_listed(doc):
    files = _files(doc, genres="held")
    assert {HUB, PAGE} <= set(files)
    assert "genres/another/index.html" not in files  # one show is under the floor
    assert f"{BASE}/genres/" in htmlprobe.parse(files["shows/index.html"]).hrefs()
    for path in (HUB, PAGE):
        assert _robots(files[path]) == [show_pages.ROBOTS_HOLD]
    assert not [u for u in _locs(files) if "/genres/" in u]


def test_open_pages_are_listed_and_untagged(doc):
    files = _files(doc, genres="open")
    assert [u for u in _locs(files) if "/genres/" in u] == [
        f"{BASE}/genres/",
        f"{BASE}/genres/example/",
    ]
    for path in (HUB, PAGE):
        assert _robots(files[path]) == []


def test_no_genre_over_the_floor_builds_no_hub_and_no_link(doc, monkeypatch):
    monkeypatch.setattr(genre_pages, "MIN_SHOWS", 3)
    files = _files(doc, genres="open")
    assert not [p for p in files if p.startswith("genres/")]
    assert "/genres/" not in files["shows/index.html"]


# --- the sitemap and robots check ---------------------------------------------


@pytest.mark.parametrize(
    ("mode", "sabotage"),
    [
        # A held page that lost its robots tag.
        ("held", lambda f: f.update({PAGE: f[PAGE].replace('content="noindex,follow"', "")})),
        # An open page that gained one.
        (
            "open",
            lambda f: f.update(
                {
                    PAGE: f[PAGE].replace(
                        "<title>", '<meta name="robots" content="noindex">\n<title>'
                    )
                }
            ),
        ),
        # A sitemap that lists a genre page this build does not have.
        (
            "open",
            lambda f: f.update(
                {
                    "sitemap.xml": f["sitemap.xml"].replace(
                        "</urlset>", f"<url><loc>{BASE}/genres/gone/</loc></url></urlset>"
                    )
                }
            ),
        ),
    ],
)
def test_negative_control_index_problems_catches_a_disagreement(doc, mode, sabotage):
    files = _files(doc, genres=mode)
    assert show_pages.index_problems(files, base_url=BASE) == []
    sabotaged = dict(files)
    sabotage(sabotaged)
    assert sabotaged != files  # the sabotage landed
    assert show_pages.index_problems(sabotaged, base_url=BASE)


# --- what a page says ---------------------------------------------------------


def test_lines_are_a_to_z_with_years_and_counts(doc):
    text = _files(doc, genres="open")[PAGE]
    seen = _visible(text)
    assert seen.index("The Cartographers") < seen.index("Harbor Lights")  # "The" is dropped
    assert "Harbor Lights, 2021 to present. LezWatch.TV lists 2 queer characters." in _lines(text)
    assert "it files under Period Drama" in seen
    assert "<h1>Queer example shows</h1>" in text
    hrefs = htmlprobe.parse(text).hrefs()
    assert f"{BASE}/shows/harbor-lights/" in hrefs


def test_a_show_without_a_page_links_to_lezwatch(doc):
    built = {s["id"]: f"{BASE}/shows/{s['slug']}/" for s in show_pages.select_shows(doc)}
    harbor = next(s for s in doc["shows"] if s["slug"] == "harbor-lights")
    del built[harbor["id"]]
    genre = genre_pages.plan_genres(doc, built)[0]
    entry = next(e for e in genre.entries if e.title == "Harbor Lights")
    assert entry.url == harbor["source_url"]
    assert not entry.own_page


def test_a_missing_year_shortens_the_line(doc):
    for s in doc["shows"]:
        if s["slug"] == "harbor-lights":
            s["years"].update({"start": None, "end": None, "on_air": "unknown"})
            s["schedule"]["premiered"] = None
    text = _files(doc, genres="open")[PAGE]
    seen = _visible(text)
    assert "Harbor Lights. LezWatch.TV lists 2 queer characters." in _lines(text)
    assert show_pages.NOT_RECORDED not in seen
    assert show_pages.UNKNOWN not in seen


def test_no_character_name_or_answer_element(doc):
    files = _files(doc, genres="open")
    for path in (HUB, PAGE):
        seen = _visible(files[path])
        for c in doc["characters"]:
            assert c["name"] not in seen
        assert not htmlprobe.parse(files[path]).named("details")


def test_negative_control_a_planted_character_is_seen(doc):
    text = _files(doc, genres="open")[PAGE]
    name = doc["characters"][0]["name"]
    sabotaged = text.replace("<h2 id=", f"<p>{name}</p><h2 id=", 1)
    assert sabotaged != text
    assert name in _visible(sabotaged)


def test_swapping_every_death_record_changes_no_byte(doc):
    swapped = copy.deepcopy(doc)
    for c in swapped["characters"]:
        dead = c["death"]["died"] is True
        c["death"] = (
            {"died": None, "death_known": False, "dates": [], "years": []}
            if dead
            else {
                "died": True,
                "death_known": True,
                "dates": [{"date": "2026-01-01", "year": 2026, "raw": "20260101"}],
                "years": [2026],
            }
        )
    for s in swapped["shows"]:
        s["counts"]["deaths"] = 9 - s["counts"]["deaths"]
    show = "shows/harbor-lights/index.html"
    before, after = _files(doc, genres="open"), _files(swapped, genres="open")
    assert after[show] != before[show]  # control: the swap is real
    for path in (HUB, PAGE):
        assert after[path] == before[path]


def test_the_app_link_carries_the_genre_campaign_when_live(doc):
    files = _files(doc, genres="open", app_store_live=True)
    link = app_store_link("genre")
    for path in (HUB, PAGE):
        assert link in htmlprobe.parse(files[path]).hrefs()
    assert app_store_link("shows") not in htmlprobe.parse(files[PAGE]).hrefs()


def test_the_hub_lists_each_genre_with_its_count(doc):
    seen = _visible(_files(doc, genres="open")[HUB])
    assert "Period Drama (2 shows)" in seen
    assert "Comedy" not in seen


def test_urls_are_hub_first(doc):
    files = genre_pages.render_genres(doc, base_url=BASE, built={}, mode="open")
    assert genre_pages.urls(files, BASE) == [f"{BASE}/genres/", f"{BASE}/genres/example/"]


def test_the_real_genre_list_uses_distinct_slugs_and_search_headings():
    slugs = [slug for _, slug, _ in REAL_GENRES]
    assert len(slugs) == len(set(slugs))
    assert len({lw for lw, _, _ in REAL_GENRES}) == len(REAL_GENRES)
    assert all(show_pages.SLUG.fullmatch(s) for s in slugs)
    assert all(heading.startswith("Queer ") for _, _, heading in REAL_GENRES)


def test_the_real_genre_list_leaves_out_the_catch_alls_and_adult_and_childrens():
    lezwatch = {lw for lw, _, _ in REAL_GENRES}
    assert not lezwatch & {"drama", "comedy", "adult", "children"}


def test_titles_and_descriptions_fit_for_every_real_heading():
    entries = [genre_pages.Entry("A show", "https://example.test/", True, None, 1)] * 250
    for _, slug, heading in REAL_GENRES:
        genre = genre_pages.Genre("Some Genre Name", slug, heading, entries)
        title = genre_pages.genre_title(genre)
        assert len(title) <= show_pages.TITLE_MAX
        assert title.startswith(heading)
        assert len(genre_pages.genre_description(genre)) <= show_pages.DESCRIPTION_MAX
