import Combine
import UIKit

final class NMRDetailViewController: UIViewController {
    private var vm: NMRDetailViewModel!
    private var bag = Set<AnyCancellable>()
    private let art = UIImageView()
    private let titleLabel = NMRArcadeCanvas.mistLabel(size: 20, extra: true)
    private let brandLabel = NMRArcadeCanvas.mistLabel(size: 13)
    private let hundred = NMRArcadeCanvas.mistLabel(size: 13)
    private let gramsLabel = NMRArcadeCanvas.mistLabel(size: 16, extra: true)
    private let slider = UISlider()
    private let plate = NMRArcadeCanvas.mistLabel(size: 15)
    private let assign = NMRArcadeCanvas.neonButton("ASSIGN", glow: NMRPalette.magenta)
    private let wish = NMRArcadeCanvas.neonButton("WISH", glow: NMRPalette.cyan)
    private let note = NMRArcadeCanvas.mistLabel(size: 12)

    func install(card: NMRFuelCard) {
        let factory = NMRArcadeFactory.shared
        vm = NMRDetailViewModel(card: card, store: factory.store, arcade: factory.arcade)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        NMRArcadeCanvas.paint(view)
        navigationItem.title = "MORSEL"
        if vm == nil {
            install(card: NMRArcadeShelf.tiles[0])
        }
        art.contentMode = .scaleAspectFit
        art.image = UIImage(named: vm.card.artName ?? "NMRUIFrame")
        titleLabel.text = vm.card.title
        brandLabel.text = vm.card.brand
        brandLabel.textColor = NMRPalette.violet
        hundred.text = "per 100 g · \(Int(vm.card.kcalHundred)) kcal  P\(Int(vm.card.proteinHundred)) C\(Int(vm.card.carbHundred)) F\(Int(vm.card.fatHundred))"
        slider.minimumValue = 10
        slider.maximumValue = 500
        slider.value = Float(vm.grams)
        slider.minimumTrackTintColor = NMRPalette.cyan
        slider.maximumTrackTintColor = NMRPalette.dim
        slider.addTarget(self, action: #selector(slide), for: .valueChanged)
        assign.addTarget(self, action: #selector(openAssign), for: .touchUpInside)
        wish.addTarget(self, action: #selector(pinWish), for: .touchUpInside)
        let actions = UIStackView(arrangedSubviews: [assign, wish])
        actions.spacing = 10
        actions.distribution = .fillEqually
        let stack = UIStackView(arrangedSubviews: [art, titleLabel, brandLabel, hundred, gramsLabel, slider, plate, actions, note])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            art.heightAnchor.constraint(equalToConstant: 160),
            actions.heightAnchor.constraint(equalToConstant: 48)
        ])
        vm.objectWillChange.sink { [weak self] _ in
            DispatchQueue.main.async { self?.paint() }
        }.store(in: &bag)
        paint()
    }

    @objc private func slide() {
        vm.grams = Double(slider.value).rounded()
        paint()
    }

    @objc private func openAssign() {
        let assignVC: NMRAssignViewController = NMRArcadeFactory.shared.make("NMRAssignViewController")
        assignVC.install(card: vm.card, grams: vm.grams)
        navigationController?.pushViewController(assignVC, animated: true)
    }

    @objc private func pinWish() {
        vm.pinWish()
        paint()
    }

    private func paint() {
        gramsLabel.text = "\(Int(vm.grams)) g"
        plate.text = "\(Int(vm.kcal)) kcal   P \(Int(vm.protein))   C \(Int(vm.carbs))   F \(Int(vm.fat))"
        plate.textColor = NMRPalette.lime
        note.text = vm.wishNote
    }
}
