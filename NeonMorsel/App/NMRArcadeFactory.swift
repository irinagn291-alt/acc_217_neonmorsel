import UIKit

// NeonMorsel is MVVM+Combine: ViewModels own day/arcade math, Storyboards own the HUD,
// and NMRMealStore is the only Core Data door. The hamburger shell swaps feature roots.

@MainActor
final class NMRArcadeFactory {
    static let shared = NMRArcadeFactory()

    let store: NMRMealStore
    let catalog: NMRCatalogClient
    let arcade: NMRArcadeEngine
    let storyboard: UIStoryboard

    private init() {
        store = NMRMealStore()
        catalog = NMRCatalogClient()
        arcade = NMRArcadeEngine(store: store)
        storyboard = UIStoryboard(name: "Main", bundle: nil)
        store.seedDemoIfNeeded()
    }

    func bootController() -> UIViewController {
        if store.arcadeBoard().onboardingDone {
            return storyboard.instantiateViewController(identifier: "NMRArcadeShellController")
        }
        return storyboard.instantiateViewController(identifier: "NMROnboardingViewController")
    }

    func make<T: UIViewController>(_ identifier: String) -> T {
        storyboard.instantiateViewController(identifier: identifier) as! T
    }
}
