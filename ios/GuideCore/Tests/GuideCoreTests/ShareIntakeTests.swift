import XCTest
@testable import GuideCore

/// Sharing to the app: which show a shared link or line of text is about.
/// Links are built by `link(_:)` so this file holds no address of another
/// host (`SourceTreeGuardTests` reads test sources too).
final class ShareIntakeTests: XCTestCase {
    private func link(_ rest: String, scheme: String = "https") -> URL {
        URL(string: "\(scheme)://\(rest)")!
    }

    /// The fixture, with what the cases below need added in memory: a
    /// Netflix link on Night Shift Radio, a second show sharing an IMDb id,
    /// and two shows told apart only by a bracketed ending.
    private func snapshot() throws -> Snapshot {
        let scheme = "https"
        let data = try JSONEdit.edit(try Repo.fixtureData()) { root in
            var shows = root["shows"] as! [[String: Any]]
            // lwtv:show:104 Night Shift Radio
            shows[3]["watch_links"] = [
                ["url": "\(scheme)://www.netflix.com/gb/Title/80117470?source=35", "host": "www.netflix.com"],
            ]
            shows[3]["alternate_names"] = ["Radio Turno de Noche", ""]
            // lwtv:show:103 Salt & Ember becomes "Tideline (US)", and a copy
            // of it "Tideline (UK)" with its own id.
            shows[2]["title"] = "Tideline (US)"
            var uk = shows[2]
            uk["id"] = "lwtv:show:105"
            uk["lwtv_id"] = 105
            uk["slug"] = "tideline-uk"
            uk["title"] = "Tideline (UK)"
            // ...which shares an IMDb id with The Cartographers.
            uk["external_ids"] = ["imdb": "tt7654321", "tmdb": NSNull(), "tvmaze": NSNull()]
            shows.append(uk)
            root["shows"] = shows
        }
        return try SnapshotDecoder().decode(data)
    }

    private func match(urls: [URL] = [], text: String? = nil) throws -> ShareIntake.Outcome {
        ShareIntake.match(.init(urls: urls, text: text), in: try snapshot())
    }

    // MARK: 1. IMDb id

    func testAnIMDbLinkMatchesItsShowExactly() throws {
        for rest in ["www.imdb.com/title/tt1234567/", "m.imdb.com/title/tt1234567/?ref_=ext_shr_lnk", "imdb.com/title/tt1234567", "www.imdb.com/de/title/TT1234567/reviews"] {
            XCTAssertEqual(try match(urls: [link(rest)]), .show("lwtv:show:101", matchedBy: .imdbID), rest)
        }
    }

    func testAnIMDbLinkInsideSharedTextIsRead() throws {
        let text = "Harbor Lights (TV Series 2021– ) ⭐ 8.1 | Drama\n\(link("www.imdb.com/title/tt1234567/").absoluteString)."
        XCTAssertEqual(try match(text: text), .show("lwtv:show:101", matchedBy: .imdbID))
    }

    func testAnIMDbIdIsNotReadFromAnotherHostOrAnotherPath() throws {
        XCTAssertNil(ShareIntake.imdbTitleID(in: link("www.example.com/title/tt1234567/")))
        XCTAssertNil(ShareIntake.imdbTitleID(in: link("notimdb.com/title/tt1234567/")))
        XCTAssertNil(ShareIntake.imdbTitleID(in: link("www.imdb.com/name/nm1234567/")))
        XCTAssertNil(ShareIntake.imdbTitleID(in: link("www.imdb.com/title/tt12/")))
        XCTAssertNil(ShareIntake.imdbTitleID(in: URL(string: "imdb://www.imdb.com/title/tt1234567/")!))
    }

    /// An id close to a recorded one is another title (an episode page has
    /// its own id): no match by id, and the text decides.
    func testANearbyIMDbIdDoesNotMatch() throws {
        XCTAssertEqual(try match(urls: [link("www.imdb.com/title/tt12345678/")]), .search(text: "", reason: .nothingToRead))
        XCTAssertEqual(try match(urls: [link("www.imdb.com/title/tt1234568/")], text: "Harbor Lights"), .show("lwtv:show:101", matchedBy: .title))
    }

    func testAnIMDbIdOnTwoShowsAsksThePerson() throws {
        XCTAssertEqual(try match(urls: [link("www.imdb.com/title/tt7654321/")]), .search(text: "The Cartographers", reason: .severalShows))
    }

