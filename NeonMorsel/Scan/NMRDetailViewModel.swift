import Combine
import Foundation

@MainActor
final class NMRDetailViewModel: ObservableObject {
    let card: NMRFuelCard
    @Published var grams: Double = 100 {
        didSet { refreshPlate() }
    }
    @Published private(set) var kcal: Double = 0
    @Published private(set) var protein: Double = 0
    @Published private(set) var carbs: Double = 0
    @Published private(set) var fat: Double = 0
    @Published private(set) var wishNote: String?

    private let store: NMRMealWriting
    private let arcade: NMRArcadeEngine

    init(card: NMRFuelCard, store: NMRMealWriting, arcade: NMRArcadeEngine) {
        self.card = card
        self.store = store
        self.arcade = arcade
        refreshPlate()
    }

    func pinWish() {
        if store.insertWish(card) {
            arcade.registerWishCount(store.wishMorsels().count)
            wishNote = "Pinned to WISH."
            NotificationCenter.default.post(name: .nmrArcadeMutated, object: nil)
        } else {
            wishNote = "Already in WISH."
        }
    }

    private func refreshPlate() {
        let plate = NMRFuelMath.plate(card: card, grams: grams)
        kcal = plate.kcal
        protein = plate.protein
        carbs = plate.carbs
        fat = plate.fat
    }
}
