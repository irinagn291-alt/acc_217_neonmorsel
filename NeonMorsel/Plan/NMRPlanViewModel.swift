import Combine
import Foundation

struct NMRCalendarDot: Hashable, Sendable, Identifiable {
    var id: String { key }
    let key: String
    let dayNumber: Int
    let hasLog: Bool
    let hasPlan: Bool
    let isToday: Bool
    let inStreak: Bool
}

@MainActor
final class NMRPlanViewModel: ObservableObject {
    @Published private(set) var dots: [NMRCalendarDot] = []
    @Published var selectedKey: String
    @Published private(set) var rows: [NMRBiteSnapshot] = []
    @Published private(set) var streak: Int = 0

    private let store: NMRMealWriting

    init(store: NMRMealWriting, selectedKey: String = NMRDayStamp.today) {
        self.store = store
        self.selectedKey = selectedKey
        reload()
    }

    func reload() {
        let today = NMRDayStamp.today
        let keys = (-10...17).map { NMRDayStamp.shift(today, days: $0) }
        let logs = store.daysWithLogs(in: keys)
        let plans = store.daysWithPlans(in: keys)
        let streakDays = walkingStreak(from: today, logs: logs)
        streak = store.arcadeBoard().streak
        dots = keys.map { key in
            let day = NMRDayStamp.date(from: key).flatMap { Calendar.current.component(.day, from: $0) } ?? 0
            return NMRCalendarDot(
                key: key,
                dayNumber: day,
                hasLog: logs.contains(key),
                hasPlan: plans.contains(key),
                isToday: key == today,
                inStreak: streakDays.contains(key)
            )
        }
        rows = store.queuedMorsels(dayKey: selectedKey)
    }

    func select(_ key: String) {
        selectedKey = key
        rows = store.queuedMorsels(dayKey: key)
    }

    func drop(id: UUID) {
        store.deleteQueued(id: id)
        reload()
        NotificationCenter.default.post(name: .nmrArcadeMutated, object: nil)
    }

    private func walkingStreak(from today: String, logs: Set<String>) -> Set<String> {
        var cursor = today
        var marks = Set<String>()
        while logs.contains(cursor) {
            marks.insert(cursor)
            cursor = NMRDayStamp.shift(cursor, days: -1)
            if marks.count > 40 { break }
        }
        return marks
    }
}
