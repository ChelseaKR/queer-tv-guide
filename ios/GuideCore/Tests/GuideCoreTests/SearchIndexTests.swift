import XCTest
@testable import GuideCore

final class SearchIndexTests: XCTestCase {
    private func index() throws -> SearchIndex { SearchIndex(snapshot: try Repo.fixture()) }

    private func titles(_ results: SearchIndex.SearchResults) -> [String] {
        results.hits.map {
            switch $0 {
            case .show(let s): return "show:\(s.title)"
            case .character(let c): return "char:\(c.name)"
            }
        }
    }

    func testEmptyQueryReturnsNothing() throws {
        XCTAssertEqual(try index().search(""), SearchIndex.SearchResults(hits: [], totalCount: 0))
        XCTAssertEqual(try index().search("   "), SearchIndex.SearchResults(hits: [], totalCount: 0))
    }

    func testFindsShowByTitlePrefix() throws {
        XCTAssertEqual(titles(try index().search("harb")).first, "show:Harbor Lights")
    }

    func testFindsCharacterByName() throws {
        XCTAssertEqual(titles(try index().search("odile")).first, "char:Odile Brandt")
    }

    func testFindsCharacterByActor() throws {
        XCTAssertTrue(titles(try index().search("Example Actor Three")).contains("char:Odile Brandt"))
    }

    func testFindsCharacterByShowTitle() throws {
        let hits = titles(try index().search("cartographers"))
        XCTAssertEqual(hits.first, "show:The Cartographers")
        XCTAssertTrue(hits.contains("char:Odile Brandt"))
        XCTAssertTrue(hits.contains("char:Thea Marsh"))
    }

    func testDiacriticAndCaseInsensitive() throws {
        XCTAssertEqual(titles(try index().search("INES")).first, "char:Inés Varga")
        XCTAssertEqual(titles(try index().search("inés")).first, "char:Inés Varga")
    }

    func testAmpersandTitle() throws {
        XCTAssertEqual(titles(try index().search("salt &")).first, "show:Salt & Ember")
    }

    func testExactMatchRanksAboveSubstring() throws {
        let hits = titles(try index().search("night shift radio"))
        XCTAssertEqual(hits.first, "show:Night Shift Radio")
    }

    func testLimit() throws {
        XCTAssertEqual(try index().search("e", limit: 2).hits.count, 2)
    }

    func testFindsCharacterByAlternateShowName() throws {
        XCTAssertTrue(titles(try index().search("Cartographers")).contains("show:The Cartographers"))
    }

    /// DECISIONS 0055. The name is in no title, actor or network of the
    /// fixture, so only `alternate_names` can find it, and the control with
    /// the field left empty shows that. `testFindsCharacterByAlternateShowName`
    /// cannot show this: its query is also in the show's title.
    func testFindsAShowByANameOnlyInAlternateNames() throws {
        let name = "Le Bureau des Cartes"
        let query = "bureau des cartes"
        XCTAssertEqual(titles(try index().search(query)), [], "control: nothing finds it yet")

        let data = try JSONEdit.editShow(try Repo.fixtureData(), index: 1) { show in
            show["alternate_names"] = [name]
            show["wikidata"] = ["item": "Q1", "matched_by": ["lezwatch", "imdb"], "read_on": "2026-11-08"]
        }
        let edited = SearchIndex(snapshot: try SnapshotDecoder().decode(data))
        let hits = titles(edited.search(query))
        XCTAssertEqual(hits.count, 1)
        XCTAssertTrue(hits[0].hasPrefix("show:"), "\(hits)")
    }

    // MARK: Filters

    func testNoRecordedDeathsFilterExcludesCastlessShows() throws {
        let idx = try index()
        let shows = idx.browse(filters: .init(noRecordedDeaths: true)).map(\.title)
        // Harbor Lights (2 characters, neither with a recorded death) and
        // Salt & Ember (1 character, no recorded death) both pass. Night
        // Shift Radio has zero listed characters — absence of any cast is
        // not the same as a checked, deathless cast — and The Cartographers
        // has a recorded death; both are excluded.
        XCTAssertEqual(shows, ["Harbor Lights", "Salt & Ember"])
        XCTAssertFalse(shows.contains("Night Shift Radio"), "a show with no listed characters is not 'no deaths'")
        XCTAssertFalse(shows.contains("The Cartographers"), "a show with a recorded death must be excluded")
    }

