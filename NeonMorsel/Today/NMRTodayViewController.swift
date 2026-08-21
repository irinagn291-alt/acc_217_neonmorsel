import Combine
import UIKit

final class NMRTodayViewController: UIViewController, UITableViewDataSource {
    private var vm: NMRDayViewModel!
    private var bag = Set<AnyCancellable>()
    private let kcalLabel = NMRArcadeCanvas.mistLabel(size: 36, extra: true)
    private let xpLabel = NMRArcadeCanvas.mistLabel(size: 13)
    private let kcalBar = NMRArcadeCanvas.bar()
    private let pLabel = NMRArcadeCanvas.mistLabel(size: 12)
    private let cLabel = NMRArcadeCanvas.mistLabel(size: 12)
    private let fLabel = NMRArcadeCanvas.mistLabel(size: 12)
    private let pBar = NMRArcadeCanvas.bar()
    private let cBar = NMRArcadeCanvas.bar()
    private let fBar = NMRArcadeCanvas.bar()
    private let table = UITableView(frame: .zero, style: .plain)
    private let empty = UIImageView(image: UIImage(named: "NMREmptyToday"))
    private var slotButtons: [NMRSlot: UIButton] = [:]

    override func viewDidLoad() {
        super.viewDidLoad()
        NMRArcadeCanvas.paint(view)
        nmrInstallHamburger("TODAY")
        vm = NMRDayViewModel(store: NMRArcadeFactory.shared.store)
        build()
        bind()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        vm.reload()
    }

    private func bind() {
        vm.$kcal.sink { [weak self] value in
            self?.kcalLabel.text = "\(Int(value.rounded())) kcal"
        }.store(in: &bag)
        vm.$xp.combineLatest(vm.$streak).sink { [weak self] xp, streak in
            self?.xpLabel.text = "XP \(xp)   STREAK \(streak)"
        }.store(in: &bag)
        vm.objectWillChange.sink { [weak self] _ in
            DispatchQueue.main.async { self?.paint() }
        }.store(in: &bag)
        NotificationCenter.default.publisher(for: .nmrArcadeMutated)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.vm.reload() }
            .store(in: &bag)
        paint()
    }

    private func paint() {
        kcalBar.setProgress(Float(min(vm.kcalRatio, 1)), animated: true)
        pBar.setProgress(Float(min(vm.proteinRatio, 1)), animated: true)
        cBar.setProgress(Float(min(vm.carbRatio, 1)), animated: true)
        fBar.setProgress(Float(min(vm.fatRatio, 1)), animated: true)
        pLabel.text = "P \(Int(vm.protein))/\(Int(vm.goals.protein))"
        cLabel.text = "C \(Int(vm.carbs))/\(Int(vm.goals.carbs))"
        fLabel.text = "F \(Int(vm.fat))/\(Int(vm.goals.fat))"
        xpLabel.text = "XP \(vm.xp)   STREAK \(vm.streak)"
        kcalLabel.text = "\(Int(vm.kcal.rounded())) kcal"
        for card in vm.slots {
            slotButtons[card.slot]?.setTitle("\(card.slot.rawValue)\n\(Int(card.kcal)) kcal", for: .normal)
        }
        empty.isHidden = !vm.rows.isEmpty
        table.reloadData()
    }

    private func build() {
        kcalLabel.textColor = NMRPalette.cyan
        pBar.progressTintColor = NMRPalette.magenta
        cBar.progressTintColor = NMRPalette.lime
        fBar.progressTintColor = NMRPalette.violet
        empty.contentMode = .scaleAspectFit
        table.dataSource = self
        table.register(NMRTableViewCell.self, forCellReuseIdentifier: NMRTableViewCell.reuseID)
        table.rowHeight = 76
        table.separatorColor = NMRPalette.violet.withAlphaComponent(0.25)
        let search = NMRArcadeCanvas.neonButton("SEARCH", glow: NMRPalette.cyan)
        let scan = NMRArcadeCanvas.neonButton("SCAN", glow: NMRPalette.magenta)
        search.addTarget(self, action: #selector(openSearch), for: .touchUpInside)
        scan.addTarget(self, action: #selector(openScan), for: .touchUpInside)
        let slotRow = UIStackView()
        slotRow.axis = .horizontal
        slotRow.spacing = 8
        slotRow.distribution = .fillEqually
        for slot in NMRSlot.allCases {
            let button = UIButton(type: .custom)
            button.setBackgroundImage(UIImage(named: slot.artName), for: .normal)
            button.titleLabel?.font = NMRTypeface.extra(10)
            button.titleLabel?.numberOfLines = 2
            button.titleLabel?.textAlignment = .center
            button.setTitleColor(NMRPalette.mist, for: .normal)
            button.backgroundColor = NMRPalette.dim
            button.layer.cornerRadius = 8
            button.clipsToBounds = true
            let shade = UIView()
            shade.backgroundColor = UIColor.black.withAlphaComponent(0.45)
            shade.isUserInteractionEnabled = false
            shade.translatesAutoresizingMaskIntoConstraints = false
            button.addSubview(shade)
            NSLayoutConstraint.activate([
                shade.topAnchor.constraint(equalTo: button.topAnchor),
                shade.bottomAnchor.constraint(equalTo: button.bottomAnchor),
                shade.leadingAnchor.constraint(equalTo: button.leadingAnchor),
                shade.trailingAnchor.constraint(equalTo: button.trailingAnchor)
            ])
            if let title = button.titleLabel {
                button.bringSubviewToFront(title)
            }
            slotButtons[slot] = button
            slotRow.addArrangedSubview(button)
        }
        let macros = UIStackView(arrangedSubviews: [pLabel, pBar, cLabel, cBar, fLabel, fBar])
        macros.axis = .vertical
        macros.spacing = 4
        let actions = UIStackView(arrangedSubviews: [search, scan])
        actions.axis = .horizontal
        actions.spacing = 10
        actions.distribution = .fillEqually
        let stack = UIStackView(arrangedSubviews: [xpLabel, kcalLabel, kcalBar, macros, slotRow, actions, table, empty])
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -14),
            stack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -8),
            slotRow.heightAnchor.constraint(equalToConstant: 88),
            actions.heightAnchor.constraint(equalToConstant: 48),
            empty.heightAnchor.constraint(equalToConstant: 140),
            table.heightAnchor.constraint(greaterThanOrEqualToConstant: 180)
        ])
    }

    @objc private func openSearch() { nmrDeck?.nmrPushSearch() }

    @objc private func openScan() { nmrDeck?.nmrShow(.scan) }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { vm.rows.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: NMRTableViewCell.reuseID, for: indexPath) as! NMRTableViewCell
        let row = vm.rows[indexPath.row]
        let art = NMRArcadeShelf.tile(sku: row.sku)?.artName
        cell.paint(title: row.title, meta: "\(row.slot.rawValue) · \(Int(row.grams)) g · \(Int(row.kcal)) kcal", artName: art)
        return cell
    }
}
