import SwiftUI
import GuideCore

struct SearchView: View {
    @Environment(AppModel.self) private var model
    @State private var query = ""
    @State private var filters = SearchIndex.Filters()
    @State private var showingFilters = false
    /// The hits for `results.key`, worked out off the main thread so typing
    /// never waits on a pass over ~9,600 shows and characters.
    @State private var results = Results()
    /// The show or character a share, Spotlight or a shortcut asked for.
    @State private var opened: Opened?
    /// Recreates the navigation stack, so a screen asked for from outside
    /// opens on top of Search itself and not on whatever was open.
    @State private var stackID = UUID()
    /// What Search says after a share it could not open as a show, kept
    /// while the Search field still holds the shared title.
    @State private var shareNote: ShareNote?

    enum Opened: Hashable {
        case show(Show.ID)
        case character(Character.ID)
    }

    struct ShareNote: Equatable {
        let text: String
        let reason: ShareIntake.SearchReason
    }

    /// What the hits depend on. A change starts a new pass and cancels the
    /// one before it.
    struct Key: Equatable {
        var query: String
        var filters: SearchIndex.Filters
        var generatedAt: Date?
    }

    struct Results {
        var key: Key?
        var hits: [SearchIndex.Hit] = []
        var totalCount: Int = 0
    }

