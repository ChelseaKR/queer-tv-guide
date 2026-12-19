"""Queer TV by streaming service: ``/networks/`` and ``/networks/<service>/``.

Off by default (``MODE = "off"``): the site is byte for byte what it was. The
owner turns it on, and decides whether it is open to search, with one
constant here or ``--network-pages`` on the command line:

- ``"off"``: nothing is built, linked or listed.
- ``"held"``: the pages are built and the shows index links to them, but
  every one carries ``noindex,follow`` and the sitemap leaves them out, the
  same hold 0028 puts on show pages. For a preview, or a quiet first deploy.
- ``"open"``: the sitemap lists them and they carry no robots tag.

``show_pages.index_problems`` refuses a build in which the sitemap and the
robots tags of these pages disagree with each other.

What a service page lists. Every show in the snapshot that LezWatch.TV
records as having first aired on that service (its "station") and that has
at least one character LezWatch.TV lists, A to Z. A service gets a page only
when it has at least ``MIN_SHOWS`` such shows. The pages are built from the
snapshot alone: no request to LezWatch.TV, TVmaze or any other host.

The station is where a show first aired, not where it streams today, so the
pages say "first aired on" and never "streaming on" or "watch on". Nothing
here comes from LezWatch.TV's volunteer watch links, whose freshness is not
measured.

A line says the title (linked to its show page when one is built, otherwise
to LezWatch.TV), the show's years when known, and how many queer characters
LezWatch.TV lists. It never names a character, a trope or an episode, never
counts deaths, and the order is A to Z, so no death record can change a
byte; a test swaps every death record to prove it. A missing years record
shortens the line; it is never printed as a placeholder.
"""

from __future__ import annotations

from dataclasses import dataclass
from typing import Any

from qtv_pipeline.show_pages import (
    _ENV,
    DESCRIPTION_MAX,
    ROBOTS_HOLD,
    SITE_NAME,
    TITLE_MAX,
    _breadcrumb,
    _common,
    _listed_characters,
    _opening_years,
    _structured,
    first_character_years,
    fit,
    shown_years,
    sort_title,
)

MODES = ("off", "held", "open")
MODE = "off"
MIN_SHOWS = 10
# (LezWatch.TV station slug, this site's URL slug, the name the page uses).
# Streaming services only: the searches this serves are "queer shows on
# <service>". Broadcast and cable networks can follow if these earn clicks.
SERVICES: tuple[tuple[str, str, str], ...] = (
    ("netflix", "netflix", "Netflix"),
    ("prime-video", "prime-video", "Prime Video"),
    ("hulu", "hulu", "Hulu"),
    ("hbo-max", "hbo-max", "HBO Max"),
    ("peacock", "peacock", "Peacock"),
    ("apple-tv", "apple-tv", "Apple TV+"),
    ("disney-plus", "disney-plus", "Disney+"),
    ("paramount", "paramount-plus", "Paramount+"),
)
HUB_PATH = "networks/index.html"


class NetworkPagesError(ValueError):
    """A mode this module does not know."""


def check_mode(mode: str) -> str:
    if mode not in MODES:
        raise NetworkPagesError(f"network pages mode must be one of {MODES}, got {mode!r}")
    return mode


@dataclass(frozen=True)
class Entry:
    title: str
    url: str
    own_page: bool
    years: str | None
    listed: int


@dataclass(frozen=True)
class Service:
    name: str
    slug: str
    entries: list[Entry]

    @property
    def path(self) -> str:
        return f"networks/{self.slug}/index.html"


def plan_networks(doc: dict[str, Any], built: dict[str, str]) -> list[Service]:
    """The services with at least ``MIN_SHOWS`` shows, in ``SERVICES`` order.
    ``built`` maps a show id to the URL of its page on this site."""
    listed = _listed_characters(doc)
    first = first_character_years(doc)
    out: list[Service] = []
    for station, slug, name in SERVICES:
        shows = [
            s
            for s in doc["shows"]
            if listed.get(s["id"], 0) > 0 and any(n["slug"] == station for n in s["networks"])
        ]
        if len(shows) < MIN_SHOWS:
            continue
        shows.sort(key=lambda s: (sort_title(s["title"]), s["lwtv_id"]))
        entries = [
            Entry(
                title=s["title"],
                url=built.get(s["id"], s["source_url"]),
                own_page=s["id"] in built,
                years=_opening_years(shown_years(s, first.get(s["id"]))[0]),
                listed=listed[s["id"]],
            )
            for s in shows
        ]
        out.append(Service(name, slug, entries))
    return out