    // MARK: 2. Netflix id

    func testANetflixLinkMatchesTheShowWhoseWatchLinkHoldsThatId() throws {
        for rest in ["www.netflix.com/title/80117470", "www.netflix.com/us/title/80117470?s=i&trkid=1&vlang=en", "netflix.com/watch/80117470", "www.netflix.com/browse?jbv=80117470"] {
            XCTAssertEqual(try match(urls: [link(rest)]), .show("lwtv:show:104", matchedBy: .netflixID), rest)
        }
    }

    func testANetflixIdNoWatchLinkHoldsFallsBackToTheTitle() throws {
        let other = link("www.netflix.com/title/80117471")
        XCTAssertEqual(try match(urls: [other]), .search(text: "", reason: .nothingToRead))
        XCTAssertEqual(try match(urls: [other], text: "Check out \u{201c}Harbor Lights\u{201d} on Netflix"), .show("lwtv:show:101", matchedBy: .title))
        XCTAssertEqual(try match(urls: [other], text: "Check out \u{201c}Low Tide Club\u{201d} on Netflix"), .search(text: "Low Tide Club", reason: .notInCatalog))
    }

    func testANetflixIdIsNotReadFromAnotherHost() {
        XCTAssertNil(ShareIntake.netflixTitleID(in: link("www.example.com/title/80117470")))
        XCTAssertNil(ShareIntake.netflixTitleID(in: link("www.netflix.com/title/heartstopper")))
        XCTAssertNil(ShareIntake.netflixTitleID(in: link("www.netflix.com/browse/genre/83")))
    }

    // MARK: 3. Title

    func testASharedTitleMatchesTitleAndAlternateNamesWhole() throws {
        XCTAssertEqual(try match(text: "Harbor Lights"), .show("lwtv:show:101", matchedBy: .title))
        XCTAssertEqual(try match(text: "  harbor   LIGHTS \n"), .show("lwtv:show:101", matchedBy: .title))
        XCTAssertEqual(try match(text: "Cartographers"), .show("lwtv:show:102", matchedBy: .title))
        XCTAssertEqual(try match(text: "Radio Turno de Noche"), .show("lwtv:show:104", matchedBy: .title))
    }

    func testPageTitlesAndShareLinesAreTrimmedToTheTitle() throws {
        for text in [
            "Harbor Lights (TV Series 2021– ) - IMDb",
            "Watch Harbor Lights | Netflix Official Site",
            "Harbor Lights - Wikipedia",
            "Check out \u{201c}Harbor Lights\u{201d} on Netflix",
            "I\u{2019}m watching Harbor Lights on Netflix",
        ] {
            XCTAssertEqual(try match(text: text), .show("lwtv:show:101", matchedBy: .title), text)
        }
    }

    func testALinksLastPathPartIsTriedLast() throws {
        XCTAssertEqual(try match(urls: [link("en.wikipedia.org/wiki/Harbor_Lights")]), .show("lwtv:show:101", matchedBy: .title))
        XCTAssertEqual(try match(urls: [link("www.example.com/shows/night-shift-radio.html")]), .show("lwtv:show:104", matchedBy: .title))
    }

    /// Part of a title, or a title with more words, is not the title.
    func testATitleThatOnlyLooksLikeAnotherIsNotAMatch() throws {
        XCTAssertEqual(try match(text: "Harbor"), .search(text: "Harbor", reason: .notInCatalog))
        XCTAssertEqual(try match(text: "Harbor Lights Reunion"), .search(text: "Harbor Lights Reunion", reason: .notInCatalog))
    }

    func testTwoShowsToldApartOnlyByABracketedEndingAskThePerson() throws {
        XCTAssertEqual(try match(text: "Tideline"), .search(text: "Tideline", reason: .severalShows))
        XCTAssertEqual(try match(text: "Tideline (TV Series 2019–2022) - IMDb"), .search(text: "Tideline", reason: .severalShows))
        // Named in full, it is one show.
        XCTAssertEqual(try match(text: "Tideline (UK)"), .show("lwtv:show:105", matchedBy: .title))
    }

    func testAnEmptyAlternateNameMatchesNothing() throws {
        XCTAssertEqual(try match(text: "   "), .search(text: "", reason: .nothingToRead))
        // Punctuation alone folds to nothing, as the empty other title does.
        XCTAssertEqual(try match(text: "()"), .search(text: "", reason: .nothingToRead))
    }

