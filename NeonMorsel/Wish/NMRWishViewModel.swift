import Combine
import Foundation
import OrderedCollections

@MainActor
final class NMRWishViewModel: ObservableObject {
    @Published private(set) var rows: [NMRFuelCard] = []
    @Published private(set) var isEmpty = true

    private let store: NMRMealWriting

    init(store: NMRMealWriting) {
        self.store = store
        reload()
    }

    func reload() {
        var unique = OrderedSet<String>()
        var cards: [NMRFuelCard] = []
        for card in store.wishMorsels() {
            if unique.append(card.sku).inserted {
                cards.append(card)
            }
        }
        rows = cards
        isEmpty = cards.isEmpty
    }

    func drop(sku: String) {
        store.deleteWish(sku: sku)
        reload()
        NotificationCenter.default.post(name: .nmrArcadeMutated, object: nil)
    }
}
