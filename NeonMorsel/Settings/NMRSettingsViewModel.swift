import Combine
import Foundation

@MainActor
final class NMRSettingsViewModel: ObservableObject {
    @Published private(set) var xp: Int = 0
    @Published private(set) var streak: Int = 0
    @Published private(set) var badges: [String] = []
    @Published private(set) var goals: NMRFuelGoals = .arcadeDefault

    private let store: NMRMealWriting

    init(store: NMRMealWriting) {
        self.store = store
        reload()
    }

    func reload() {
        let board = store.arcadeBoard()
        xp = board.xp
        streak = board.streak
        badges = board.badges
        goals = store.fuelGoals()
    }
}
