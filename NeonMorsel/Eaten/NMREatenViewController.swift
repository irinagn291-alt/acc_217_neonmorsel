import Combine
import UIKit

final class NMREatenViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    private var vm: NMREatenViewModel!
    private var bag = Set<AnyCancellable>()
    private let table = UITableView(frame: .zero, style: .insetGrouped)
    private let empty = UIImageView(image: UIImage(named: "NMREmptyEaten"))
    private let emptyLabel = NMRArcadeCanvas.mistLabel(size: 14)

    override func viewDidLoad() {
        super.viewDidLoad()
        NMRArcadeCanvas.paint(view)
        nmrInstallHamburger("EATEN")
        vm = NMREatenViewModel(store: NMRArcadeFactory.shared.store)
        empty.contentMode = .scaleAspectFit
        emptyLabel.text = "No morsels logged today."
        emptyLabel.textAlignment = .center
        table.dataSource = self
        table.delegate = self
        table.register(NMRTableViewCell.self, forCellReuseIdentifier: NMRTableViewCell.reuseID)
        table.rowHeight = 76
        [table, empty, emptyLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        NSLayoutConstraint.activate([
            table.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            table.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            table.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            table.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            empty.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            empty.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -24),
            empty.widthAnchor.constraint(equalToConstant: 180),
            empty.heightAnchor.constraint(equalToConstant: 180),
            emptyLabel.topAnchor.constraint(equalTo: empty.bottomAnchor, constant: 8),
            emptyLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            emptyLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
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
        empty.isHidden = !vm.isEmpty
        emptyLabel.isHidden = !vm.isEmpty
        table.isHidden = vm.isEmpty
        table.reloadData()
    }

    func numberOfSections(in tableView: UITableView) -> Int { vm.sections.count }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        vm.sections[section].rows.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        vm.sections[section].slot.rawValue
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: NMRTableViewCell.reuseID, for: indexPath) as! NMRTableViewCell
        let row = vm.sections[indexPath.section].rows[indexPath.row]
        cell.paint(
            title: row.title,
            meta: "\(Int(row.grams)) g · \(Int(row.kcal)) kcal · P\(Int(row.protein)) C\(Int(row.carbs)) F\(Int(row.fat))",
            artName: NMRArcadeShelf.tile(sku: row.sku)?.artName
        )
        return cell
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let drop = UIContextualAction(style: .destructive, title: "DROP") { [weak self] _, _, done in
            guard let self else { return }
            self.vm.drop(id: self.vm.sections[indexPath.section].rows[indexPath.row].id)
            self.paint()
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [drop])
    }
}
