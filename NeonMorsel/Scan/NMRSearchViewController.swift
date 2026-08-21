import Combine
import UIKit

final class NMRSearchViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UITextFieldDelegate {
    private var vm: NMRSearchViewModel!
    private var bag = Set<AnyCancellable>()
    private let field = UITextField()
    private let hunt = NMRArcadeCanvas.neonButton("HUNT", glow: NMRPalette.cyan)
    private let table = UITableView(frame: .zero, style: .plain)
    private let status = NMRArcadeCanvas.mistLabel(size: 13)

    override func viewDidLoad() {
        super.viewDidLoad()
        NMRArcadeCanvas.paint(view)
        navigationItem.title = "SEARCH"
        vm = NMRSearchViewModel(catalog: NMRArcadeFactory.shared.catalog)
        field.placeholder = "Name a morsel"
        field.font = NMRTypeface.regular(16)
        field.textColor = NMRPalette.mist
        field.backgroundColor = NMRPalette.dim
        field.layer.borderColor = NMRPalette.cyan.cgColor
        field.layer.borderWidth = 1
        field.layer.cornerRadius = 8
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 1))
        field.leftViewMode = .always
        field.delegate = self
        field.returnKeyType = .search
        field.attributedPlaceholder = NSAttributedString(string: "Name a morsel", attributes: [.foregroundColor: NMRPalette.violet])
        hunt.addTarget(self, action: #selector(runHunt), for: .touchUpInside)
        table.dataSource = self
        table.delegate = self
        table.register(NMRTableViewCell.self, forCellReuseIdentifier: NMRTableViewCell.reuseID)
        table.rowHeight = 76
        let row = UIStackView(arrangedSubviews: [field, hunt])
        row.spacing = 8
        hunt.widthAnchor.constraint(equalToConstant: 88).isActive = true
        let stack = UIStackView(arrangedSubviews: [row, status, table])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            stack.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            row.heightAnchor.constraint(equalToConstant: 44)
        ])
        vm.$rows.sink { [weak self] _ in self?.table.reloadData() }.store(in: &bag)
        vm.$busy.combineLatest(vm.$fault).sink { [weak self] busy, fault in
            self?.status.text = busy ? "Hunting the cabinet…" : (fault ?? "Local shelf + Open Food Facts")
        }.store(in: &bag)
    }

    @objc private func runHunt() {
        vm.query = field.text ?? ""
        vm.hunt()
        field.resignFirstResponder()
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        runHunt()
        return true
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
}
