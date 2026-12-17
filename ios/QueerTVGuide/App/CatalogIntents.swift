import AppIntents
import GuideCore

// Shortcuts and Siri: open a show or a character.
//
// Both actions open the app on the record's own screen, where the answer is
// closed until it is tapped. Neither returns a value, a dialog or a snippet,
// and an entity's two lines are the catalog's name and facts line
// (`SpotlightCatalog`), so nothing sealed is spoken by Siri or shown in
// Shortcuts. The catalog is read on the device; nothing is asked of a server.

/// The catalog, for the system's entity lookups. An intent can run before
/// any screen exists, so this waits for the same first load the app does.
@MainActor
private func loadedCatalog() async -> (snapshot: Snapshot, index: SearchIndex)? {
    let model = AppModel.shared
    await model.loadInitial()
    guard let snapshot = model.snapshot, let index = model.searchIndex else { return nil }
    return (snapshot, index)
}

struct ShowEntity: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation { "Show" }
    static var defaultQuery: ShowQuery { ShowQuery() }

    let id: String
    let title: String
    let detail: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(title)", subtitle: "\(detail)")
    }

    init(_ show: Show) {
        let entry = SpotlightCatalog.entry(for: show)
        id = show.id
        title = entry.title
        detail = entry.detail
    }
}

struct ShowQuery: EntityStringQuery {
    static let limit = 20

    func entities(for identifiers: [String]) async throws -> [ShowEntity] {
        guard let catalog = await loadedCatalog() else { return [] }
        return identifiers.compactMap { catalog.snapshot.show(id: $0) }.map(ShowEntity.init)
    }

    func entities(matching string: String) async throws -> [ShowEntity] {
        guard let catalog = await loadedCatalog() else { return [] }
        return catalog.index.search(string, limit: 200).hits.compactMap { hit -> ShowEntity? in
            if case .show(let show) = hit { return ShowEntity(show) }
            return nil
        }.prefix(Self.limit).map { $0 }
    }

    /// Nothing is suggested: a list here would have to be chosen from what
    /// the person follows or opens, and that stays in the app.
    func suggestedEntities() async throws -> [ShowEntity] { [] }
}

struct CharacterEntity: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation { "Character" }
    static var defaultQuery: CharacterQuery { CharacterQuery() }

    let id: String
    let name: String
    let detail: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", subtitle: "\(detail)")
    }

    init(_ character: Character, in snapshot: Snapshot) {
        let entry = SpotlightCatalog.entry(for: character, in: snapshot)
        id = character.id
        name = entry.title
        detail = entry.detail
    }
}

struct CharacterQuery: EntityStringQuery {
    func entities(for identifiers: [String]) async throws -> [CharacterEntity] {
        guard let catalog = await loadedCatalog() else { return [] }
        return identifiers.compactMap { catalog.snapshot.character(id: $0) }.map { CharacterEntity($0, in: catalog.snapshot) }
    }

    func entities(matching string: String) async throws -> [CharacterEntity] {
        guard let catalog = await loadedCatalog() else { return [] }
        return catalog.index.search(string, limit: 200).hits.compactMap { hit -> CharacterEntity? in
            if case .character(let character) = hit { return CharacterEntity(character, in: catalog.snapshot) }
            return nil
        }.prefix(ShowQuery.limit).map { $0 }
    }

    func suggestedEntities() async throws -> [CharacterEntity] { [] }
}

struct OpenShowIntent: AppIntent {
    static var title: LocalizedStringResource { "Open a Show" }
    static var description: IntentDescription {
        IntentDescription("Opens a show\u{2019}s screen in the app. The answer to \u{201c}do any queer characters die?\u{201d} stays closed until you tap it there.")
    }
    static var openAppWhenRun: Bool { true }

    @Parameter(title: "Show", requestValueDialog: "Which show?")
    var show: ShowEntity

    static var parameterSummary: some ParameterSummary {
        Summary("Open \(\.$show)")
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        await AppModel.shared.loadInitial()
        AppModel.shared.open(.show(show.id))
        return .result()
    }
}

struct OpenCharacterIntent: AppIntent {
    static var title: LocalizedStringResource { "Open a Character" }
    static var description: IntentDescription {
        IntentDescription("Opens a character\u{2019}s screen in the app. The answer to whether the character dies stays closed until you tap it there.")
    }
    static var openAppWhenRun: Bool { true }

    @Parameter(title: "Character", requestValueDialog: "Which character?")
    var character: CharacterEntity

    static var parameterSummary: some ParameterSummary {
        Summary("Open \(\.$character)")
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        await AppModel.shared.loadInitial()
        AppModel.shared.open(.character(character.id))
        return .result()
    }
}

/// A link or a title from another app, for a shortcut that takes what the
/// share sheet hands it. The same matching as the share extension
/// (`ShareIntake`); the text is read and dropped.
struct LookUpSharedTextIntent: AppIntent {
    static var title: LocalizedStringResource { "Look Up a Shared Link or Title" }
    static var description: IntentDescription {
        IntentDescription("Finds the show a link or a title is about and opens its screen, with the answer closed. A show that is not in the catalog opens Search with the title filled in. The link is read on this device and not kept.")
    }
    static var openAppWhenRun: Bool { true }

    @Parameter(title: "Link or Title", requestValueDialog: "Which link or title?")
    var text: String

    static var parameterSummary: some ParameterSummary {
        Summary("Look up \(\.$text)")
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        let model = AppModel.shared
        await model.loadInitial()
        if let snapshot = model.snapshot {
            model.open(CatalogRoute(ShareIntake.match(.init(text: text), in: snapshot)))
        }
        return .result()
    }
}

struct CatalogShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: OpenShowIntent(),
            phrases: [
                "Look up a show in \(.applicationName)",
                "Open a show in \(.applicationName)",
                "Does she die in \(.applicationName)",
            ],
            shortTitle: "Look Up a Show",
            systemImageName: "tv"
        )
        AppShortcut(
            intent: OpenCharacterIntent(),
            phrases: [
                "Look up a character in \(.applicationName)",
                "Open a character in \(.applicationName)",
            ],
            shortTitle: "Look Up a Character",
            systemImageName: "person"
        )
    }
}
