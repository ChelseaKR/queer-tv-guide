"""The airing calendar file, /airing/queer-tv.ics (airing_calendar.py, DECISIONS 0077).

Off by default and then changes no byte of the site. Held publishes the file
and links nothing to it; open adds one section to the airing page. The file
lists exactly the airing page's premieres and new episodes, never a soap,
never an episode name, a character, her years or a trope, never changes
with a death record, and says so when the build has no schedules instead
of reading as "nothing airs". Every negative control asserts that its
sabotage landed before it asserts that the check caught it.
"""

from __future__ import annotations

import copy
import json
from pathlib import Path

import pytest

from qtv_pipeline import airing_calendar, airing_page, show_pages
from qtv_pipeline.airing_calendar import escape, fold
from tests import htmlprobe

REPO = Path(__file__).resolve().parents[2]
FIXTURE = REPO / "ios" / "GuideCore" / "Tests" / "Fixtures" / "snapshot.fixture.json"
BASE = "https://example.test"
ICS = airing_calendar.CALENDAR_PATH
EPISODE_NAME = "Dead Air"


@pytest.fixture
def doc() -> dict:
    d = json.loads(FIXTURE.read_text(encoding="utf-8"))
    nxt = _show(d, "harbor-lights")["schedule"]["next_episode"]
    nxt["name"] = EPISODE_NAME
    nxt["url"] = "https://www.tvmaze.com/episodes/1/harbor-lights-3x04-dead-air"
    return d


def _show(doc: dict, slug: str) -> dict:
    return next(s for s in doc["shows"] if s["slug"] == slug)


def _files(doc: dict, **kw) -> dict[str, str]:
    return show_pages.render_site(doc, base_url=BASE, **kw)


def _ics(doc: dict) -> str:
    return _files(doc, calendar="held")[ICS]


def _unfolded(text: str) -> list[str]:
    """The content lines, folds joined, CRLF dropped."""
    return text.replace("\r\n ", "").split("\r\n")[:-1]


def _events(text: str) -> list[dict[str, str]]:
    events: list[dict[str, str]] = []
    for line in _unfolded(text):
        if line == "BEGIN:VEVENT":
            events.append({})
        elif events and line != "END:VEVENT" and ":" in line:
            name, value = line.split(":", 1)
            events[-1].setdefault(name.split(";")[0], value)
    return events


def _readable(text: str) -> str:
    """Every value a calendar app shows, unescaped."""
    return (
        "\n".join(_unfolded(text))
        .replace("\\n", "\n")
        .replace("\\,", ",")
        .replace("\\;", ";")
        .replace("\\\\", "\\")
    )


# --- the switch ---------------------------------------------------------------


def test_the_switch_is_off_by_default_and_off_changes_no_byte(doc):
    assert airing_calendar.MODE == "off"
    default, off = _files(doc), _files(doc, calendar="off")
    assert default == off
    assert ICS not in default
    assert "queer-tv.ics" not in "".join(default.values())


def test_held_adds_only_the_file_and_links_nothing_to_it(doc):
    off, held = _files(doc), _files(doc, calendar="held")
    assert set(held) - set(off) == {ICS}
    assert {k: held[k] for k in off} == off
    assert "queer-tv.ics" not in "".join(v for k, v in held.items() if k != ICS)
    assert ICS not in held["sitemap.xml"]


def test_open_adds_one_section_to_the_airing_page_and_nothing_else(doc):
    off, opened = _files(doc), _files(doc, calendar="open")
    assert set(opened) - set(off) == {ICS}
    changed = [k for k in off if opened[k] != off[k]]
    assert changed == ["airing/index.html"]
    page = htmlprobe.parse(opened["airing/index.html"])
    assert "webcal://example.test/airing/queer-tv.ics" in page.hrefs()
    assert f"{BASE}/airing/queer-tv.ics" in page.hrefs()
    assert htmlprobe.foreign_links(page, BASE) == []
    # The section is the only difference: drop it and the page is the old one.
    start = opened["airing/index.html"].index('\n<h2 id="calendar">')
    end = opened["airing/index.html"].index('\n<h2 id="reminders">')
    assert (
        opened["airing/index.html"][:start] + opened["airing/index.html"][end:]
        == (off["airing/index.html"])
    )


