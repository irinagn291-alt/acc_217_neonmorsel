import Combine
import Foundation

@MainActor
final class NMRGoalsViewModel: ObservableObject {
    @Published var kcalText: String
    @Published var proteinText: String
    @Published var carbText: String
    @Published var fatText: String
    @Published private(set) var notice: String?

    private let store: NMRMealWriting

    init(store: NMRMealWriting) {
        self.store = store
        let goals = store.fuelGoals()
        kcalText = String(Int(goals.kcal))
        proteinText = String(Int(goals.protein))
        carbText = String(Int(goals.carbs))
        fatText = String(Int(goals.fat))
    }

    func save() -> Bool {
        guard let kcal = Double(kcalText), kcal > 400,
              let protein = Double(proteinText), protein > 0,
              let carbs = Double(carbText), carbs > 0,
              let fat = Double(fatText), fat > 0 else {
            notice = "Numbers look broken."
            return false
        }
        store.updateGoals(NMRFuelGoals(kcal: kcal, protein: protein, carbs: carbs, fat: fat))
        NotificationCenter.default.post(name: .nmrArcadeMutated, object: nil)
        notice = "Goals locked."
        return true
    }
}
