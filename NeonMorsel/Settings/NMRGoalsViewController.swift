import UIKit

final class NMRGoalsViewController: UIViewController {
    private var vm: NMRGoalsViewModel!
    private let kcal = UITextField()
    private let protein = UITextField()
    private let carbs = UITextField()
    private let fat = UITextField()
    private let note = NMRArcadeCanvas.mistLabel(size: 13)

    override func viewDidLoad() {
        super.viewDidLoad()
        NMRArcadeCanvas.paint(view)
        navigationItem.title = "GOALS"
        vm = NMRGoalsViewModel(store: NMRArcadeFactory.shared.store)
        [kcal, protein, carbs, fat].forEach { field in
            field.keyboardType = .decimalPad
            field.font = NMRTypeface.bold(16)
            field.textColor = NMRPalette.mist
            field.backgroundColor = NMRPalette.dim
            field.layer.cornerRadius = 8
            field.layer.borderWidth = 1
            field.layer.borderColor = NMRPalette.cyan.cgColor
            field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 8, height: 1))
            field.leftViewMode = .always
            field.heightAnchor.constraint(equalToConstant: 44).isActive = true
        }
        kcal.text = vm.kcalText
        protein.text = vm.proteinText
        carbs.text = vm.carbText
        fat.text = vm.fatText
        let save = NMRArcadeCanvas.neonButton("SAVE", glow: NMRPalette.lime)
        save.addTarget(self, action: #selector(saveGoals), for: .touchUpInside)
        let stack = UIStackView(arrangedSubviews: [
            labeled("KCAL", kcal),
            labeled("PROTEIN", protein),
            labeled("CARBS", carbs),
            labeled("FAT", fat),
            save,
            note
        ])
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            save.heightAnchor.constraint(equalToConstant: 48)
        ])
    }

    @objc private func saveGoals() {
        vm.kcalText = kcal.text ?? ""
        vm.proteinText = protein.text ?? ""
        vm.carbText = carbs.text ?? ""
        vm.fatText = fat.text ?? ""
        _ = vm.save()
        note.text = vm.notice
    }

    private func labeled(_ title: String, _ field: UITextField) -> UIStackView {
        let label = NMRArcadeCanvas.mistLabel(size: 12, extra: true)
        label.text = title
        label.textColor = NMRPalette.cyan
        let box = UIStackView(arrangedSubviews: [label, field])
        box.axis = .vertical
        box.spacing = 4
        return box
    }
}