    // MARK: No match

    func testNoMatchSaysOnlyThatTheShowIsNotInTheCatalog() throws {
        let outcome = try match(urls: [link("www.netflix.com/title/1")], text: "Check out \u{201c}Low Tide Club\u{201d} on Netflix")
        XCTAssertEqual(outcome, .search(text: "Low Tide Club", reason: .notInCatalog))
        for reason in [ShareIntake.SearchReason.notInCatalog, .severalShows, .nothingToRead] {
            let note = ShareIntake.note(for: reason, text: "Low Tide Club").lowercased()
            for claim in ["not queer", "no queer", "isn't queer", "straight", "no lgbt", "safe", "no deaths", "nobody dies", "does not die"] {
                XCTAssertFalse(note.contains(claim), "\(reason): \(note)")
            }
        }
        XCTAssertTrue(ShareIntake.note(for: .notInCatalog, text: "Low Tide Club").contains("not in the catalog"))
    }

    func testTheSearchTextIsCapped() throws {
        let long = String(repeating: "Tide ", count: 100)
        guard case .search(let text, .notInCatalog) = try match(text: long) else { return XCTFail("expected Search") }
        XCTAssertLessThanOrEqual(text.count, ShareIntake.maximumSearchTextLength)
    }

    /// Negative control: with the whole-name rule loosened to "starts with",
    /// the cases above that expect Search would open a show. This asserts the
    /// loosened rule really does differ on them, so they can fail.
    func testControlAPrefixRuleWouldOpenTheWrongShow() throws {
        let snapshot = try snapshot()
        let loose = { (text: String) in snapshot.shows.filter { SearchIndex.fold($0.title).hasPrefix(SearchIndex.fold(text)) }.map(\.id) }
        XCTAssertEqual(loose("Harbor"), ["lwtv:show:101"])
        XCTAssertEqual(try match(text: "Harbor"), .search(text: "Harbor", reason: .notInCatalog))
    }

    // MARK: The hand-over address

    func testTheHandOverRoundTrips() throws {
        let shared = ShareIntake.Shared(urls: [link("www.netflix.com/title/80117470?s=i&trkid=1")], text: "Check out \u{201c}Night Shift Radio\u{201d} & more on Netflix")
        let url = try XCTUnwrap(ShareIntake.handoffURL(for: shared))
        XCTAssertEqual(url.scheme, "queerframe")
        XCTAssertEqual(ShareIntake.shared(fromHandoff: url), shared)
        XCTAssertEqual(CatalogRoute.route(forHandoff: url, in: try snapshot()), .show("lwtv:show:104"))
    }

    func testNothingSharedMakesNoAddress() {
        XCTAssertNil(ShareIntake.handoffURL(for: .init()))
        XCTAssertNil(ShareIntake.handoffURL(for: .init(text: "  \n")))
    }

    /// Anything can open the app's scheme. Other addresses are refused, a
    /// link that is not a web link is dropped, and long text is cut.
    func testTheHandOverIsReadAsUntrustedText() throws {
        XCTAssertNil(ShareIntake.shared(fromHandoff: link("www.example.com/share?t=Harbor%20Lights")))
        XCTAssertNil(ShareIntake.shared(fromHandoff: URL(string: "queerframe://other?t=Harbor%20Lights")!))
        let odd = try XCTUnwrap(ShareIntake.shared(fromHandoff: URL(string: "queerframe://share?u=file:///etc/passwd&u=tel:5551234&u=javascript:alert(1)&t=Harbor%20Lights")!))
        XCTAssertEqual(odd, .init(urls: [], text: "Harbor Lights"))
        let long = URL(string: "queerframe://share?t=" + String(repeating: "a", count: 5_000))!
        XCTAssertEqual(ShareIntake.shared(fromHandoff: long)?.text?.count, ShareIntake.maximumTextLength)
        XCTAssertNil(CatalogRoute.route(forHandoff: link("www.example.com/"), in: try snapshot()))
    }

    // MARK: The real catalog

