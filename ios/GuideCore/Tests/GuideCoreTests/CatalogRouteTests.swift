import XCTest
@testable import GuideCore

final class CatalogRouteTests: XCTestCase {
    func testAnOutcomeBecomesARoute() {
        XCTAssertEqual(CatalogRoute(.show("lwtv:show:101", matchedBy: .imdbID)), .show("lwtv:show:101"))
        XCTAssertEqual(CatalogRoute(.search(text: "Tideline", reason: .severalShows)), .search(text: "Tideline", reason: .severalShows))
    }

    func testARouteToARecordTheSnapshotNoLongerHasIsDropped() throws {
        let snapshot = try Repo.fixture()
        XCTAssertEqual(CatalogRoute.show("lwtv:show:101").resolved(in: snapshot), .show("lwtv:show:101"))
        XCTAssertNil(CatalogRoute.show("lwtv:show:999").resolved(in: snapshot))
        XCTAssertEqual(CatalogRoute.character("lwtv:character:203").resolved(in: snapshot), .character("lwtv:character:203"))
        XCTAssertNil(CatalogRoute.character("lwtv:character:999").resolved(in: snapshot))
        XCTAssertEqual(CatalogRoute.search(text: "x", reason: .notInCatalog).resolved(in: snapshot), .search(text: "x", reason: .notInCatalog))
    }
}

/// What Spotlight is given: the catalog by name, and nothing the reveal keeps
/// closed or a person follows.
final class SpotlightCatalogTests: XCTestCase {
    func testEveryShowAndCharacterIsListedOnce() throws {
        let snapshot = try Repo.fixture()
        let entries = SpotlightCatalog.entries(for: snapshot)
        XCTAssertEqual(entries.count, snapshot.shows.count + snapshot.characters.count)
        XCTAssertEqual(Set(entries.map(\.identifier)).count, entries.count)
        for entry in entries {
            let route = try XCTUnwrap(SpotlightCatalog.route(forIdentifier: entry.identifier), entry.identifier)
            XCTAssertNotNil(route.resolved(in: snapshot), entry.identifier)
        }
        XCTAssertNil(SpotlightCatalog.route(forIdentifier: "favorite:lwtv:show:101"))
        XCTAssertNil(SpotlightCatalog.route(forIdentifier: ""))
    }

    func testAShowsLine() throws {
        let snapshot = try Repo.fixture()
        let harbor = SpotlightCatalog.entry(for: try XCTUnwrap(snapshot.show(id: "lwtv:show:101")))
        XCTAssertEqual(harbor.title, "Harbor Lights")
        XCTAssertTrue(harbor.detail.hasPrefix("TV show · 2021 – present"), harbor.detail)
        let cartographers = SpotlightCatalog.entry(for: try XCTUnwrap(snapshot.show(id: "lwtv:show:102")))
        XCTAssertTrue(cartographers.detail.hasPrefix("TV show · 2016 – 2018"), cartographers.detail)
        XCTAssertEqual(cartographers.otherNames, ["Cartographers"])
        // No start year recorded: no years, and no "not recorded" either.
        let salt = SpotlightCatalog.entry(for: try XCTUnwrap(snapshot.show(id: "lwtv:show:103")))
        XCTAssertFalse(salt.detail.contains("recorded"), salt.detail)
        XCTAssertFalse(salt.detail.contains("present"), salt.detail)
    }

    func testACharactersLine() throws {
        let snapshot = try Repo.fixture()
        let odile = SpotlightCatalog.entry(for: try XCTUnwrap(snapshot.character(id: "lwtv:character:203")), in: snapshot)
        XCTAssertEqual(odile.title, "Odile Brandt")
        XCTAssertTrue(odile.detail.hasPrefix("Character in The Cartographers"), odile.detail)
    }

    /// Odile Brandt has a recorded death in the fixture. Her entry, and her
    /// show's, read the same as if she had none.
    func testNoEntryChangesWithADeathRecord() throws {
        let data = try Repo.fixtureData()
        let withDeaths = try SnapshotDecoder().decode(data)
        XCTAssertTrue(withDeaths.characters.contains { $0.death.deathKnown })
        var cleared = data
        for index in withDeaths.characters.indices {
            cleared = try JSONEdit.editCharacter(cleared, index: index) { character in
                character["death"] = ["died": NSNull(), "death_known": false, "dates": [], "years": []] as [String: Any]
                character["cliches"] = [] as [Any]
            }
        }
        for index in withDeaths.shows.indices {
            cleared = try JSONEdit.editShow(cleared, index: index) { show in
                show["tropes"] = [] as [Any]
                var counts = show["counts"] as! [String: Any]
                counts["deaths"] = 0
                show["counts"] = counts
            }
        }
        let withoutDeaths = try SnapshotDecoder().decode(cleared)
        XCTAssertNotEqual(withDeaths.characters.map(\.death), withoutDeaths.characters.map(\.death), "the control did not change a death record")
        XCTAssertEqual(SpotlightCatalog.entries(for: withDeaths), SpotlightCatalog.entries(for: withoutDeaths))
    }

    func testNoEntryOnTheBundledSnapshotCarriesASealedWord() throws {
        let snapshot = try SnapshotDecoder().decode(try Data(contentsOf: Repo.bundledSnapshot))
        let entries = SpotlightCatalog.entries(for: snapshot)
        XCTAssertEqual(entries.count, snapshot.shows.count + snapshot.characters.count)
        // The fixed words of a line. Titles, names and networks are the
        // catalog's own and may hold any word ("Dead to Me").
        for entry in entries {
            var fixed = entry.detail
            if let range = fixed.range(of: " · ") { fixed = String(fixed[..<range.lowerBound]) }
            XCTAssertTrue(fixed == "TV show" || fixed.hasPrefix("Character"), entry.detail)
        }
    }

    /// The builder is given the snapshot and nothing else, and the file that
    /// hands its entries to the system reads no favorites.
    func testNothingAPersonFollowsCanReachTheIndex() throws {
        let core = try String(contentsOf: Repo.iosRoot.appendingPathComponent("GuideCore/Sources/GuideCore/CatalogRoute.swift"), encoding: .utf8)
        let indexer = try String(contentsOf: Repo.iosRoot.appendingPathComponent("QueerTVGuide/App/SpotlightIndexer.swift"), encoding: .utf8)
        XCTAssertTrue(indexer.contains("SpotlightCatalog.entries(for:"), "the indexer builds its entries from the catalog")
        for token in ["FavoritesStore", "favorites", "Favorite", "UpNext", "ReviewPrompt", "NSUserActivity(", "isEligibleForPrediction", "isEligibleForSearch", "isEligibleForPublicIndexing", "CSSearchableItemAttributeSet(itemContentType"] {
            XCTAssertFalse(Self.code(indexer).contains(token), "SpotlightIndexer.swift: \(token)")
        }
        for token in ["FavoritesStore", "favorites", "UpNext"] {
            XCTAssertFalse(Self.code(core).contains(token), "CatalogRoute.swift: \(token)")
        }
        // Control: the check reads code and would see a favorites read.
        XCTAssertTrue(Self.code("let ids = model.favorites.entries // why\n").contains("favorites"))
        XCTAssertFalse(Self.code("// never favorites\nlet x = 1\n").contains("favorites"))
    }

    /// `text` without its comment lines and trailing comments.
    static func code(_ text: String) -> String {
        text.components(separatedBy: "\n").map { line -> String in
            guard let range = line.range(of: "//") else { return line }
            return String(line[..<range.lowerBound])
        }.joined(separator: "\n")
    }
}
