import Foundation

/// Sharing to the app from another app's share sheet: which show, if any, a shared link
/// or line of text is about.
///
/// A pure function over the snapshot. Nothing here makes a request, opens the
/// shared link or keeps it: the caller reads the outcome and lets the input
/// go. The rules, in order:
///
/// 1. An IMDb title id in a shared imdb.com link matches the show whose
///    `external_ids.imdb` is exactly that id.
/// 2. A Netflix title id in a shared netflix.com link matches the show one of
///    whose `watch_links` holds that id.
/// 3. Otherwise the shared text's title is compared, folded as Search folds
///    it, with each show's `title` and `alternate_names`. Whole names only:
///    a title that merely looks like another is not a match.
///
/// Whenever a rule finds more than one show (two records with one IMDb id,
/// "Shameless (UK)" and "Shameless (US)" for a shared "Shameless"), the
/// person picks from Search; the app does not guess. And when nothing
/// matches, the outcome says only that the show is not in the catalog. It
/// never says anything about the show itself: LezWatch.TV not listing a show
/// is not a statement that it has no queer characters.
public enum ShareIntake {
    /// What the share sheet handed over. The links and the text are read and
    /// dropped; neither is stored or sent anywhere.
    public struct Shared: Equatable, Sendable {
        public var urls: [URL]
        public var text: String?

        public init(urls: [URL] = [], text: String? = nil) {
            self.urls = urls
            self.text = text
        }
    }

    public enum Basis: Equatable, Sendable {
        case imdbID
        case netflixID
        case title
    }

    public enum SearchReason: String, Equatable, Sendable {
        /// Nothing in the catalog carries this id or this title.
        case notInCatalog
        /// More than one show does; the person picks.
        case severalShows
        /// The link carried no id the catalog knows and no title to read.
        case nothingToRead
    }

    public enum Outcome: Equatable, Sendable {
        /// Open this show, with the answer closed.
        case show(Show.ID, matchedBy: Basis)
        /// Open Search with `text` filled in, and say why.
        case search(text: String, reason: SearchReason)
    }

    /// Longest input read. A share sheet can hand over a whole page of text;
    /// a title is in its first lines.
    static let maximumTextLength = 2_000
    /// Longest text put into the Search field.
    static let maximumSearchTextLength = 80

    public static func match(_ shared: Shared, in snapshot: Snapshot) -> Outcome {
        match(shared, in: Catalog(snapshot))
    }

    /// The snapshot's shows under each id and name a share can carry. Built
    /// in one pass; build it once to match many shares.
    public struct Catalog: Sendable {
        fileprivate var byIMDbID: [String: [Show]] = [:]
        fileprivate var byNetflixID: [String: [Show]] = [:]
        fileprivate var byName: [String: [Show]] = [:]

        public init(_ snapshot: Snapshot) {
            for show in snapshot.shows {
                if let id = show.externalIDs.imdb?.lowercased() { byIMDbID[id, default: []].append(show) }
                for id in Set(show.watchLinks.compactMap({ ShareIntake.netflixTitleID(in: $0.url) })) {
                    byNetflixID[id, default: []].append(show)
                }
                // The title, the title without a bracketed ending, and each
                // other title likewise. A shared "Shameless" therefore finds
                // both "Shameless (UK)" and "Shameless (US)", and the person
                // picks.
                var names = Set<String>()
                for name in [show.title] + show.alternateNames {
                    names.insert(SearchIndex.fold(name))
                    names.insert(SearchIndex.fold(ShareIntake.baseName(name)))
                }
                for name in names where !name.isEmpty {
                    byName[name, default: []].append(show)
                }
            }
        }

        fileprivate func shows(named candidate: String) -> [Show] {
            byName[SearchIndex.fold(candidate)] ?? []
        }
    }

    public static func match(_ shared: Shared, in catalog: Catalog) -> Outcome {
        let text = String((shared.text ?? "").prefix(maximumTextLength))
        let urls = shared.urls + linksIn(text)

        // 1. IMDb id, exactly.
        let imdbIDs = urls.compactMap(imdbTitleID)
        if !imdbIDs.isEmpty {
            let found = unique(imdbIDs.flatMap { catalog.byIMDbID[$0] ?? [] })
            if let outcome = outcome(for: found, basis: .imdbID) { return outcome }
        }

        // 2. Netflix title id, against the ids in where-to-watch links.
        let netflixIDs = urls.compactMap(netflixTitleID)
        if !netflixIDs.isEmpty {
            let found = unique(netflixIDs.flatMap { catalog.byNetflixID[$0] ?? [] })
            if let outcome = outcome(for: found, basis: .netflixID) { return outcome }
        }

        // 3. The title, whole and folded.
        let candidates = titleCandidates(text: text, urls: urls)
        for candidate in candidates {
            let found = catalog.shows(named: candidate)
            if let outcome = outcome(for: found, basis: .title, searchText: candidate) { return outcome }
        }
        guard let first = candidates.first else {
            return .search(text: "", reason: .nothingToRead)
        }
        return .search(text: searchText(first), reason: .notInCatalog)
    }