    func testDeathCoverageDistinguishesNoCastFromNoRecordedDeath() throws {
        let idx = try index()
        let s = try Repo.fixture()
        XCTAssertEqual(idx.deathCoverage(s.show(id: "lwtv:show:102")!).anyRecordedDeath, true)
        XCTAssertEqual(idx.deathCoverage(s.show(id: "lwtv:show:101")!), SearchIndex.DeathCoverage(hasCharacters: true, anyRecordedDeath: false))
        XCTAssertEqual(idx.deathCoverage(s.show(id: "lwtv:show:103")!), SearchIndex.DeathCoverage(hasCharacters: true, anyRecordedDeath: false))
        XCTAssertEqual(idx.deathCoverage(s.show(id: "lwtv:show:104")!), SearchIndex.DeathCoverage(hasCharacters: false, anyRecordedDeath: false))
    }

    func testWorthItFilter() throws {
        let idx = try index()
        XCTAssertEqual(idx.browse(filters: .init(worthIt: [.yes])).map(\.title), ["Harbor Lights"])
        XCTAssertEqual(idx.browse(filters: .init(worthIt: [.yes, .meh])).map(\.title), ["Harbor Lights", "The Cartographers"])
        XCTAssertFalse(idx.browse(filters: .init(worthIt: [.no])).map(\.title).contains("Salt & Ember"), "not rated is not 'no'")
    }

    func testHasWatchLinkFilter() throws {
        XCTAssertEqual(try index().browse(filters: .init(hasWatchLink: true)).map(\.title), ["Harbor Lights", "Night Shift Radio"])
    }

    func testFilterAppliesToCharacterHitsThroughTheirShows() throws {
        let hits = titles(try index().search("a", filters: .init(worthIt: [.yes]), limit: 100))
        XCTAssertTrue(hits.contains("char:Mara Quill"))
        XCTAssertFalse(hits.contains("char:Odile Brandt"))
    }

    // MARK: Punctuation, word order, speed

    func testPunctuationDoesNotHaveToBeTyped() throws {
        XCTAssertEqual(titles(try index().search("salt and ember")).first, "show:Salt & Ember")
        XCTAssertEqual(titles(try index().search("harborlights")).first, "show:Harbor Lights", "a title typed without its space")
    }

    func testWordsMatchInAnyOrder() throws {
        XCTAssertEqual(titles(try index().search("lights harbor")).first, "show:Harbor Lights")
        XCTAssertEqual(titles(try index().search("radio night")).first, "show:Night Shift Radio")
    }

    /// A character found by name plus the show they are in.
    func testNameAndShowWordsTogetherFindACharacter() throws {
        XCTAssertEqual(titles(try index().search("odile cartog")).first, "char:Odile Brandt")
        XCTAssertFalse(titles(try index().search("odile harbor")).contains("char:Odile Brandt"), "every word must match")
    }

    func testFoldingDropsApostrophesAndReadsAmpersandAsAnd() {
        XCTAssertEqual(SearchIndex.fold("Grey’s Anatomy"), "greys anatomy")
        XCTAssertEqual(SearchIndex.fold("Grey's Anatomy"), "greys anatomy")
        XCTAssertEqual(SearchIndex.fold("Xena: Warrior Princess"), "xena warrior princess")
        XCTAssertEqual(SearchIndex.fold("Law & Order"), "law and order")
        XCTAssertEqual(SearchIndex.fold("  L-Word:  Generation Q "), "l word generation q")
    }

    /// Measured on the real snapshot before this change: "greys anatomy"
    /// and "xena warrior" found nothing, because the titles carry a curly
    /// apostrophe and a colon the query did not.
    func testRealTitlesWithPunctuationAreFound() throws {
        let s = try SnapshotDecoder().decode(try Data(contentsOf: Repo.bundledSnapshot))
        let idx = SearchIndex(snapshot: s)
        for (query, id) in [("greys anatomy", "lwtv:show:"), ("xena warrior", "lwtv:show:26")] {
            guard case .show(let show)? = idx.search(query).hits.first else {
                XCTFail("no show first for \(query)")
                continue
            }
            XCTAssertTrue(show.id.hasPrefix(id), "\(query) found \(show.title) first")
            XCTAssertTrue(SearchIndex.fold(show.title).hasPrefix(SearchIndex.fold(query)), "\(query) found \(show.title) first")
        }
        // Trigger-warning levels read mildest first, whatever order the
        // taxonomy lists them in (High, Low, Medium in the 2026-09-18 file).
        XCTAssertEqual(idx.filterOptions.triggerWarnings.map(\.slug), ["low", "medium", "high"])
        XCTAssertFalse(idx.filterOptions.tropes.contains { Presentation.deathSpoilerTropeSlugs.contains($0.slug) })
    }

