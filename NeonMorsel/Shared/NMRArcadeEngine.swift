import Foundation

@MainActor
final class NMRArcadeEngine {
    private let store: NMRMealWriting

    init(store: NMRMealWriting) {
        self.store = store
    }

    func registerEat(slot: NMRSlot, dayKey: String) {
        var board = store.arcadeBoard()
        board.xp += 15
        if board.lastPlayDay != dayKey {
            if board.lastPlayDay == NMRDayStamp.shift(dayKey, days: -1) {
                board.streak += 1
            } else if board.lastPlayDay.isEmpty {
                board.streak = 1
            } else {
                board.streak = 1
            }
            board.lastPlayDay = dayKey
            board.xp += 10
        }
        grant(&board, NMRBadgeID.firstCoin)
        if slot == .boss { grant(&board, NMRBadgeID.bossClear) }
        if slot == .bonus { grant(&board, NMRBadgeID.bonusSnack) }
        if board.streak >= 3 { grant(&board, NMRBadgeID.combo3) }
        if board.streak >= 7 { grant(&board, NMRBadgeID.combo7) }
        if board.xp >= 100 { grant(&board, NMRBadgeID.centurion) }
        store.saveArcade(board)
    }

    func registerPlan() {
        var board = store.arcadeBoard()
        board.xp += 5
        if board.xp >= 100 { grant(&board, NMRBadgeID.centurion) }
        store.saveArcade(board)
    }

    func registerWishCount(_ count: Int) {
        var board = store.arcadeBoard()
        if count >= 3 { grant(&board, NMRBadgeID.wishMaker) }
        store.saveArcade(board)
    }

    func registerScan() {
        var board = store.arcadeBoard()
        grant(&board, NMRBadgeID.scanAce)
        board.xp += 8
        store.saveArcade(board)
    }

    private func grant(_ board: inout NMRArcadeSnapshot, _ badge: String) {
        if !board.badges.contains(badge) {
            board.badges.append(badge)
            board.xp += 12
        }
    }
}