    private static func unique(_ shows: [Show]) -> [Show] {
        var seen = Set<Show.ID>()
        return shows.filter { seen.insert($0.id).inserted }
    }

    /// One show: open it. Several: Search, with a title to look for. None: `nil`,
    /// so the next rule runs.
    private static func outcome(for shows: [Show], basis: Basis, searchText text: String? = nil) -> Outcome? {
        guard let first = shows.first else { return nil }
        if shows.count == 1 { return .show(first.id, matchedBy: basis) }
        return .search(text: searchText(text ?? baseName(first.title)), reason: .severalShows)
    }

    private static func searchText(_ text: String) -> String {
        String(text.prefix(maximumSearchTextLength)).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: Ids in links

    private static func host(_ url: URL, is domain: String) -> Bool {
        guard let scheme = url.scheme?.lowercased(), scheme == "https" || scheme == "http",
              let host = url.host?.lowercased() else { return false }
        return host == domain || host.hasSuffix("." + domain)
    }

    /// "tt4878326" from an imdb.com title link; `nil` for any other link.
    static func imdbTitleID(in url: URL) -> String? {
        guard host(url, is: "imdb.com") else { return nil }
        let parts = url.pathComponents
        guard let index = parts.firstIndex(where: { $0.lowercased() == "title" }), index + 1 < parts.count else { return nil }
        let id = parts[index + 1].lowercased()
        guard id.hasPrefix("tt"), (9...12).contains(id.count), id.dropFirst(2).allSatisfy(\.isASCIIDigit) else { return nil }
        return id
    }

    /// "81059939" from a netflix.com link: the number after `/title/` or
    /// `/watch/` (any letter case, with or without a country in front), or a
    /// browse link's `jbv` value. `nil` for any other link.
    static func netflixTitleID(in url: URL) -> String? {
        guard host(url, is: "netflix.com") else { return nil }
        let parts = url.pathComponents
        for (index, part) in parts.enumerated() where ["title", "watch"].contains(part.lowercased()) && index + 1 < parts.count {
            let id = parts[index + 1]
            if isNumericID(id) { return id }
        }
        let query = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        if let id = query.first(where: { $0.name == "jbv" })?.value, isNumericID(id) { return id }
        return nil
    }

    private static func isNumericID(_ value: String) -> Bool {
        (1...12).contains(value.count) && value.allSatisfy(\.isASCIIDigit)
    }

    // MARK: Links and titles in text

    private static let linkPattern = try! NSRegularExpression(pattern: #"https?:/{2}[^\s<>"”’)\]]+"#, options: [.caseInsensitive])
    private static let quotedPattern = try! NSRegularExpression(pattern: #"[“"]([^“”"]{1,120})[”"]"#)
    private static let trailingParenthetical = try! NSRegularExpression(pattern: #"\s*[(\[][^()\[\]]*[)\]]\s*$"#)

    private static func matches(_ pattern: NSRegularExpression, in text: String, group: Int = 0) -> [String] {
        pattern.matches(in: text, range: NSRange(text.startIndex..., in: text)).compactMap { match in
            Range(match.range(at: group), in: text).map { String(text[$0]) }
        }
    }

    /// Web links written out in `text`.
    static func linksIn(_ text: String) -> [URL] {
        matches(linkPattern, in: text).compactMap { raw in
            URL(string: raw.trimmingCharacters(in: CharacterSet(charactersIn: ".,;:!?")))
        }
    }

    private static func withoutLinks(_ text: String) -> String {
        linkPattern.stringByReplacingMatches(in: text, range: NSRange(text.startIndex..., in: text), withTemplate: " ")
    }

    /// "Charmed" for "Charmed (2018)"; the name itself when it has no
    /// bracketed ending, or is nothing but one.
    static func baseName(_ name: String) -> String {
        var out = name
        while true {
            let range = NSRange(out.startIndex..., in: out)
            let stripped = trailingParenthetical.stringByReplacingMatches(in: out, range: range, withTemplate: "")
            if stripped == out || stripped.trimmingCharacters(in: .whitespaces).isEmpty { return out.trimmingCharacters(in: .whitespaces) }
            out = stripped
        }
    }

    private static let leadIns = ["check out ", "watch ", "i'm watching ", "i’m watching "]
    private static let trailers = [" on netflix", " on imdb"]
    private static let separators = [" | ", " - ", " – ", " — ", " · "]

    /// What might be the title, most likely first: anything in quotation
    /// marks, then each line of the text and each part of a line around a
    /// " | " or " - " (a page title's "Show - IMDb"), with "Watch", "Check
    /// out" and "on Netflix" taken off, each with and without a bracketed
    /// ending, and last the words of each link's final path part
    /// (".../wiki/Wynonna_Earp"). The exact text comes before any trimmed
    /// form of it, so a show really called "Watch …" is found as itself.
    static func titleCandidates(text: String, urls: [URL]) -> [String] {
        let plain = withoutLinks(text)
        var raw: [String] = matches(quotedPattern, in: plain, group: 1)
        for line in plain.components(separatedBy: .newlines) {
            raw.append(line)
            var parts = [line]
            for separator in separators {
                parts = parts.flatMap { $0.components(separatedBy: separator) }
            }
            if parts.count > 1 { raw += parts }
        }
        for url in urls where imdbTitleID(in: url) == nil && netflixTitleID(in: url) == nil {
            let last = url.deletingPathExtension().lastPathComponent
            if last != "/", !last.allSatisfy(\.isASCIIDigit) {
                raw.append(last.replacingOccurrences(of: "_", with: " ").replacingOccurrences(of: "-", with: " "))
            }
        }

        var out: [String] = []
        var seen = Set<String>()
        func add(_ value: String) {
            let trimmed = value.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: "“”\"")))
            let folded = SearchIndex.fold(trimmed)
            guard !folded.isEmpty, seen.insert(folded).inserted else { return }
            out.append(trimmed)
        }
        for value in raw {
            add(value)
            var trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
            for lead in leadIns where trimmed.lowercased().hasPrefix(lead) {
                trimmed = String(trimmed.dropFirst(lead.count))
            }
            for trailer in trailers where trimmed.lowercased().hasSuffix(trailer) {
                trimmed = String(trimmed.dropLast(trailer.count))
            }
            add(trimmed)
            add(baseName(trimmed))
        }
        return out
    }
}

private extension Swift.Character {
    var isASCIIDigit: Bool { isASCII && isNumber }
}

// MARK: - The hand-over from the share extension to the app

extension ShareIntake {
    /// The app's own address scheme. The share extension has no catalog; it
    /// passes what it was given to the app in one address of this scheme,
    /// which exists only on the device.
    public static let handoffScheme = "queerframe"
    static let handoffHost = "share"

