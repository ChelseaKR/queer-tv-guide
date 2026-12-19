"""Queer TV by genre: ``/genres/`` and ``/genres/<genre>/``.

Off by default (``MODE = "off"``): the site is byte for byte what it was. The
owner turns it on, and decides whether it is open to search, with one
constant here or ``--genre-pages`` on the command line:

- ``"off"``: nothing is built, linked or listed.
- ``"held"``: the pages are built and the shows index links to them, but
  every one carries ``noindex,follow`` and the sitemap leaves them out, the
  same hold 0028 puts on show pages. For a preview, or a quiet first deploy.
- ``"open"``: the sitemap lists them and they carry no robots tag.

``show_pages.index_problems`` refuses a build in which the sitemap and the
robots tags of these pages disagree with each other.

What a genre page lists. Every show in the snapshot that LezWatch.TV files
under that genre and that has at least one character LezWatch.TV lists, A to
Z. Only the genres in ``GENRES`` get a page, and only when they have at least
``MIN_SHOWS`` such shows: genres people pair with "queer" or "lesbian" when
they search ("lesbian sci-fi shows", "queer horror series"), not Drama or
Comedy, which hold most of the snapshot and answer no search. Adult and
Children's are left out on purpose. The pages are built from the snapshot
alone: no request to LezWatch.TV, TVmaze or any other host.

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
# (LezWatch.TV genre slug, this site's URL slug, the page's heading). The
# heading is the phrase a search would use, with "Queer" in front; the hub
# and the opening sentence use LezWatch.TV's own genre name from the snapshot.
GENRES: tuple[tuple[str, str, str], ...] = (
    ("sci-fi", "sci-fi", "Queer sci-fi TV shows"),
    ("fantasy", "fantasy", "Queer fantasy TV shows"),
    ("horror", "horror", "Queer horror TV shows"),
    ("supernatural", "supernatural", "Queer supernatural TV shows"),
    ("anime", "anime", "Queer anime series"),
    ("animation", "animated", "Queer animated shows"),
    ("period", "period-drama", "Queer period dramas"),
    ("superhero", "superhero", "Queer superhero shows"),
    ("teen", "teen", "Queer teen TV shows"),
    ("romance", "romance", "Queer romance TV shows"),
    ("crime", "crime", "Queer crime TV shows"),
    ("medical", "medical", "Queer medical dramas"),
)
HUB_PATH = "genres/index.html"


class GenrePagesError(ValueError):
    """A mode this module does not know."""


def check_mode(mode: str) -> str:
    if mode not in MODES:
        raise GenrePagesError(f"genre pages mode must be one of {MODES}, got {mode!r}")
    return mode


@dataclass(frozen=True)
class Entry:
    title: str
    url: str
    own_page: bool
    years: str | None
    listed: int


@dataclass(frozen=True)
class Genre:
    name: str  # LezWatch.TV's own name for the genre
    slug: str
    heading: str
    entries: list[Entry]

    @property
    def path(self) -> str:
        return f"genres/{self.slug}/index.html"


def plan_genres(doc: dict[str, Any], built: dict[str, str]) -> list[Genre]:
    """The genres with at least ``MIN_SHOWS`` shows, in ``GENRES`` order.
    ``built`` maps a show id to the URL of its page on this site."""
    listed = _listed_characters(doc)
    first = first_character_years(doc)
    out: list[Genre] = []
    for lezwatch_slug, slug, heading in GENRES:
        shows = [
            s
            for s in doc["shows"]
            if listed.get(s["id"], 0) > 0 and any(g["slug"] == lezwatch_slug for g in s["genres"])
        ]
        if len(shows) < MIN_SHOWS:
            continue
        name = next(
            g["name"] for g in shows[0]["genres"] if g["slug"] == lezwatch_slug and g.get("name")
        )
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
        out.append(Genre(name, slug, heading, entries))
    return out


def genre_title(genre: Genre) -> str:
    n = len(genre.entries)
    return fit(
        [
            f"{genre.heading}: {n} with LGBTQ characters",
            f"{genre.heading}: {n} shows",
            genre.heading,
        ],
        TITLE_MAX,
    )


def genre_description(genre: Genre) -> str:
    n = len(genre.entries)
    return fit(
        [
            f"{n} {genre.name} shows with queer women, non-binary or trans characters, "
            "A to Z. Check who dies before you start. No spoilers.",
            f"{n} {genre.name} shows with queer characters, A to Z. No spoilers.",
        ],
        DESCRIPTION_MAX,
    )


def _robots(mode: str) -> str | None:
    return ROBOTS_HOLD if mode == "held" else None


def _render_genre(
    doc: dict[str, Any], genre: Genre, *, base_url: str, app_store_live: bool, mode: str
) -> str:
    canonical = f"{base_url}/genres/{genre.slug}/"
    crumbs = [
        (SITE_NAME, f"{base_url}/"),
        ("Genres", f"{base_url}/genres/"),
        (genre.name, canonical),
    ]
    listing = {
        "@type": "ItemList",
        "itemListElement": [
            {
                "@type": "ListItem",
                "position": i,
                "item": {"@type": "TVSeries", "name": e.title, "url": e.url},
            }
            for i, e in enumerate(genre.entries, start=1)
        ],
    }
    return _ENV.get_template("genre.html.j2").render(
        **_common(doc, base_url, app_store_live, campaign="genre"),
        title=genre_title(genre),
        description=genre_description(genre),
        canonical=canonical,
        crumbs=crumbs,
        breadcrumb=_structured(_breadcrumb(crumbs), listing),
        robots=_robots(mode),
        genre=genre,
        built=sum(e.own_page for e in genre.entries),
    )


def _render_hub(
    doc: dict[str, Any],
    genres: list[Genre],
    *,
    base_url: str,
    app_store_live: bool,
    mode: str,
) -> str:
    canonical = f"{base_url}/genres/"
    crumbs = [(SITE_NAME, f"{base_url}/"), ("Genres", canonical)]
    genres = sorted(genres, key=lambda g: (-len(g.entries), g.name))
    names = ", ".join(g.name for g in genres[:4])
    return _ENV.get_template("genres.html.j2").render(
        **_common(doc, base_url, app_store_live, campaign="genre"),
        title=fit(["Queer TV by genre, spoiler-free", "Queer TV by genre"], TITLE_MAX),
        description=fit(
            [
                f"Queer TV shows by genre: {names} and more. Check who dies before you "
                "start. No spoilers.",
                "Queer TV shows by genre. No spoilers.",
            ],
            DESCRIPTION_MAX,
        ),
        canonical=canonical,
        crumbs=crumbs,
        breadcrumb=_structured(_breadcrumb(crumbs)),
        robots=_robots(mode),
        genres=genres,
    )


def render_genres(
    doc: dict[str, Any],
    *,
    base_url: str,
    built: dict[str, str],
    app_store_live: bool = False,
    mode: str = MODE,
) -> dict[str, str]:
    """``{relative path: text}`` for the hub and each genre page; empty when
    ``mode`` is "off" or no genre has ``MIN_SHOWS`` shows."""
    if check_mode(mode) == "off":
        return {}
    genres = plan_genres(doc, built)
    if not genres:
        return {}
    files = {
        HUB_PATH: _render_hub(
            doc, genres, base_url=base_url, app_store_live=app_store_live, mode=mode
        )
    }
    for g in genres:
        files[g.path] = _render_genre(
            doc, g, base_url=base_url, app_store_live=app_store_live, mode=mode
        )
    return files


def urls(files: dict[str, str], base_url: str) -> list[str]:
    """The canonical URLs of the genre pages in ``files``, hub first."""
    return [
        f"{base_url}/{path.removesuffix('index.html')}"
        for path in sorted(files, key=lambda p: (p != HUB_PATH, p))
        if path.startswith("genres/") and path.endswith("index.html")
    ]