    // MARK: More filters

    func testFilterOptionsComeFromTheSnapshot() throws {
        let options = try index().filterOptions
        XCTAssertEqual(options.watchHosts, [
            SearchIndex.WatchHost(key: "example.com", showCount: 2),
            SearchIndex.WatchHost(key: "store.example.org", showCount: 1),
        ])
        XCTAssertEqual(options.tropes.map(\.name), ["Found Family", "Slow Burn"])
        XCTAssertEqual(options.triggerWarnings.map(\.slug), ["violence"])
        XCTAssertEqual(options.triggerWarnings.first?.showCount, 1)
    }

    func testWatchHostFilterIgnoresWWW() throws {
        let idx = try index()
        XCTAssertEqual(idx.browse(filters: .init(watchHosts: ["example.com"])).map(\.title), ["Harbor Lights", "Night Shift Radio"])
        XCTAssertEqual(idx.browse(filters: .init(watchHosts: ["store.example.org"])).map(\.title), ["Night Shift Radio"])
        XCTAssertEqual(SearchIndex.WatchHost.key(for: "WWW.Netflix.com"), "netflix.com")
    }

    func testTropeFilterKeepsShowsWithAnySelectedTrope() throws {
        let idx = try index()
        XCTAssertEqual(idx.browse(filters: .init(tropes: ["slow-burn"])).map(\.title), ["Harbor Lights"])
        XCTAssertEqual(idx.browse(filters: .init(tropes: ["slow-burn", "found-family"])).map(\.title), ["Harbor Lights"])
    }

    /// Hiding a trigger-warning level leaves out the shows rated at it and
    /// keeps every show with none listed.
    func testHiddenTriggerWarningsLeaveOutOnlyShowsRatedAtThatLevel() throws {
        let titles = try index().browse(filters: .init(hiddenTriggerWarnings: ["violence"])).map(\.title)
        XCTAssertEqual(titles, ["Harbor Lights", "Night Shift Radio", "Salt & Ember"])
    }

    func testFiltersCombineAndCount() throws {
        let filters = SearchIndex.Filters(worthIt: [.yes, .no], hasWatchLink: true, watchHosts: ["store.example.org"], tropes: [], hiddenTriggerWarnings: ["violence"])
        XCTAssertEqual(filters.activeCount, 5)
        XCTAssertFalse(filters.isEmpty)
        XCTAssertEqual(try index().browse(filters: filters).map(\.title), ["Night Shift Radio"])
        XCTAssertEqual(SearchIndex.Filters().activeCount, 0)
    }

    /// "Bury Your Queers" is never offered as a filter: choosing it would
    /// answer "does she die" for every show it returns. The edit puts it in
    /// the taxonomy and on a show, so the omission is the filter's doing.
    func testTheDeathRevealingTropeIsNeverOffered() throws {
        let data = try JSONEdit.edit(try Repo.fixtureData()) { root in
            var taxonomies = root["taxonomies"] as! [String: Any]
            var tropes = taxonomies["tropes"] as! [[String: Any]]
            tropes.append(["lwtv_id": 9999, "slug": "dead-queers", "name": "Bury Your Queers", "count": 1])
            taxonomies["tropes"] = tropes
            root["taxonomies"] = taxonomies
            var shows = root["shows"] as! [[String: Any]]
            var show = shows[0]
            show["tropes"] = (show["tropes"] as! [[String: Any]]) + [["slug": "dead-queers", "name": "Bury Your Queers"]]
            shows[0] = show
            root["shows"] = shows
        }
        let s = try SnapshotDecoder().decode(data)
        XCTAssertTrue(s.shows[0].tropes.contains { $0.slug == "dead-queers" }, "the edit landed")
        let offered = SearchIndex(snapshot: s).filterOptions.tropes.map(\.slug)
        XCTAssertFalse(offered.contains("dead-queers"))
        XCTAssertEqual(offered, ["found-family", "slow-burn"])
    }
    /// Every spoiler trope, not only "Bury Your Queers", stays out of the
    /// filter list ("Tropes that give away a death are not listed").
    func testNoSpoilerTropeIsOffered() throws {
        let spoilers = [("dead-queers", "Bury Your Queers"), ("happy-then-not", "Happiness then Tragedy"), ("none", "None!")]
        let data = try JSONEdit.edit(try Repo.fixtureData()) { root in
            var taxonomies = root["taxonomies"] as! [String: Any]
            var tropes = taxonomies["tropes"] as! [[String: Any]]
            for (n, (slug, name)) in spoilers.enumerated() {
                tropes.append(["lwtv_id": 9990 + n, "slug": slug, "name": name, "count": 1])
            }
            taxonomies["tropes"] = tropes
            root["taxonomies"] = taxonomies
            var shows = root["shows"] as! [[String: Any]]
            var show = shows[0]
            show["tropes"] = (show["tropes"] as! [[String: Any]]) + spoilers.map { ["slug": $0.0, "name": $0.1] }
            shows[0] = show
            root["shows"] = shows
        }
        let s = try SnapshotDecoder().decode(data)
        XCTAssertEqual(Set(s.shows[0].tropes.map(\.slug)).intersection(spoilers.map(\.0)).count, 3, "the edit landed")
        XCTAssertEqual(SearchIndex(snapshot: s).filterOptions.tropes.map(\.slug), ["found-family", "slow-burn"])
    }
}

