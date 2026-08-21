import Combine
import Foundation

enum NMRAssignLane: String {
    case eaten
    case plan
}

@MainActor
final class NMRAssignViewModel: ObservableObject {
    let card: NMRFuelCard
    let grams: Double
    @Published var lane: NMRAssignLane = .eaten
    @Published var slot: NMRSlot = .stage1
    @Published var planDate: Date = Date()
    @Published private(set) var notice: String?

    private let store: NMRMealWriting
    private let arcade: NMRArcadeEngine

    var visibleSlots: [NMRSlot] {
        lane == .plan ? NMRSlot.allCases.filter(\.allowsPlan) : NMRSlot.allCases
    }

    init(card: NMRFuelCard, grams: Double, store: NMRMealWriting, arcade: NMRArcadeEngine) {
        self.card = card
        self.grams = grams
        self.store = store
        self.arcade = arcade
    }

    func confirm() -> Bool {
        if lane == .plan, !slot.allowsPlan {
            notice = "BONUS is eaten-only."
            return false
        }
        let day = lane == .eaten ? NMRDayStamp.today : NMRDayStamp.key(planDate)
        if lane == .eaten {
            store.insertLogged(card, grams: grams, slot: slot, dayKey: day)
            arcade.registerEat(slot: slot, dayKey: day)
        } else {
            store.insertQueued(card, grams: grams, slot: slot, dayKey: day)
            arcade.registerPlan()
        }
        NotificationCenter.default.post(name: .nmrArcadeMutated, object: nil)
        return true
    }
}
