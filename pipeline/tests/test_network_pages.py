"""The streaming-service pages, /networks/ (network_pages.py).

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

from qtv_pipeline import network_pages, show_pages
from qtv_pipeline.app_store import app_store_link
from tests import htmlprobe

REPO = Path(__file__).resolve().parents[2]
FIXTURE = REPO / "ios" / "GuideCore" / "Tests" / "Fixtures" / "snapshot.fixture.json"
BASE = "https://example.test"
HUB = "networks/index.html"
PAGE = "networks/example/index.html"
REAL_SERVICES = network_pages.SERVICES  # before the autouse fixture swaps it


@pytest.fixture
def doc() -> dict:
    return json.loads(FIXTURE.read_text(encoding="utf-8"))


@pytest.fixture(autouse=True)
def fixture_services(monkeypatch):
    """The fixture's one network with two shows that list characters
    (Harbor Lights and The Cartographers) gets a page; a second one with a
    single show stays under the floor."""
    monkeypatch.setattr(
        network_pages,
        "SERVICES",
        (
            ("example-network", "example", "Example Network"),
            ("another-example", "another", "Another Example"),
        ),
    )
    monkeypatch.setattr(network_pages, "MIN_SHOWS", 2)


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
    assert network_pages.MODE == "off"
    files = _files(doc)
    assert not [p for p in files if p.startswith("networks/")]
    assert "/networks/" not in files["shows/index.html"]
    assert not [u for u in _locs(files) if "/networks/" in u]


def test_off_is_the_same_bytes_as_no_argument(doc):
    assert _files(doc, networks="off") == _files(doc)


def test_an_unknown_mode_is_refused(doc):
    with pytest.raises(network_pages.NetworkPagesError):
        _files(doc, networks="on")


def test_held_pages_are_built_linked_tagged_and_not_listed(doc):
    files = _files(doc, networks="held")
    assert {HUB, PAGE} <= set(files)
    assert "networks/another/index.html" not in files  # one show is under the floor
    assert f"{BASE}/networks/" in htmlprobe.parse(files["shows/index.html"]).hrefs()
    for path in (HUB, PAGE):
        assert _robots(files[path]) == [show_pages.ROBOTS_HOLD]
    assert not [u for u in _locs(files) if "/networks/" in u]


def test_open_pages_are_listed_and_untagged(doc):
    files = _files(doc, networks="open")
    assert [u for u in _locs(files) if "/networks/" in u] == [
        f"{BASE}/networks/",
        f"{BASE}/networks/example/",
    ]
    for path in (HUB, PAGE):
        assert _robots(files[path]) == []


def test_no_service_over_the_floor_builds_no_hub_and_no_link(doc, monkeypatch):
    monkeypatch.setattr(network_pages, "MIN_SHOWS", 3)
    files = _files(doc, networks="open")
    assert not [p for p in files if p.startswith("networks/")]
    assert "/networks/" not in files["shows/index.html"]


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
        # A sitemap that lists a service page this build does not have.
        (
            "open",
            lambda f: f.update(
                {
                    "sitemap.xml": f["sitemap.xml"].replace(
                        "</urlset>", f"<url><loc>{BASE}/networks/gone/</loc></url></urlset>"
                    )
                }
            ),
        ),
    ],
)
def test_negative_control_index_problems_catches_a_disagreement(doc, mode, sabotage):
    files = _files(doc, networks=mode)
    assert show_pages.index_problems(files, base_url=BASE) == []
    sabotaged = dict(files)
    sabotage(sabotaged)
    assert sabotaged != files  # the sabotage landed
    assert show_pages.index_problems(sabotaged, base_url=BASE)


# --- what a page says ---------------------------------------------------------


def test_lines_are_a_to_z_with_years_and_counts(doc):
    text = _files(doc, networks="open")[PAGE]
    seen = _visible(text)
    assert seen.index("The Cartographers") < seen.index("Harbor Lights")  # "The" is dropped
    assert "Harbor Lights, 2021 to present. LezWatch.TV lists 2 queer characters." in _lines(text)
    assert "first aired on Example Network" in seen
    assert "streaming on" not in seen.lower()
    hrefs = htmlprobe.parse(text).hrefs()
    assert f"{BASE}/shows/harbor-lights/" in hrefs


def test_a_show_without_a_page_links_to_lezwatch(doc):
    built = {s["id"]: f"{BASE}/shows/{s['slug']}/" for s in show_pages.select_shows(doc)}
    harbor = next(s for s in doc["shows"] if s["slug"] == "harbor-lights")
    del built[harbor["id"]]
    service = network_pages.plan_networks(doc, built)[0]
    entry = next(e for e in service.entries if e.title == "Harbor Lights")
    assert entry.url == harbor["source_url"]
    assert not entry.own_page


def test_a_missing_year_shortens_the_line(doc):
    for s in doc["shows"]:
        if s["slug"] == "harbor-lights":
            s["years"].update({"start": None, "end": None, "on_air": "unknown"})
            s["schedule"]["premiered"] = None
    text = _files(doc, networks="open")[PAGE]
    seen = _visible(text)
    assert "Harbor Lights. LezWatch.TV lists 2 queer characters." in _lines(text)
    assert show_pages.NOT_RECORDED not in seen
    assert show_pages.UNKNOWN not in seen


def test_no_character_name_or_answer_element(doc):
    files = _files(doc, networks="open")
    for path in (HUB, PAGE):
        seen = _visible(files[path])
        for c in doc["characters"]:
            assert c["name"] not in seen
        assert not htmlprobe.parse(files[path]).named("details")


def test_negative_control_a_planted_character_is_seen(doc):
    text = _files(doc, networks="open")[PAGE]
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
    before, after = _files(doc, networks="open"), _files(swapped, networks="open")
    assert after[show] != before[show]  # control: the swap is real
    for path in (HUB, PAGE):
        assert after[path] == before[path]


def test_the_app_link_carries_the_network_campaign_when_live(doc):
    files = _files(doc, networks="open", app_store_live=True)
    link = app_store_link("network")
    for path in (HUB, PAGE):
        assert link in htmlprobe.parse(files[path]).hrefs()
    assert app_store_link("shows") not in htmlprobe.parse(files[PAGE]).hrefs()


def test_the_hub_lists_each_service_with_its_count(doc):
    seen = _visible(_files(doc, networks="open")[HUB])
    assert "Example Network (2 shows)" in seen
    assert "Another Example" not in seen


def test_urls_are_hub_first(doc):
    files = network_pages.render_networks(doc, base_url=BASE, built={}, mode="open")
    assert network_pages.urls(files, BASE) == [f"{BASE}/networks/", f"{BASE}/networks/example/"]


def test_the_real_service_list_uses_distinct_slugs():
    slugs = [slug for _, slug, _ in REAL_SERVICES]
    assert len(slugs) == len(set(slugs))
    assert all(show_pages.SLUG.fullmatch(s) for s in slugs)