/// The two filters added in 1.1: a character's recorded gender or sexuality,
/// and shows LezWatch.TV marks as on the air.
final class SearchIndexCharacterAndAiringFilterTests: XCTestCase {
    private func index(_ data: Data? = nil) throws -> SearchIndex {
        SearchIndex(snapshot: try SnapshotDecoder().decode(try data ?? Repo.fixtureData()))
    }

    private func titles(_ shows: [Show]) -> [String] { shows.map(\.title) }

    private func names(_ results: SearchIndex.SearchResults) -> [String] {
        results.hits.map {
            switch $0 {
            case .show(let s): return "show:\(s.title)"
            case .character(let c): return "char:\(c.name)"
            }
        }
    }

    func testGenderFilterKeepsShowsWithSuchACharacter() throws {
        let index = try index()
        XCTAssertEqual(titles(index.browse(filters: .init(characterGenders: ["transgender-woman"]))), ["The Cartographers"])
        XCTAssertEqual(titles(index.browse(filters: .init(characterGenders: ["non-binary", "transgender-woman"]))), ["Salt & Ember", "The Cartographers"])
        // Night Shift Radio lists no characters: it has no such character.
        XCTAssertFalse(titles(index.browse(filters: .init(characterGenders: ["cisgender-woman"]))).contains("Night Shift Radio"))
    }

    func testSexualityFilterKeepsShowsWithSuchACharacter() throws {
        let index = try index()
        XCTAssertEqual(titles(index.browse(filters: .init(characterSexualities: ["bisexual"]))), ["Harbor Lights"])
        XCTAssertEqual(titles(index.browse(filters: .init(characterSexualities: ["lesbian"]))), ["Harbor Lights", "The Cartographers"])
    }

    /// Both filters describe one character, not two.
    func testGenderAndSexualityMustBeOnOneCharacter() throws {
        let index = try index()
        // The Cartographers has a lesbian (cisgender) and a transgender woman (queer).
        XCTAssertEqual(titles(index.browse(filters: .init(characterGenders: ["transgender-woman"], characterSexualities: ["lesbian"]))), [])
        XCTAssertEqual(titles(index.browse(filters: .init(characterGenders: ["transgender-woman"], characterSexualities: ["queer"]))), ["The Cartographers"])
    }

    func testACharacterHitMustItselfMatch() throws {
        let index = try index()
        let hits = names(index.search("cartographers", filters: .init(characterGenders: ["transgender-woman"])))
        XCTAssertTrue(hits.contains("char:Thea Marsh"))
        XCTAssertFalse(hits.contains("char:Odile Brandt"), "she is in a show that passes, and is not herself a match")
        XCTAssertTrue(hits.contains("show:The Cartographers"))
    }

    /// Juno Adeyemi has no sexuality recorded: no sexuality filter finds
    /// them, and no "not recorded" choice is offered.
    func testAnUnrecordedValueIsNeverAValue() throws {
        let index = try index()
        for term in index.filterOptions.characterSexualities {
            let hits = names(index.search("juno", filters: .init(characterSexualities: [term.slug])))
            XCTAssertFalse(hits.contains("char:Juno Adeyemi"), term.slug)
            XCTAssertFalse(titles(index.browse(filters: .init(characterSexualities: [term.slug]))).contains("Salt & Ember"), term.slug)
        }
        XCTAssertEqual(index.filterOptions.characterSexualities.map(\.slug).sorted(), ["bisexual", "lesbian", "queer"])
        XCTAssertEqual(index.filterOptions.characterGenders.map(\.slug).sorted(), ["cisgender-woman", "non-binary", "transgender-woman"])
    }

