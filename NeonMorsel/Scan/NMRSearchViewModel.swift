import Combine
import Foundation
import OrderedCollections

@MainActor
final class NMRSearchViewModel: ObservableObject {
    @Published var query = ""
    @Published private(set) var rows: [NMRFuelCard] = NMRArcadeShelf.tiles
    @Published private(set) var busy = false
    @Published private(set) var fault: String?

    private let catalog: NMRCatalogClient

    init(catalog: NMRCatalogClient) {
        self.catalog = catalog
    }

    func hunt() {
        let phrase = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if phrase.isEmpty {
            rows = NMRArcadeShelf.tiles
            fault = nil
            return
        }
        busy = true
        fault = nil
        Task { [weak self] in
            guard let self else { return }
            do {
                let remote = try await catalog.hunt(phrase: phrase)
                var seen = OrderedSet<String>()
                var merged: [NMRFuelCard] = []
                let shelfHits = NMRArcadeShelf.tiles.filter {
                    $0.title.localizedCaseInsensitiveContains(phrase) || $0.brand.localizedCaseInsensitiveContains(phrase)
                }
                for card in shelfHits + remote {
                    if seen.append(card.sku).inserted {
                        merged.append(card)
                    }
                }
                self.rows = merged
                self.busy = false
                if merged.isEmpty { self.fault = "No tiles in this hunt." }
            } catch {
                self.busy = false
                self.fault = "Hunt failed. Local shelf still ready."
                self.rows = NMRArcadeShelf.tiles
            }
        }
    }
}