    private var trimmedQuery: String { query.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var key: Key { Key(query: trimmedQuery, filters: filters, generatedAt: model.snapshot?.generatedAt) }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Search")
                .searchable(text: $query, prompt: "Shows, characters, actors")
                // What someone looks up here stays out of the keyboard's
                // learned words and its suggestions in other apps.
                .autocorrectionDisabled()
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) { filterButton }
                }
                .sheet(isPresented: $showingFilters) {
                    if let index = model.searchIndex {
                        SearchFiltersView(filters: $filters, index: index)
                    }
                }
                .task(id: key) { await updateResults(for: key) }
                .navigationDestination(item: $opened) { opened in
                    switch opened {
                    case .show(let id): ShowDetailView(showID: id)
                    case .character(let id): CharacterDetailView(characterID: id)
                    }
                }
        }
        .id(stackID)
        .onChange(of: model.pendingRoute, initial: true) { _, pending in
            if let pending { show(pending) }
        }
        // The note is about the shared title: once the field holds
        // something else, it no longer applies.
        .onChange(of: trimmedQuery) { _, now in
            if let shareNote, shareNote.text != now { self.shareNote = nil }
        }
    }

    /// Shows a screen asked for from outside the app, always from Search's
    /// own first screen, and always with the answer closed: the show and
    /// character screens build their reveal closed and nothing here opens it.
    private func show(_ pending: AppModel.PendingRoute) {
        showingFilters = false
        stackID = UUID()
        switch pending.route {
        case .show(let id):
            opened = .show(id)
        case .character(let id):
            opened = .character(id)
        case .search(let text, let reason):
            opened = nil
            // The whole catalog is searched: a filter left on would hide
            // the show the person came for.
            filters = SearchIndex.Filters()
            query = text
            shareNote = ShareNote(text: text, reason: reason)
        }
        model.routeShown(pending)
    }

    @ViewBuilder
    private var content: some View {
        if model.loadState == .loaded, let snapshot = model.snapshot {
            resultsList(snapshot: snapshot)
        } else {
            CatalogNotReady(loadState: model.loadState)
        }
    }

    private func updateResults(for key: Key) async {
        guard let index = model.searchIndex else { return }
        let searchResults = await Task.detached(priority: .userInitiated) {
            key.query.isEmpty
                ? SearchIndex.SearchResults(hits: index.browse(filters: key.filters).map { .show($0) }, totalCount: 0)
                : index.search(key.query, filters: key.filters)
        }.value
        guard !Task.isCancelled else { return }
        results = Results(key: key, hits: searchResults.hits, totalCount: searchResults.totalCount)
    }

    @ViewBuilder
    private func resultsList(snapshot: Snapshot) -> some View {
        let hits = results.hits
        let totalCount = results.totalCount
        let isCapped = totalCount > hits.count
        let settled = results.key == key
        List {
            // DG-04: data past its SLA, or of unknown age, says so above
            // everything it could be wrong about.
            if let warning = model.freshnessWarning(for: snapshot) {
                Section {
                    DataFreshnessBanner(warning: warning)
                }
            }
            if let shareNote {
                Section {
                    Text(ShareIntake.note(for: shareNote.reason, text: shareNote.text))
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("share-note")
                }
            }
            if !filters.isEmpty {
                Section {
                    activeFiltersRow(count: settled ? hits.count : nil, isCapped: settled && isCapped)
                }
            }
            if settled, hits.isEmpty {
                Section {
                    emptyState
                }
                .listRowSeparator(.hidden)
            } else {
                if settled && isCapped {
                    Section {
                        // `.subdued`, not `.secondary`: the system gray is
                        // 3.4:1 on white (AccessibleStyle.swift), and this
                        // was the one text left in it.
                        Text("Showing the first \(hits.count) of \(totalCount.formatted()) matches. Type more to narrow them.")
                            .font(.subheadline)
                            .foregroundStyle(.subdued)
                            .accessibilityLabel("Showing the first \(hits.count) of \(totalCount.formatted()) matches")
                            .accessibilityIdentifier("search-capped-note")
                    }
                }
                Section {
                    ForEach(hits) { hit in
                        hitRow(hit, snapshot: snapshot)
                    }
                }
            }
            Section {
                DataStatusFooter(snapshot: snapshot)
            }
        }
        .listStyle(.plain)
        .refreshable { await model.refresh() }
    }

    /// Above the results while any filter is on: how many there are, and a
    /// way to change or clear the filters without hunting for the button.
    private func activeFiltersRow(count: Int?, isCapped: Bool) -> some View {
        HStack(spacing: 12) {
            Button {
                showingFilters = true
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(Self.filterSummary(filters.activeCount))
                        .font(.subheadline.weight(.semibold))
                    if let count {
                        Text(trimmedQuery.isEmpty ? Self.showCount(count) : Self.matchCount(count, isCapped: isCapped))
                            .font(.subheadline)
                            .foregroundStyle(.subdued)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            // Two buttons in one list row: without their own styles, a tap
            // anywhere in the row would fire both.
            .buttonStyle(.borderless)
            .accessibilityHint("Opens the filters")
            Button("Clear") { filters = SearchIndex.Filters() }
                .buttonStyle(.bordered)
                .accessibilityLabel("Clear filters")
                .accessibilityInputLabels(["Clear", "Clear filters"])
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        let q = trimmedQuery
        if q.isEmpty {
            EmptyState(
                title: "No shows match these filters",
                systemImage: "line.3.horizontal.decrease.circle",
                message: "Turn a filter off to see more."
            )
            Button("Clear filters") { filters = SearchIndex.Filters() }
                .buttonStyle(.bordered)
                .frame(maxWidth: .infinity)
        } else if !filters.isEmpty {
            EmptyState(
                title: "No matches with these filters",
                systemImage: "magnifyingglass",
                message: "Nothing matches \u{201c}\(q)\u{201d} with \(Self.filterSummary(filters.activeCount).lowercased())."
            )
            Button("Search without filters") { filters = SearchIndex.Filters() }
                .buttonStyle(.bordered)
                .frame(maxWidth: .infinity)
        } else {
            EmptyState(
                title: "No matches",
                systemImage: "magnifyingglass",
                message: "Nothing in this snapshot matches \u{201c}\(q)\u{201d}. Try part of a title, a character's name, an actor or a network."
            )
        }
    }

    static func filterSummary(_ active: Int) -> String {
        active == 1 ? "1 filter on" : "\(active) filters on"
    }

    static func showCount(_ count: Int) -> String {
        count == 1 ? "1 show" : "\(count.formatted()) shows"
    }

    /// "Top 50 matches" only when search held matches back (the note above
    /// the rows then says how many there are). Exactly 50 matches is "50
    /// matches": "Top" there implied more that were not shown.
    static func matchCount(_ count: Int, isCapped: Bool) -> String {
        if count == 1 { return "1 match" }
        return isCapped ? "Top \(count) matches" : "\(count) matches"
    }

    @ViewBuilder
    private func hitRow(_ hit: SearchIndex.Hit, snapshot: Snapshot) -> some View {
        switch hit {
        case .show(let show):
            NavigationLink {
                ShowDetailView(showID: show.id)
            } label: {
                ShowRow(show: show)
            }
        case .character(let character):
            NavigationLink {
                CharacterDetailView(characterID: character.id)
            } label: {
                CharacterRow(character: character, snapshot: snapshot)
            }
        }
    }

    private var filterButton: some View {
        Button {
            showingFilters = true
        } label: {
            Label("Filter", systemImage: filters.isEmpty ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill")
        }
        .disabled(model.searchIndex == nil)
        .accessibilityLabel(filters.isEmpty ? "Filter" : "Filter (\(Self.filterSummary(filters.activeCount)))")
    }
}