def test_without_the_airing_page_there_is_no_calendar(doc):
    files = _files(doc, airing=False, calendar="open")
    assert ICS not in files
    assert "airing/index.html" not in files


def test_an_unknown_mode_is_refused(doc):
    with pytest.raises(show_pages.ShowPagesError, match="unknown mode"):
        _files(doc, calendar="on")


def test_the_build_still_passes_the_sitemap_and_robots_check(doc):
    files = _files(doc, calendar="open")
    assert show_pages.index_problems(files, base_url=BASE) == []


# --- the file's form (RFC 5545) ----------------------------------------------


def test_the_file_is_well_formed(doc):
    text = _ics(doc)
    assert text.startswith("BEGIN:VCALENDAR\r\nVERSION:2.0\r\n")
    assert text.endswith("END:VCALENDAR\r\n")
    assert "\n" not in text.replace("\r\n", "")
    for raw in text.split("\r\n")[:-1]:
        assert len(raw.encode("utf-8")) <= 75, raw
    lines = _unfolded(text)
    assert lines.count("BEGIN:VEVENT") == lines.count("END:VEVENT") == 1
    (event,) = _events(text)
    for key in ("UID", "DTSTAMP", "DTSTART", "DTEND", "SUMMARY", "DESCRIPTION", "URL"):
        assert event[key], key
    assert "DTSTART;VALUE=DATE:20260920" in lines
    assert "DTEND;VALUE=DATE:20260921" in lines
    assert event["DTSTAMP"] == "20260913T200000Z"  # the snapshot's own time
    assert (
        event["UID"]
        == f"{_show(doc, 'harbor-lights')['id'].replace(':', '-')}-2026-09-20@example.test"
    )
    assert "TRANSP:TRANSPARENT" in lines


def test_two_builds_are_byte_identical(doc):
    assert _ics(doc) == _ics(copy.deepcopy(doc))


def test_fold_never_splits_a_character_and_escape_covers_the_specials():
    line = "SUMMARY:" + "é" * 60
    pieces = fold(line)
    assert "".join(p.removeprefix(" ") if i else p for i, p in enumerate(pieces)) == line
    assert all(len(p.encode("utf-8")) <= 75 for p in pieces)
    assert all(p.startswith(" ") for p in pieces[1:])
    assert escape("a,b;c\\d\ne") == "a\\,b\\;c\\\\d\\ne"


# --- what it lists --------------------------------------------------------------


def test_it_lists_exactly_the_airing_pages_premieres_and_new_episodes(doc):
    plan = airing_page.plan_airing(
        doc, {s["id"]: f"{BASE}/shows/{s['slug']}/" for s in show_pages.select_shows(doc)}
    )
    events = _events(_ics(doc))
    assert [e["URL"] for e in events] == [a.url for a in [*plan.premieres, *plan.episodes]]
    (event,) = events
    assert event["SUMMARY"] == "Harbor Lights: new episode (season 3\\, episode 4)"
    assert event["URL"] == f"{BASE}/shows/harbor-lights/"
    readable = _readable(_ics(doc))
    assert "LezWatch.TV lists 2 queer characters." in readable
    assert "on Example Network." in readable


def test_a_season_premiere_is_named_as_one(doc):
    _show(doc, "harbor-lights")["schedule"]["next_episode"].update({"season": 4, "number": 1})
    (event,) = _events(_ics(doc))
    assert event["SUMMARY"] == "Harbor Lights: season 4 premiere"


def test_soaps_are_left_out_and_the_calendar_says_so(doc):
    _show(doc, "harbor-lights")["genres"] = [{"slug": "soap-opera", "name": "Soap Opera"}]
    # Control: the airing page still lists the soap.
    assert "Soaps and telenovelas" in _files(doc)["airing/index.html"]
    text = _ics(doc)
    assert _events(text) == []
    assert "Soaps and telenovelas are left out." in _readable(text)


def test_a_show_lezwatch_marks_off_air_is_left_out(doc):
    _show(doc, "harbor-lights")["years"]["on_air"] = "no"
    assert _events(_ics(doc)) == []


