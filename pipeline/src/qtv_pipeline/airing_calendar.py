"""The airing-now page's dates as a calendar file: ``/airing/queer-tv.ics``
(DECISIONS 0077, proposed).

Someone who subscribes once gets each season premiere and new episode on
``/airing/`` as an all-day event in their own calendar app, which fetches
the file again from time to time. It is built by ``show_pages.render_site``
from the same plan as the page (``airing_page.plan_airing``), so the two
never disagree: the same shows, the same window, the same on-air rule. The
snapshot holds only each show's next episode, so a show has at most one
event; the next one appears after the nightly build that follows it.

The switch, ``MODE``:

- ``"off"`` (the default): no file, and the airing page is byte for byte
  what it was before this module.
- ``"held"``: the file is published at its address, and nothing links to
  it. The owner can subscribe on a phone and look before anyone else can
  find it. The airing page is unchanged.
- ``"open"``: the airing page also gets a short section with a subscribe
  link (``webcal://``) and the plain https address.

What an event says: the show's title and "season S premiere" or "new
episode" (with season and episode numbers when TVmaze gives both), the
network, how many queer characters LezWatch.TV lists, a link to the show's
page here (or to LezWatch.TV when no page is built), and the credits. It
never names an episode (one can give a death away, "Dead Air"), a character
or a trope, and says nothing about deaths: a test swaps every death record
and asserts not a byte changes. TVmaze is credited with a link to the
show's TVmaze page (never an episode page, whose address carries the
episode name) and the CC BY-SA 4.0 license, which the file carries as a
whole, like the snapshot.

Soaps and telenovelas are left out: they air most weekdays, so one "next
episode" event says little. A build with no TVmaze schedules says so in the
calendar's description and has no event, never an empty calendar that
reads as "nothing airs".

The file is plain text (RFC 5545): CRLF line ends, lines folded at 75
octets, text values escaped. DTSTAMP is the snapshot's own time, so a
rebuild of the same snapshot gives the same bytes. Each UID is the show and
the date, so a calendar app updates an event rather than adding a copy.
Nothing in it runs or loads anything; the calendar app's fetch is the same
kind of request as opening a page of the site.
"""

from __future__ import annotations

import datetime as dt
from typing import Any
from urllib.parse import urlsplit

from qtv_pipeline import airing_page
from qtv_pipeline.airing_page import Airing, Plan
from qtv_pipeline.show_pages import SITE_NAME, ShowPagesError

MODE = "off"
MODES = ("off", "held", "open")
CALENDAR_PATH = "airing/queer-tv.ics"
CALENDAR_NAME = f"Queer TV premieres and new episodes ({SITE_NAME})"
# How often a calendar app is asked to fetch the file again. Apple's
# Calendar and Outlook read these; Google Calendar keeps its own schedule.
REFRESH = "PT12H"
_FOLD = 75  # octets per line, CRLF not counted (RFC 5545 section 3.1)


def check_mode(mode: str) -> str:
    if mode not in MODES:
        raise ShowPagesError(f"airing calendar: unknown mode {mode!r}, expected one of {MODES}")
    return mode


def calendar_url(base_url: str) -> str:
    return f"{base_url}/{CALENDAR_PATH}"


def escape(text: str) -> str:
    """A TEXT value (RFC 5545 section 3.3.11)."""
    return (
        text.replace("\\", "\\\\")
        .replace(";", "\\;")
        .replace(",", "\\,")
        .replace("\r\n", "\\n")
        .replace("\n", "\\n")
    )


def fold(line: str) -> list[str]:
    """``line`` split into pieces of at most 75 octets, each piece after the
    first starting with one space, never inside a UTF-8 character."""
    pieces: list[str] = []
    current, size, limit = "", 0, _FOLD
    for char in line:
        width = len(char.encode("utf-8"))
        if size + width > limit:
            pieces.append(current)
            current, size, limit = " ", 1, _FOLD
        current += char
        size += width
    pieces.append(current)
    return pieces


def _stamp(generated_at: str) -> str:
    """The snapshot's time as a UTC DATE-TIME, ``20261219T093454Z``."""
    when = dt.datetime.fromisoformat(generated_at.replace("Z", "+00:00"))
    return when.astimezone(dt.UTC).strftime("%Y%m%dT%H%M%SZ")


def summary(a: Airing) -> str:
    if a.kind == "premiere":
        return f"{a.title}: season {a.season} premiere"
    if a.season and a.number:
        return f"{a.title}: new episode (season {a.season}, episode {a.number})"
    return f"{a.title}: new episode"


