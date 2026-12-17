import AppIntents
import XCTest
import GuideCore
@testable import QueerTVGuide

/// The Shortcuts and Siri actions, run here the way the system runs them:
/// an intent is filled in and performed inside the app. What each one may
/// do is open a screen. What it hands back is nothing.
///
/// These run the app's own code. They do not go through the system's
/// Shortcuts broker, so they do not show that Siri or the Shortcuts app
/// reaches the actions on a device.
@MainActor
final class CatalogIntentsTests: XCTestCase {
    private func catalog() async throws -> Snapshot {
        let model = AppModel.shared
        await model.loadInitial()
        return try XCTUnwrap(model.snapshot, "the bundled catalog did not load")
    }

    /// A show whose title no other show answers to, so a title lookup has
    /// one answer.
    private func showWithAnUnsharedTitle(in snapshot: Snapshot) throws -> Show {
        let show = snapshot.shows.first { candidate in
            ShareIntake.match(.init(text: candidate.title), in: snapshot) == .show(candidate.id, matchedBy: .title)
        }
        return try XCTUnwrap(show, "no show in the catalog is found by its own title")
    }

    func testOpenAShowOpensThatShowsScreen() async throws {
        let snapshot = try await catalog()
        let show = try XCTUnwrap(snapshot.shows.first)
        let intent = OpenShowIntent()
        intent.show = ShowEntity(show)
        _ = try await intent.perform()
        XCTAssertEqual(AppModel.shared.pendingRoute?.route, .show(show.id))
    }

    func testOpenACharacterOpensThatCharactersScreen() async throws {
        let snapshot = try await catalog()
        let character = try XCTUnwrap(snapshot.characters.first)
        let intent = OpenCharacterIntent()
        intent.character = CharacterEntity(character, in: snapshot)
        _ = try await intent.perform()
        XCTAssertEqual(AppModel.shared.pendingRoute?.route, .character(character.id))
    }

    func testLookUpASharedTitleOpensItsShow() async throws {
        let snapshot = try await catalog()
        let show = try showWithAnUnsharedTitle(in: snapshot)
        let intent = LookUpSharedTextIntent()
        intent.text = show.title
        _ = try await intent.perform()
        XCTAssertEqual(AppModel.shared.pendingRoute?.route, .show(show.id))
    }

    /// Text the catalog does not hold goes to Search as "not in the
    /// catalog", the same as a share.
    func testLookUpATitleNotInTheCatalogOpensSearch() async throws {
        _ = try await catalog()
        let intent = LookUpSharedTextIntent()
        intent.text = "Zzyzx Quay Nine"
        _ = try await intent.perform()
        XCTAssertEqual(AppModel.shared.pendingRoute?.route, .search(text: "Zzyzx Quay Nine", reason: .notInCatalog))
    }

    /// Every action opens the app, because the answer is only ever shown
    /// there, behind the reveal.
    func testEveryActionOpensTheApp() {
        XCTAssertTrue(OpenShowIntent.openAppWhenRun)
        XCTAssertTrue(OpenCharacterIntent.openAppWhenRun)
        XCTAssertTrue(LookUpSharedTextIntent.openAppWhenRun)
    }

    func testTwoShortcutsAreOfferedToSiri() {
        XCTAssertEqual(CatalogShortcuts.appShortcuts.count, 2)
    }

    /// What Shortcuts and Siri show for a show or a character is the
    /// catalog line Spotlight shows, which holds no death (`SpotlightCatalog`
    /// tests). A show with a recorded death reads the same with that record
    /// taken away.
    func testAnEntitySaysNothingTheRevealKeepsClosed() async throws {
        let snapshot = try await catalog()
        let died = try XCTUnwrap(snapshot.characters.first { $0.death.died == true }, "no recorded death in the catalog to check with")
        let entity = CharacterEntity(died, in: snapshot)
        let entry = SpotlightCatalog.entry(for: died, in: snapshot)
        XCTAssertEqual(entity.name, entry.title)
        XCTAssertEqual(entity.detail, entry.detail)
        for word in ["die", "dead", "death", "kill"] {
            XCTAssertFalse(entity.detail.localizedCaseInsensitiveContains(word), "\"\(entity.detail)\" reads as an answer")
        }
    }

    /// A name typed into Shortcuts finds catalog entries. Nothing is
    /// suggested before typing: a suggestion would have to come from what
    /// the person follows.
    func testQueriesFindByNameAndSuggestNothing() async throws {
        let snapshot = try await catalog()
        let show = try showWithAnUnsharedTitle(in: snapshot)
        let found = try await ShowQuery().entities(matching: show.title)
        XCTAssertTrue(found.contains { $0.id == show.id }, "\(show.title) is not found by its title")
        let byID = try await ShowQuery().entities(for: [show.id])
        XCTAssertEqual(byID.map(\.id), [show.id])
        let showSuggestions = try await ShowQuery().suggestedEntities()
        let characterSuggestions = try await CharacterQuery().suggestedEntities()
        XCTAssertTrue(showSuggestions.isEmpty)
        XCTAssertTrue(characterSuggestions.isEmpty)
    }
}