    /// `queerframe://share?u=<link>&t=<text>`; `nil` when there is nothing
    /// to pass on.
    public static func handoffURL(for shared: Shared) -> URL? {
        let text = shared.text.map { String($0.prefix(maximumTextLength)) }?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let links = shared.urls.prefix(4).map(\.absoluteString).filter { $0.count <= maximumTextLength }
        guard !links.isEmpty || !text.isEmpty else { return nil }
        var parts = URLComponents()
        parts.scheme = handoffScheme
        parts.host = handoffHost
        parts.queryItems = links.map { URLQueryItem(name: "u", value: $0) } + (text.isEmpty ? [] : [URLQueryItem(name: "t", value: text)])
        return parts.url
    }

    /// The reverse. Any app or page can open an address of this scheme, so
    /// everything in it is read as untrusted text: it can only choose a show
    /// to open with its answer closed, or words to put in the Search field.
    /// `nil` for any other address.
    public static func shared(fromHandoff url: URL) -> Shared? {
        guard url.scheme?.lowercased() == handoffScheme, url.host?.lowercased() == handoffHost,
              let parts = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return nil }
        let items = parts.queryItems ?? []
        let links = items.filter { $0.name == "u" }.prefix(4)
            .compactMap(\.value).filter { $0.count <= maximumTextLength }
            .compactMap(URL.init(string:))
            .filter { ["http", "https"].contains($0.scheme?.lowercased() ?? "") }
        let text = items.first { $0.name == "t" }?.value.map { String($0.prefix(maximumTextLength)) }
        return Shared(urls: Array(links), text: text)
    }

    /// What Search says above its results after a share it could not open as
    /// a show. Never a statement about the show: the catalog not listing it
    /// is all the app knows.
    public static func note(for reason: SearchReason, text: String) -> String {
        switch reason {
        case .notInCatalog:
            return "\u{201c}\(text)\u{201d} is not in the catalog. LezWatch.TV has no record for it, which says nothing about the show itself."
        case .severalShows:
            return "More than one show in the catalog goes by \u{201c}\(text)\u{201d}. Pick the one you mean."
        case .nothingToRead:
            return "That link carried no title to look up. Type the show\u{2019}s name to search."
        }
    }
}