    /// On the snapshot the app ships: every show whose IMDb id is its alone
    /// opens from its IMDb link, and every show with a Netflix id in a
    /// where-to-watch link opens from a Netflix link with that id.
    func testEveryRecordedIdOpensItsOwnShowOnTheBundledSnapshot() throws {
        let snapshot = try SnapshotDecoder().decode(try Data(contentsOf: Repo.bundledSnapshot))
        let catalog = ShareIntake.Catalog(snapshot)
        var byIMDb: [String: [Show.ID]] = [:]
        for show in snapshot.shows { if let id = show.externalIDs.imdb { byIMDb[id, default: []].append(show.id) } }
        var opened = 0
        for (id, shows) in byIMDb {
            let outcome = ShareIntake.match(.init(urls: [link("www.imdb.com/title/\(id)/")]), in: catalog)
            if shows.count == 1 {
                XCTAssertEqual(outcome, .show(shows[0], matchedBy: .imdbID), id)
                opened += 1
            } else if case .search(_, .severalShows) = outcome {} else {
                XCTFail("\(id) is on \(shows.count) shows and did not ask: \(outcome)")
            }
        }
        XCTAssertGreaterThan(opened, 2_000, "IMDb ids on the bundled snapshot")

        var netflix = 0
        for show in snapshot.shows {
            for id in Set(show.watchLinks.compactMap { ShareIntake.netflixTitleID(in: $0.url) }) {
                XCTAssertEqual(ShareIntake.match(.init(urls: [link("www.netflix.com/title/\(id)")]), in: catalog), .show(show.id, matchedBy: .netflixID), show.title)
                netflix += 1
            }
        }
        XCTAssertGreaterThan(netflix, 200, "Netflix ids on the bundled snapshot")
    }

    /// Every netflix.com where-to-watch link the bundled snapshot records,
    /// shared exactly as recorded (as from a browser), opens its own show.
    /// The id is found here by a pattern of the test's own, so this does not
    /// lean on the matcher's reading of the link. This covers links; what the
    /// Netflix app hands to the share sheet has not been seen (DECISIONS 0073).
    func testEveryRecordedNetflixLinkOpensItsOwnShowOnTheBundledSnapshot() throws {
        let snapshot = try SnapshotDecoder().decode(try Data(contentsOf: Repo.bundledSnapshot))
        let catalog = ShareIntake.Catalog(snapshot)
        let pattern = try NSRegularExpression(pattern: "(?:/(?:title|watch)/|[?&]jbv=)([0-9]+)", options: .caseInsensitive)
        var opened = 0
        var withoutAnID: [String] = []
        for show in snapshot.shows {
            for recorded in show.watchLinks.map(\.url) {
                guard let host = recorded.host?.lowercased(), host == "netflix.com" || host.hasSuffix(".netflix.com") else { continue }
                let text = recorded.absoluteString
                guard let found = pattern.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
                      let range = Range(found.range(at: 1), in: text) else {
                    withoutAnID.append(text)
                    XCTAssertNil(ShareIntake.netflixTitleID(in: recorded), text)
                    continue
                }
                XCTAssertEqual(ShareIntake.netflixTitleID(in: recorded), String(text[range]), text)
                XCTAssertEqual(ShareIntake.match(.init(urls: [recorded]), in: catalog), .show(show.id, matchedBy: .netflixID), "\(show.title): \(text)")
                opened += 1
            }
        }
        XCTAssertGreaterThan(opened, 200, "Netflix links on the bundled snapshot")
        // A link with no title id in it (a vanity address; two on
        // 2026-12-16) cannot be matched by id; such a share falls back to
        // the title.
        XCTAssertLessThan(withoutAnID.count, 5, "\(withoutAnID)")
    }

    /// Every title in the bundled snapshot, shared as plain text, opens that
    /// show or asks; it never opens a different one.
    func testEveryTitleOnTheBundledSnapshotOpensItselfOrAsks() throws {
        let snapshot = try SnapshotDecoder().decode(try Data(contentsOf: Repo.bundledSnapshot))
        let catalog = ShareIntake.Catalog(snapshot)
        var asked = 0
        for show in snapshot.shows {
            switch ShareIntake.match(.init(text: show.title), in: catalog) {
            case .show(let id, .title): XCTAssertEqual(id, show.id, show.title)
            case .search(_, .severalShows): asked += 1
            case let other: XCTFail("\(show.title): \(other)")
            }
        }
        XCTAssertLessThan(asked, snapshot.shows.count / 10, "most titles are one show's alone")
    }
}
