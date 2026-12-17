import CoreSpotlight
import GuideCore
import UniformTypeIdentifiers

/// Lists the catalog's shows and characters in Spotlight, so a name typed on
/// the Home Screen opens its screen here.
///
/// On this device only: Core Spotlight's index is local, and no entry is
/// offered to any shared or public index. The entries are the catalog and
/// nothing else (`SpotlightCatalog` is built from the data file alone), so
/// what a person stars, searches for or opens never reaches the system
/// index, and no entry holds anything the reveal keeps closed.
enum SpotlightIndexer {
    private static let indexName = "catalog"
    private static let domain = "catalog"
    private static let batchSize = 500

    /// Brings Spotlight in step with `snapshot`. Does nothing when the index
    /// already holds this data file (its digest is kept with the index
    /// itself), so a launch with unchanged data costs one read. A failure is
    /// silent: Search in the app is unaffected, and the next launch tries
    /// again.
    static func index(_ snapshot: Snapshot?) async {
        guard let snapshot, CSSearchableIndex.isIndexingAvailable() else { return }
        let index = CSSearchableIndex(name: indexName)
        let state = Data(snapshot.contentDigest.utf8)
        if let current = try? await index.fetchLastClientState(), current == state { return }
        let entries = await Task.detached(priority: .utility) {
            SpotlightCatalog.entries(for: snapshot)
        }.value
        do {
            index.beginBatch()
            // Everything from the last data file goes first, so a show or
            // character the catalog no longer lists does not linger.
            try await index.deleteSearchableItems(withDomainIdentifiers: [domain])
            var start = 0
            while start < entries.count {
                let end = min(start + batchSize, entries.count)
                try await index.indexSearchableItems(entries[start..<end].map(item))
                start = end
            }
            try await index.endBatch(withClientState: state)
        } catch {
            // Not shown and not recorded.
        }
    }

    private static func item(_ entry: SpotlightCatalog.Entry) -> CSSearchableItem {
        let attributes = CSSearchableItemAttributeSet(contentType: .content)
        attributes.title = entry.title
        attributes.contentDescription = entry.detail
        if !entry.otherNames.isEmpty { attributes.alternateNames = entry.otherNames }
        let item = CSSearchableItem(uniqueIdentifier: entry.identifier, domainIdentifier: domain, attributeSet: attributes)
        // The default is a month. The catalog is still the catalog after
        // that, and an entry that lapsed would not come back until the data
        // file next changed.
        item.expirationDate = .distantFuture
        return item
    }
}
