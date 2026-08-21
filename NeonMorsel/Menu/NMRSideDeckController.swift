import UIKit

final class NMRSideDeckController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    weak var host: NMRDeckHost?
    private let table = UITableView(frame: .zero, style: .plain)
    private let xpLabel = NMRArcadeCanvas.mistLabel(size: 14)
    private let pages = NMRMenuPage.allCases

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = NMRPalette.dim
        let header = UIImageView(image: UIImage(named: "NMRUIPanel"))
        header.contentMode = .scaleAspectFill
        header.clipsToBounds = true
        xpLabel.textColor = NMRPalette.lime
        xpLabel.textAlignment = .center
        table.dataSource = self
        table.delegate = self
        table.register(UITableViewCell.self, forCellReuseIdentifier: "deck")
        table.separatorColor = NMRPalette.magenta.withAlphaComponent(0.3)
        table.backgroundColor = .clear
        table.tableFooterView = UIView()
        [header, xpLabel, table].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            header.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            header.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            header.heightAnchor.constraint(equalToConstant: 72),
            xpLabel.centerXAnchor.constraint(equalTo: header.centerXAnchor),
            xpLabel.centerYAnchor.constraint(equalTo: header.centerYAnchor),
            xpLabel.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 8),
            xpLabel.trailingAnchor.constraint(equalTo: header.trailingAnchor, constant: -8),
            table.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 12),
            table.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            table.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            table.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        refresh()
        NotificationCenter.default.addObserver(self, selector: #selector(refresh), name: .nmrArcadeMutated, object: nil)
    }

    @objc private func refresh() {
        let board = NMRArcadeFactory.shared.store.arcadeBoard()
        xpLabel.text = "XP \(board.xp)  ·  STREAK \(board.streak)"
        table.reloadData()
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { pages.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "deck", for: indexPath)
        cell.backgroundColor = .clear
        cell.textLabel?.font = NMRTypeface.extra(16)
        cell.textLabel?.textColor = NMRPalette.cyan
        cell.textLabel?.text = pages[indexPath.row].rawValue
        cell.selectionStyle = .gray
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        host?.nmrShow(pages[indexPath.row])
    }
}
