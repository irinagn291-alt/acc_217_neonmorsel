import XCTest
@testable import NeonMorsel

@MainActor
final class NMRFakeStore: NMRMealWriting {
    var logged: [NMRBiteSnapshot] = []
    var queued: [NMRBiteSnapshot] = []
    var wishes: [NMRFuelCard] = []
    var goals = NMRFuelGoals.arcadeDefault
    var board = NMRArcadeSnapshot(xp: 0, streak: 0, lastPlayDay: "", badges: [], onboardingDone: true, demoSeeded: true)

    func loggedMorsels(dayKey: String) -> [NMRBiteSnapshot] { logged.filter { $0.dayKey == dayKey } }
    func queuedMorsels(dayKey: String) -> [NMRBiteSnapshot] { queued.filter { $0.dayKey == dayKey } }
    func wishMorsels() -> [NMRFuelCard] { wishes }
    func fuelGoals() -> NMRFuelGoals { goals }
    func arcadeBoard() -> NMRArcadeSnapshot { board }
    func daysWithLogs(in keys: [String]) -> Set<String> { Set(logged.filter { keys.contains($0.dayKey) }.map(\.dayKey)) }
    func daysWithPlans(in keys: [String]) -> Set<String> { Set(queued.filter { keys.contains($0.dayKey) }.map(\.dayKey)) }

    func insertLogged(_ card: NMRFuelCard, grams: Double, slot: NMRSlot, dayKey: String) {
        let plate = NMRFuelMath.plate(card: card, grams: grams)
        logged.append(NMRBiteSnapshot(id: UUID(), dayKey: dayKey, slot: slot, sku: card.sku, title: card.title, grams: grams, kcal: plate.kcal, protein: plate.protein, carbs: plate.carbs, fat: plate.fat))
    }

    func insertQueued(_ card: NMRFuelCard, grams: Double, slot: NMRSlot, dayKey: String) {}
    func insertWish(_ card: NMRFuelCard) -> Bool { true }
    func deleteLogged(id: UUID) { logged.removeAll { $0.id == id } }
    func deleteQueued(id: UUID) {}
    func deleteWish(sku: String) {}
    func updateGoals(_ goals: NMRFuelGoals) { self.goals = goals }
    func saveArcade(_ board: NMRArcadeSnapshot) { self.board = board }
    func markOnboardingDone() { board.onboardingDone = true }
}

@MainActor
final class NMRDayViewModelTests: XCTestCase {
    func testEmptyDayTotalsStayZero() {
        let store = NMRFakeStore()
        let vm = NMRDayViewModel(store: store, dayKey: "2026-08-19")
        XCTAssertEqual(vm.kcal, 0)
        XCTAssertEqual(vm.rows.count, 0)
        XCTAssertEqual(vm.slots.count, 4)
    }

    func testLoggedMorselUpdatesKcalAndSlot() {
        let store = NMRFakeStore()
        let card = NMRArcadeShelf.tiles[0]
        store.insertLogged(card, grams: 50, slot: .stage1, dayKey: "2026-08-19")
        let vm = NMRDayViewModel(store: store, dayKey: "2026-08-19")
        let expected = NMRFuelMath.portion(card.kcalHundred, grams: 50)
        XCTAssertEqual(vm.kcal, expected, accuracy: 0.001)
        XCTAssertEqual(vm.slots.first { $0.slot == .stage1 }?.bites, 1)
        XCTAssertEqual(vm.slots.first { $0.slot == .boss }?.bites, 0)
    }

    func testHalfGoalYieldsHalfRatio() {
        let store = NMRFakeStore()
        store.goals = NMRFuelGoals(kcal: 2000, protein: 100, carbs: 200, fat: 80)
        store.logged = [
            NMRBiteSnapshot(id: UUID(), dayKey: "2026-08-19", slot: .boss, sku: "x", title: "x", grams: 100, kcal: 1000, protein: 0, carbs: 0, fat: 0)
        ]
        let vm = NMRDayViewModel(store: store, dayKey: "2026-08-19")
        XCTAssertEqual(vm.kcalRatio, 0.5, accuracy: 0.0001)
    }
}

final class NMRFuelMathTests: XCTestCase {
    func testPortionScalesFromHundredGrams() {
        XCTAssertEqual(NMRFuelMath.portion(250, grams: 80), 200, accuracy: 0.001)
    }

    func testKiloJouleBridge() {
        XCTAssertEqual(NMRFuelMath.kcal(fromKiloJoules: 418.4), 100, accuracy: 0.05)
    }

    func testUPCPadsToGTIN() {
        XCTAssertEqual(NMRBarcodeGlyph.distill("123456789012"), "0123456789012")
    }

    func testURLQueryYieldsEAN() {
        XCTAssertEqual(NMRBarcodeGlyph.distill("https://example.com/p?ean=3017620422003"), "3017620422003")
    }
}