def test_no_schedules_at_all_says_so_and_has_no_event(doc):
    for s in doc["shows"]:
        s["schedule"]["schedule_known"] = False
    text = _readable(_ics(doc))
    assert "BEGIN:VEVENT" not in text
    assert "has no TVmaze schedules, so it has no dates tonight" in text
    assert "That does not mean no show is coming back." in text


def test_a_known_schedule_does_not_carry_the_missing_schedules_sentence(doc):
    assert "no TVmaze schedules" not in _readable(_ics(doc))


def test_missing_numbers_and_network_shorten_the_event(doc):
    show = _show(doc, "harbor-lights")
    show["schedule"]["next_episode"].update({"season": None, "number": None})
    show["networks"] = []
    show["schedule"]["network"] = None
    show["schedule"]["web_channel"] = None
    (event,) = _events(_ics(doc))
    assert event["SUMMARY"] == "Harbor Lights: new episode"
    readable = _readable(_ics(doc))
    assert "as TVmaze lists it." in readable
    assert "None" not in readable


# --- credits ---------------------------------------------------------------------


def test_tvmaze_and_lezwatch_are_credited_with_the_licence(doc):
    readable = _readable(_ics(doc))
    licence = doc["licence"]["snapshot"]["url"]
    assert f"CC BY-SA 4.0 ({licence})" in readable
    assert "Date from TVmaze (https://www.tvmaze.com/shows/" in readable
    assert "LezWatch.TV (https://lezwatchtv.com/)" in readable


def test_negative_control_an_episode_page_is_never_the_tvmaze_link(doc):
    _show(doc, "harbor-lights")["schedule"]["tvmaze_url"] = _show(doc, "harbor-lights")["schedule"][
        "next_episode"
    ]["url"]
    readable = _readable(_ics(doc))
    assert "/episodes/" not in readable
    assert "Date from TVmaze, CC BY-SA 4.0" in readable


# --- spoilers --------------------------------------------------------------------


def spoiler_problems(text: str, doc: dict) -> list[str]:
    """Every episode name, character name, character's years and trope name
    of the snapshot that the calendar shows, and any episode page address."""
    seen = _readable(text)
    found: list[str] = []
    for show in doc["shows"]:
        for key in ("next_episode", "previous_episode"):
            episode = show["schedule"][key] or {}
            if episode.get("name") and episode["name"] in seen:
                found.append(f"episode name {episode['name']!r}")
            if episode.get("url") and episode["url"] in seen:
                found.append("an episode page")
        found += [f"trope {t['name']!r}" for t in show["tropes"] if t["name"] in seen]
    for c in doc["characters"]:
        if c["name"] in seen:
            found.append(f"character {c['name']!r}")
        for link in c["shows"]:
            years = sorted(link["years"])
            if years and f"{years[0]} to {years[-1]}" in seen:
                found.append(f"years of {c['name']!r}")
    return found


def test_the_calendar_shows_no_episode_name_character_years_or_trope(doc):
    text = _ics(doc)
    assert "Harbor Lights" in _readable(text)
    assert spoiler_problems(text, doc) == []


@pytest.mark.parametrize(
    "planted",
    [
        EPISODE_NAME,
        "Mara Quill",  # a character
        "2021 to 2026",  # her years
        "Slow Burn",  # a trope
        "https://www.tvmaze.com/episodes/1/harbor-lights-3x04-dead-air",
    ],
)
def test_negative_control_a_planted_spoiler_is_caught(doc, planted, monkeypatch):
    original = airing_calendar.summary
    monkeypatch.setattr(airing_calendar, "summary", lambda a: f"{original(a)} {planted}")
    text = _ics(doc)
    assert planted in _readable(text)  # the sabotage landed
    assert spoiler_problems(text, doc) != []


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
        s["counts"]["deaths_source_reported"] = 7
    page = "shows/harbor-lights/index.html"
    # Control: the swap is real, the show page's answer changes.
    assert _files(swapped)[page] != _files(doc)[page]
    assert _ics(swapped) == _ics(doc)
