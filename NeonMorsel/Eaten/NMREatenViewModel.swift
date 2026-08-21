import Combine
import Foundation

@MainActor
final class NMREatenViewModel: ObservableObject {
    @Published private(set) var sections: [(slot: NMRSlot, rows: [NMRBiteSnapshot])] = []
    @Published private(set) var isEmpty = true

    private let store: NMRMealWriting
    private let dayKey: String

    init(store: NMRMealWriting, dayKey: String = NMRDayStamp.today) {
        self.store = store
        self.dayKey = dayKey
        reload()
    }

    func reload() {
        let morsels = store.loggedMorsels(dayKey: dayKey)
        sections = NMRSlot.allCases.compactMap { slot in
            let rows = morsels.filter { $0.slot == slot }
            return rows.isEmpty ? nil : (slot, rows)
        }
        isEmpty = morsels.isEmpty
    }

    func drop(id: UUID) {
        store.deleteLogged(id: id)
        reload()
        NotificationCenter.default.post(name: .nmrArcadeMutated, object: nil)
    }
}
