import Combine
import Foundation

struct NMROnboardPage {
    let art: String
    let title: String
    let body: String
}

@MainActor
final class NMROnboardingViewModel: ObservableObject {
    let pages: [NMROnboardPage] = [
        NMROnboardPage(art: "NMROnboardInsert", title: "INSERT COIN", body: "Drop a neon morsel into TODAY and watch kcal vs your STAGE goals."),
        NMROnboardPage(art: "NMROnboardScan", title: "LOCK A CODE", body: "Hunt by name or scan a barcode. Manual EAN works in the simulator."),
        NMROnboardPage(art: "NMROnboardStages", title: "FOUR STAGES", body: "STAGE 1, STAGE 2, BOSS go to the plan. BONUS is snack-only in EATEN."),
        NMROnboardPage(art: "NMROnboardXP", title: "XP + STREAKS", body: "Log days keep the flame. Badges drop for first coin, boss clears, and combos.")
    ]

    @Published var index = 0

    var page: NMROnboardPage { pages[index] }
    var isLast: Bool { index >= pages.count - 1 }

    func advance() -> Bool {
        if isLast { return true }
        index += 1
        return false
    }
}