def service_title(service: Service) -> str:
    n = len(service.entries)
    return fit(
        [
            f"Queer TV on {service.name}: {n} shows with LGBTQ characters",
            f"Queer TV on {service.name}: {n} shows",
            f"Queer TV on {service.name}",
        ],
        TITLE_MAX,
    )


def service_description(service: Service) -> str:
    n = len(service.entries)
    return fit(
        [
            f"{n} TV shows that first aired on {service.name} with queer women, non-binary "
            "or trans characters, A to Z. Check who dies before you start. No spoilers.",
            f"{n} TV shows that first aired on {service.name} with queer characters, A to Z. "
            "No spoilers.",
        ],
        DESCRIPTION_MAX,
    )


def _robots(mode: str) -> str | None:
    return ROBOTS_HOLD if mode == "held" else None


def _render_service(
    doc: dict[str, Any], service: Service, *, base_url: str, app_store_live: bool, mode: str
) -> str:
    canonical = f"{base_url}/networks/{service.slug}/"
    crumbs = [
        (SITE_NAME, f"{base_url}/"),
        ("Streaming services", f"{base_url}/networks/"),
        (service.name, canonical),
    ]
    listing = {
        "@type": "ItemList",
        "itemListElement": [
            {
                "@type": "ListItem",
                "position": i,
                "item": {"@type": "TVSeries", "name": e.title, "url": e.url},
            }
            for i, e in enumerate(service.entries, start=1)
        ],
    }
    return _ENV.get_template("network.html.j2").render(
        **_common(doc, base_url, app_store_live, campaign="network"),
        title=service_title(service),
        description=service_description(service),
        canonical=canonical,
        crumbs=crumbs,
        breadcrumb=_structured(_breadcrumb(crumbs), listing),
        robots=_robots(mode),
        service=service,
        built=sum(e.own_page for e in service.entries),
    )


def _render_hub(
    doc: dict[str, Any],
    services: list[Service],
    *,
    base_url: str,
    app_store_live: bool,
    mode: str,
) -> str:
    canonical = f"{base_url}/networks/"
    crumbs = [(SITE_NAME, f"{base_url}/"), ("Streaming services", canonical)]
    services = sorted(services, key=lambda s: (-len(s.entries), s.name))
    names = ", ".join(s.name for s in services[:4])
    return _ENV.get_template("networks.html.j2").render(
        **_common(doc, base_url, app_store_live, campaign="network"),
        title=fit(
            ["Queer TV by streaming service, spoiler-free", "Queer TV by streaming service"],
            TITLE_MAX,
        ),
        description=fit(
            [
                f"Queer TV shows by the streaming service they first aired on: {names} and "
                "more. Check who dies before you start. No spoilers.",
                "Queer TV shows by the streaming service they first aired on. No spoilers.",
            ],
            DESCRIPTION_MAX,
        ),
        canonical=canonical,
        crumbs=crumbs,
        breadcrumb=_structured(_breadcrumb(crumbs)),
        robots=_robots(mode),
        services=services,
    )


def render_networks(
    doc: dict[str, Any],
    *,
    base_url: str,
    built: dict[str, str],
    app_store_live: bool = False,
    mode: str = MODE,
) -> dict[str, str]:
    """``{relative path: text}`` for the hub and each service page; empty
    when ``mode`` is "off" or no service has ``MIN_SHOWS`` shows."""
    if check_mode(mode) == "off":
        return {}
    services = plan_networks(doc, built)
    if not services:
        return {}
    files = {
        HUB_PATH: _render_hub(
            doc, services, base_url=base_url, app_store_live=app_store_live, mode=mode
        )
    }
    for s in services:
        files[s.path] = _render_service(
            doc, s, base_url=base_url, app_store_live=app_store_live, mode=mode
        )
    return files


def urls(files: dict[str, str], base_url: str) -> list[str]:
    """The canonical URLs of the network pages in ``files``, hub first."""
    return [
        f"{base_url}/{path.removesuffix('index.html')}"
        for path in sorted(files, key=lambda p: (p != HUB_PATH, p))
        if path.startswith("networks/") and path.endswith("index.html")
    ]
