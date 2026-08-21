import Combine
import UIKit

final class NMRPlanViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegate, UITableViewDataSource, UITableViewDelegate {
    private var vm: NMRPlanViewModel!
    private var bag = Set<AnyCancellable>()
    private var calendar: UICollectionView!
    private let table = UITableView(frame: .zero, style: .plain)
    private let streakLabel = NMRArcadeCanvas.mistLabel(size: 14, extra: true)

    override func viewDidLoad() {
        super.viewDidLoad()
        NMRArcadeCanvas.paint(view)
        nmrInstallHamburger("PLAN")
        vm = NMRPlanViewModel(store: NMRArcadeFactory.shared.store)
        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: 40, height: 44)
        layout.minimumInteritemSpacing = 4
        layout.minimumLineSpacing = 6
        calendar = UICollectionView(frame: .zero, collectionViewLayout: layout)
        calendar.backgroundColor = .clear
        calendar.dataSource = self
        calendar.delegate = self
        calendar.register(NMRDayChip.self, forCellWithReuseIdentifier: NMRDayChip.reuseID)
        table.dataSource = self
        table.delegate = self
        table.register(NMRTableViewCell.self, forCellReuseIdentifier: NMRTableViewCell.reuseID)
        table.rowHeight = 76
        streakLabel.textColor = NMRPalette.lime
        let stack = UIStackView(arrangedSubviews: [streakLabel, calendar, table])
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            stack.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            calendar.heightAnchor.constraint(equalToConstant: 180)
        ])
        vm.objectWillChange.sink { [weak self] _ in
            DispatchQueue.main.async { self?.paint() }
        }.store(in: &bag)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        vm.reload()
        paint()
    }

    private func paint() {
        streakLabel.text = "STREAK CALENDAR · \(vm.streak) days"
        calendar.reloadData()
        table.reloadData()
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { vm.dots.count }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: NMRDayChip.reuseID, for: indexPath) as! NMRDayChip
        cell.paint(vm.dots[indexPath.item], selected: vm.dots[indexPath.item].key == vm.selectedKey)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        vm.select(vm.dots[indexPath.item].key)
        paint()
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { vm.rows.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: NMRTableViewCell.reuseID, for: indexPath) as! NMRTableViewCell
        let row = vm.rows[indexPath.row]
        cell.paint(title: row.title, meta: "\(row.slot.rawValue) · \(Int(row.grams)) g", artName: NMRArcadeShelf.tile(sku: row.sku)?.artName)
        return cell
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let drop = UIContextualAction(style: .destructive, title: "DROP") { [weak self] _, _, done in
            self?.vm.drop(id: self?.vm.rows[indexPath.row].id ?? UUID())
            self?.paint()
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [drop])
    }
}

final class NMRDayChip: UICollectionViewCell {
    static let reuseID = "NMRDayChip"
    private let label = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        label.font = NMRTypeface.extra(12)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(label)
        contentView.layer.cornerRadius = 6
        contentView.layer.borderWidth = 1
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:)") }

    func paint(_ dot: NMRCalendarDot, selected: Bool) {
        label.text = "\(dot.dayNumber)"
        label.textColor = selected ? NMRPalette.void : NMRPalette.mist
        contentView.backgroundColor = selected ? NMRPalette.cyan : (dot.inStreak ? NMRPalette.magenta.withAlphaComponent(0.35) : NMRPalette.dim)
        contentView.layer.borderColor = (dot.hasPlan ? NMRPalette.lime : (dot.isToday ? NMRPalette.cyan : NMRPalette.violet)).cgColor
    }
}
