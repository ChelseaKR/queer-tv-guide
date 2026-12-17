import Foundation

/// Where the app goes when it is opened from outside: the share sheet,
/// Spotlight, Shortcuts or Siri. Every route ends on a screen whose answer is
/// closed; a route carries an id or search words and nothing else.
public enum CatalogRoute: Equatable, Sendable, Hashable {
    case show(Show.ID)
    case character(Character.ID)
    /// Search with `text` filled in and `ShareIntake.note` above the results.
    case search(text: String, reason: ShareIntake.SearchReason)

    public init(_ outcome: ShareIntake.Outcome) {
        switch outcome {
        case .show(let id, _): self = .show(id)
        case .search(let text, let reason): self = .search(text: text, reason: reason)
        }
    }

    /// The route for an address of the app's own scheme
    /// (`ShareIntake.handoffURL`); `nil` for any other address.
    public static func route(forHandoff url: URL, in snapshot: Snapshot) -> CatalogRoute? {
        guard let shared = ShareIntake.shared(fromHandoff: url) else { return nil }
        return CatalogRoute(ShareIntake.match(shared, in: snapshot))
    }

    /// `self` if the snapshot still has the record; `nil` for a show or
    /// character it no longer lists (an old Spotlight entry, a shortcut made
    /// before a refresh).
    public func resolved(in snapshot: Snapshot) -> CatalogRoute? {
        switch self {
        case .show(let id): return snapshot.show(id: id) == nil ? nil : self
        case .character(let id): return snapshot.character(id: id) == nil ? nil : self
        case .search: return self
        }
    }
}

/// The catalog as Spotlight lists it on this device: every show and every
/// character in the snapshot, by name.
///
/// Built from the snapshot alone. It takes no favorites, no search history
/// and nothing else a person does in the app, so nothing a person follows can
/// reach the system index (DECISIONS 0063), and an entry holds nothing the
/// reveal keeps closed: no death record, no trope and no cliché.
public enum SpotlightCatalog {
    public struct Entry: Equatable, Sendable {
        /// "show:<id>" or "character:<id>"; `route(forIdentifier:)` reads it back.
        public let identifier: String
        public let title: String
        public let detail: String
        public let otherNames: [String]
    }

    static let showPrefix = "show:"
    static let characterPrefix = "character:"

    public static func entries(for snapshot: Snapshot) -> [Entry] {
        snapshot.shows.map(entry(for:)) + snapshot.characters.map { entry(for: $0, in: snapshot) }
    }

    /// "TV show · 2016 – 2021 · Syfy". Years and networks only when recorded.
    public static func entry(for show: Show) -> Entry {
        var parts = ["TV show"]
        if let years = years(show.years) { parts.append(years) }
        if !show.networks.isEmpty { parts.append(show.networks.map(\.name).joined(separator: ", ")) }
        return Entry(
            identifier: showPrefix + show.id,
            title: show.title,
            detail: parts.joined(separator: " · "),
            otherNames: show.alternateNames.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        )
    }

    /// "Character in Wynonna Earp · Played by Katherine Barrell".
    public static func entry(for character: Character, in snapshot: Snapshot) -> Entry {
        var titles: [String] = []
        for link in character.shows {
            if let title = snapshot.show(id: link.showID)?.title, !titles.contains(title) { titles.append(title) }
        }
        var parts: [String] = []
        switch titles.count {
        case 0: parts.append("Character")
        case 1: parts.append("Character in \(titles[0])")
        case 2: parts.append("Character in \(titles[0]) and \(titles[1])")
        default: parts.append("Character in \(titles[0]), \(titles[1]) and \(titles.count - 2) more")
        }
        if let playedBy = Presentation.playedBy(character.actors) { parts.append(playedBy) }
        return Entry(identifier: characterPrefix + character.id, title: character.name, detail: parts.joined(separator: " · "), otherNames: [])
    }

    /// A start year alone when the end is not recorded: Spotlight's one line
    /// has no room to say which kind of "not recorded" it is, so it says
    /// nothing instead of "present".
    private static func years(_ years: Years) -> String? {
        guard let start = years.start else { return nil }
        if let end = years.end { return start == end ? "\(start)" : "\(start) – \(end)" }
        return years.onAir == .yes ? "\(start) – present" : "\(start)"
    }

    public static func route(forIdentifier identifier: String) -> CatalogRoute? {
        if identifier.hasPrefix(showPrefix) { return .show(String(identifier.dropFirst(showPrefix.count))) }
        if identifier.hasPrefix(characterPrefix) { return .character(String(identifier.dropFirst(characterPrefix.count))) }
        return nil
    }
}