    /// LezWatch.TV's own "Unknown" gender and "Undefined" sexuality arrive
    /// as terms. They are not offered, and picking the slug by hand matches
    /// nobody.
    func testTheSourcesPlaceholdersAreNotValues() throws {
        var data = try Repo.fixtureData()
        data = try JSONEdit.edit(data) { root in
            var taxonomies = root["taxonomies"] as! [String: Any]
            var genders = taxonomies["genders"] as! [[String: Any]]
            genders.append(["lwtv_id": 901, "slug": "unknown", "name": "Unknown", "count": 1])
            taxonomies["genders"] = genders
            var sexualities = taxonomies["sexualities"] as! [[String: Any]]
            sexualities.append(["lwtv_id": 902, "slug": "undefined", "name": "Undefined", "count": 1])
            taxonomies["sexualities"] = sexualities
            root["taxonomies"] = taxonomies
        }
        // lwtv:character:205 Juno Adeyemi
        data = try JSONEdit.editCharacter(data, index: 4) { character in
            character["gender"] = ["slug": "unknown", "name": "Unknown"]
            character["sexuality"] = ["slug": "undefined", "name": "Undefined"]
        }
        let index = try index(data)
        XCTAssertFalse(index.filterOptions.characterGenders.map(\.slug).contains("unknown"))
        XCTAssertFalse(index.filterOptions.characterSexualities.map(\.slug).contains("undefined"))
        XCTAssertEqual(titles(index.browse(filters: .init(characterGenders: ["unknown"]))), [])
        XCTAssertEqual(titles(index.browse(filters: .init(characterSexualities: ["undefined"]))), [])
        // Control: a recorded value on the same character is found.
        let recorded = try JSONEdit.editCharacter(data, index: 4) { character in
            character["gender"] = ["slug": "non-binary", "name": "Non-Binary"]
        }
        XCTAssertEqual(titles(try self.index(recorded).browse(filters: .init(characterGenders: ["non-binary"]))), ["Salt & Ember"])
    }

    func testAiringNowKeepsOnlyShowsMarkedOnAir() throws {
        let index = try index()
        // Harbor Lights and Night Shift Radio are marked on air; The
        // Cartographers ended; Salt & Ember's status is not recorded.
        XCTAssertEqual(titles(index.browse(filters: .init(airingNow: true))), ["Harbor Lights", "Night Shift Radio"])
        XCTAssertFalse(titles(index.browse(filters: .init(airingNow: true))).contains("Salt & Ember"), "unknown is not on air, and is not shown as off air either")
    }

    func testTheNewFiltersCountAsActive() {
        XCTAssertTrue(SearchIndex.Filters().isEmpty)
        XCTAssertEqual(SearchIndex.Filters(characterGenders: ["a", "b"], characterSexualities: ["c"], airingNow: true).activeCount, 4)
        XCTAssertTrue(SearchIndex.Filters(characterGenders: ["a"]).filtersCharacters)
        XCTAssertFalse(SearchIndex.Filters(airingNow: true).filtersCharacters)
    }

    func testOnTheBundledSnapshotTheFiltersOfferOnlyRecordedValues() throws {
        let index = SearchIndex(snapshot: try SnapshotDecoder().decode(try Data(contentsOf: Repo.bundledSnapshot)))
        let genders = index.filterOptions.characterGenders
        let sexualities = index.filterOptions.characterSexualities
        XCTAssertGreaterThan(genders.count, 5)
        XCTAssertGreaterThan(sexualities.count, 5)
        XCTAssertTrue(genders.allSatisfy { $0.showCount > 0 && !SearchIndex.unrecordedGenderSlugs.contains($0.slug) })
        XCTAssertTrue(sexualities.allSatisfy { $0.showCount > 0 && !SearchIndex.unrecordedSexualitySlugs.contains($0.slug) })
        for term in genders.prefix(3) {
            XCTAssertEqual(index.browse(filters: .init(characterGenders: [term.slug])).count, term.showCount, term.slug)
        }
        let airing = index.browse(filters: .init(airingNow: true))
        XCTAssertFalse(airing.isEmpty)
        XCTAssertTrue(airing.allSatisfy { $0.years.onAir == .yes })
    }
}