def description(a: Airing, licence_url: str) -> str:
    lines = []
    when = "Season premiere" if a.kind == "premiere" else "New episode"
    lines.append(
        f"{when}, {a.when}, as TVmaze lists it" + (f", on {a.network}." if a.network else ".")
    )
    lines.append("The date is the first broadcast in the show's home country and can change.")
    if a.listed:
        count = "one queer character" if a.listed == 1 else f"{a.listed} queer characters"
        lines.append(f"LezWatch.TV lists {count}.")
    if a.own_page:
        lines.append(f"Does anyone die? The show page keeps that closed until you open it: {a.url}")
    else:
        lines.append(f"On LezWatch.TV: {a.url}")
    credit = f"Date from TVmaze ({a.tvmaze_url})" if a.tvmaze_url else "Date from TVmaze"
    lines.append(f"{credit}, CC BY-SA 4.0 ({licence_url}). Show and count from LezWatch.TV.")
    return "\n".join(lines)


def calendar_description(plan: Plan, base_url: str, licence_url: str) -> str:
    text = (
        "Season premieres and the next new episode of TV shows with queer women, "
        "non-binary and trans characters, from the list at "
        f"{base_url}/airing/. Rebuilt every night. No episode names, no characters, "
        "nothing about who dies. Soaps and telenovelas are left out. "
        f"Dates from TVmaze (https://www.tvmaze.com/), CC BY-SA 4.0 ({licence_url}); "
        "shows and character counts from LezWatch.TV (https://lezwatchtv.com/)."
    )
    if not plan.schedules_known:
        text += (
            " This build of the data has no TVmaze schedules, so it has no dates tonight. "
            "That does not mean no show is coming back."
        )
    return text


def _event(a: Airing, *, host: str, stamp: str, licence_url: str) -> list[str]:
    day = dt.date.fromisoformat(a.airdate)
    uid = f"{a.show_id.replace(':', '-')}-{a.airdate}@{host}"
    return [
        "BEGIN:VEVENT",
        f"UID:{uid}",
        f"DTSTAMP:{stamp}",
        f"DTSTART;VALUE=DATE:{day.strftime('%Y%m%d')}",
        f"DTEND;VALUE=DATE:{(day + dt.timedelta(days=1)).strftime('%Y%m%d')}",
        f"SUMMARY:{escape(summary(a))}",
        f"DESCRIPTION:{escape(description(a, licence_url))}",
        f"URL:{a.url}",
        "TRANSP:TRANSPARENT",
        "END:VEVENT",
    ]


def render_calendar(doc: dict[str, Any], plan: Plan, *, base_url: str) -> str:
    """The file's text, from the airing page's ``plan``."""
    licence_url = doc["licence"]["snapshot"]["url"]
    host = urlsplit(base_url).hostname or "localhost"
    stamp = _stamp(doc["generated_at"])
    lines = [
        "BEGIN:VCALENDAR",
        "VERSION:2.0",
        f"PRODID:-//{SITE_NAME}//Airing now//EN",
        "CALSCALE:GREGORIAN",
        "METHOD:PUBLISH",
        f"NAME:{escape(CALENDAR_NAME)}",
        f"X-WR-CALNAME:{escape(CALENDAR_NAME)}",
        f"DESCRIPTION:{escape(calendar_description(plan, base_url, licence_url))}",
        f"X-WR-CALDESC:{escape(calendar_description(plan, base_url, licence_url))}",
        f"URL:{base_url}/airing/",
        f"REFRESH-INTERVAL;VALUE=DURATION:{REFRESH}",
        f"X-PUBLISHED-TTL:{REFRESH}",
    ]
    for a in [*plan.premieres, *plan.episodes]:
        lines += _event(a, host=host, stamp=stamp, licence_url=licence_url)
    lines.append("END:VCALENDAR")
    return "".join(piece + "\r\n" for line in lines for piece in fold(line))


def build(
    doc: dict[str, Any], *, base_url: str, built: dict[str, str], mode: str
) -> tuple[str | None, str | None]:
    """The calendar file's text (None when ``mode`` is off) and the URL the
    airing page links to (None unless ``mode`` is open)."""
    if check_mode(mode) == "off":
        return None, None
    plan = airing_page.plan_airing(doc, built)
    text = render_calendar(doc, plan, base_url=base_url)
    return text, calendar_url(base_url) if mode == "open" else None
