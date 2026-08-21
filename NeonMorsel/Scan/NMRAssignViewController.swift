import UIKit

final class NMRAssignViewController: UIViewController {
    private var vm: NMRAssignViewModel!
    private let hint = NMRArcadeCanvas.mistLabel(size: 14)
    private let eaten = NMRArcadeCanvas.neonButton("EATEN", glow: NMRPalette.magenta)
    private let plan = NMRArcadeCanvas.neonButton("PLAN", glow: NMRPalette.cyan)
    private let slotBox = UIStackView()
    private let picker = UIDatePicker()
    private let confirm = NMRArcadeCanvas.neonButton("LOCK IN", glow: NMRPalette.lime)
    private var slotButtons: [NMRSlot: UIButton] = [:]

    func install(card: NMRFuelCard, grams: Double) {
        let factory = NMRArcadeFactory.shared
        vm = NMRAssignViewModel(card: card, grams: grams, store: factory.store, arcade: factory.arcade)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        NMRArcadeCanvas.paint(view)
        navigationItem.title = "ASSIGN"
        if vm == nil { install(card: NMRArcadeShelf.tiles[0], grams: 100) }
        hint.text = "BONUS is eaten-only. Plan uses STAGE 1 / 2 / BOSS."
        eaten.addTarget(self, action: #selector(pickEaten), for: .touchUpInside)
        plan.addTarget(self, action: #selector(pickPlan), for: .touchUpInside)
        confirm.addTarget(self, action: #selector(lockIn), for: .touchUpInside)
        slotBox.axis = .vertical
        slotBox.spacing = 8
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .compact
        picker.minimumDate = Date()
        picker.maximumDate = Calendar.current.date(byAdding: .day, value: 21, to: Date())
        picker.tintColor = NMRPalette.cyan
        picker.addTarget(self, action: #selector(dateShift), for: .valueChanged)
        let lanes = UIStackView(arrangedSubviews: [eaten, plan])
        lanes.spacing = 10
        lanes.distribution = .fillEqually
        let stack = UIStackView(arrangedSubviews: [hint, lanes, slotBox, picker, confirm])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            lanes.heightAnchor.constraint(equalToConstant: 46),
            confirm.heightAnchor.constraint(equalToConstant: 50)
        ])
        paintSlots()
    }

    @objc private func pickEaten() {
        vm.lane = .eaten
        if !vm.visibleSlots.contains(vm.slot) { vm.slot = .stage1 }
        paintSlots()
    }

    @objc private func pickPlan() {
        vm.lane = .plan
        if !vm.visibleSlots.contains(vm.slot) { vm.slot = .stage1 }
        paintSlots()
    }

    @objc private func dateShift() {
        vm.planDate = picker.date
    }

    @objc private func lockIn() {
        if vm.confirm() {
            navigationController?.popToRootViewController(animated: true)
        } else {
            hint.text = vm.notice
        }
    }

    @objc private func tapSlot(_ sender: UIButton) {
        guard let raw = sender.accessibilityIdentifier, let slot = NMRSlot(rawValue: raw) else { return }
        vm.slot = slot
        paintSlots()
    }

    private func paintSlots() {
        slotBox.arrangedSubviews.forEach { $0.removeFromSuperview() }
        slotButtons.removeAll()
        for slot in vm.visibleSlots {
            let button = NMRArcadeCanvas.neonButton(slot.rawValue, glow: slot == vm.slot ? NMRPalette.lime : NMRPalette.violet)
            button.accessibilityIdentifier = slot.rawValue
            button.addTarget(self, action: #selector(tapSlot), for: .touchUpInside)
            slotBox.addArrangedSubview(button)
            slotButtons[slot] = button
        }
        picker.isHidden = vm.lane != .plan
        eaten.alpha = vm.lane == .eaten ? 1 : 0.45
        plan.alpha = vm.lane == .plan ? 1 : 0.45
    }
}
