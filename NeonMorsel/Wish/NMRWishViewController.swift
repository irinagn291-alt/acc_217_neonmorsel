import Combine
import UIKit

final class NMRWishViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    private var vm: NMRWishViewModel!
    private var bag = Set<AnyCancellable>()
    private let table = UITableView(frame: .zero, style: .plain)
    private let empty = UIImageView(image: UIImage(named: "NMREmptyWish"))
    private let emptyLabel = NMRArcadeCanvas.mistLabel(size: 14)

    override func viewDidLoad() {
        super.viewDidLoad()
        NMRArcadeCanvas.paint(view)
        nmrInstallHamburger("WISH")
        vm = NMRWishViewModel(store: NMRArcadeFactory.shared.store)
        empty.contentMode = .scaleAspectFit
        emptyLabel.text = "Wish chest is empty."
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
            empty.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -20),
            empty.widthAnchor.constraint(equalToConstant: 180),
            empty.heightAnchor.constraint(equalToConstant: 180),
            emptyLabel.topAnchor.constraint(equalTo: empty.bottomAnchor, constant: 8),
            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        vm.reload()
        empty.isHidden = !vm.isEmpty
        emptyLabel.isHidden = !vm.isEmpty
        table.reloadData()
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { vm.rows.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: NMRTableViewCell.reuseID, for: indexPath) as! NMRTableViewCell
        let card = vm.rows[indexPath.row]
        cell.paint(title: card.title, meta: "\(Int(card.kcalHundred)) kcal/100g · \(card.brand)", artName: card.artName)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        nmrDeck?.nmrPushDetail(vm.rows[indexPath.row])
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let drop = UIContextualAction(style: .destructive, title: "DROP") { [weak self] _, _, done in
            self?.vm.drop(sku: self?.vm.rows[indexPath.row].sku ?? "")
            self?.table.reloadData()
            self?.empty.isHidden = !(self?.vm.isEmpty ?? true)
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [drop])
    }
}
