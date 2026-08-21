import Combine
import Foundation

@MainActor
final class NMRDayViewModel: ObservableObject {
    @Published private(set) var kcal: Double = 0
    @Published private(set) var protein: Double = 0
    @Published private(set) var carbs: Double = 0
    @Published private(set) var fat: Double = 0
    @Published private(set) var goals: NMRFuelGoals
    @Published private(set) var slots: [NMRSlotCard] = []
    @Published private(set) var rows: [NMRBiteSnapshot] = []
    @Published private(set) var xp: Int = 0
    @Published private(set) var streak: Int = 0
    @Published private(set) var badges: [String] = []

    private let store: NMRMealReading
    private let dayKey: String

    var kcalRatio: Double { ratio(kcal, goals.kcal) }
    var proteinRatio: Double { ratio(protein, goals.protein) }
    var carbRatio: Double { ratio(carbs, goals.carbs) }
    var fatRatio: Double { ratio(fat, goals.fat) }

    init(store: NMRMealReading, dayKey: String = NMRDayStamp.today) {
        self.store = store
        self.dayKey = dayKey
        self.goals = store.fuelGoals()
        reload()
    }

    func reload() {
        let morsels = store.loggedMorsels(dayKey: dayKey)
        rows = morsels
        kcal = morsels.reduce(0) { $0 + $1.kcal }
        protein = morsels.reduce(0) { $0 + $1.protein }
        carbs = morsels.reduce(0) { $0 + $1.carbs }
        fat = morsels.reduce(0) { $0 + $1.fat }
        goals = store.fuelGoals()
        slots = NMRSlot.allCases.map { slot in
            let hits = morsels.filter { $0.slot == slot }
            return NMRSlotCard(slot: slot, kcal: hits.reduce(0) { $0 + $1.kcal }, bites: hits.count)
        }
        let board = store.arcadeBoard()
        xp = board.xp
        streak = board.streak
        badges = board.badges
    }

    private func ratio(_ value: Double, _ goal: Double) -> Double {
        guard goal > 0 else { return 0 }
        return min(value / goal, 1.5)
    }
}
