import SwiftUI
import UIKit

final class NMRSettingsViewController: UIViewController {
    private var vm: NMRSettingsViewModel!
    private let xp = NMRArcadeCanvas.mistLabel(size: 18, extra: true)
    private let badges = NMRArcadeCanvas.mistLabel(size: 14)
    private let goals = NMRArcadeCanvas.mistLabel(size: 14)

    override func viewDidLoad() {
        super.viewDidLoad()
        NMRArcadeCanvas.paint(view)
        nmrInstallHamburger("SETTINGS")
        vm = NMRSettingsViewModel(store: NMRArcadeFactory.shared.store)
        let edit = NMRArcadeCanvas.neonButton("EDIT GOALS", glow: NMRPalette.cyan)
        edit.addTarget(self, action: #selector(openGoals), for: .touchUpInside)
        let contact = NMRArcadeCanvas.neonButton("CONTACT US", glow: NMRPalette.magenta)
        contact.addTarget(self, action: #selector(openContact), for: .touchUpInside)
        badges.numberOfLines = 0
        goals.numberOfLines = 0
        xp.textColor = NMRPalette.lime
        let stack = UIStackView(arrangedSubviews: [xp, goals, badges, edit, contact])
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
            edit.heightAnchor.constraint(equalToConstant: 48),
            contact.heightAnchor.constraint(equalToConstant: 48)
        ])
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        vm.reload()
        xp.text = "XP \(vm.xp)   STREAK \(vm.streak)"
        let g = vm.goals
        goals.text = "Goals  \(Int(g.kcal)) kcal · P\(Int(g.protein)) C\(Int(g.carbs)) F\(Int(g.fat))"
        badges.text = vm.badges.isEmpty ? "No badges yet." : "Badges: \(vm.badges.joined(separator: "  ·  "))"
    }

    @objc private func openGoals() {
        let goalsVC: NMRGoalsViewController = NMRArcadeFactory.shared.make("NMRGoalsViewController")
        navigationController?.pushViewController(goalsVC, animated: true)
    }

    @objc private func openContact() {
        present(UIHostingController(rootView: NMRContactPane()), animated: true)
    }
}
