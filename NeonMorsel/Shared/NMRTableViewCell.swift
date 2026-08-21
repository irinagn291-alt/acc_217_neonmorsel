import UIKit

final class NMRTableViewCell: UITableViewCell {
    static let reuseID = "NMRTableViewCell"

    private let art = UIImageView()
    private let title = UILabel()
    private let meta = UILabel()
    private let frameArt = UIImageView(image: UIImage(named: "NMRUIFrame"))

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        mount()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        mount()
    }

    func paint(title text: String, meta line: String, artName: String?) {
        title.text = text
        meta.text = line
        if let artName, let image = UIImage(named: artName) {
            art.image = image
        } else {
            art.image = UIImage(named: "NMRFoodApple")
        }
    }

    private func mount() {
        backgroundColor = NMRPalette.dim
        selectionStyle = .none
        contentView.backgroundColor = NMRPalette.dim
        art.contentMode = .scaleAspectFit
        frameArt.contentMode = .scaleToFill
        frameArt.alpha = 0.35
        title.font = NMRTypeface.bold(16)
        title.textColor = NMRPalette.mist
        title.numberOfLines = 2
        meta.font = NMRTypeface.regular(13)
        meta.textColor = NMRPalette.cyan
        meta.numberOfLines = 2
        [frameArt, art, title, meta].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
        NSLayoutConstraint.activate([
            art.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            art.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            art.widthAnchor.constraint(equalToConstant: 52),
            art.heightAnchor.constraint(equalToConstant: 52),
            frameArt.centerXAnchor.constraint(equalTo: art.centerXAnchor),
            frameArt.centerYAnchor.constraint(equalTo: art.centerYAnchor),
            frameArt.widthAnchor.constraint(equalToConstant: 60),
            frameArt.heightAnchor.constraint(equalToConstant: 60),
            title.leadingAnchor.constraint(equalTo: art.trailingAnchor, constant: 12),
            title.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            title.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            meta.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            meta.trailingAnchor.constraint(equalTo: title.trailingAnchor),
            meta.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 4),
            meta.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -10)
        ])
    }
}

extension UIViewController {
    var nmrDeck: NMRDeckHost? {
        var node: UIViewController? = parent
        while let current = node {
            if let host = current as? NMRDeckHost { return host }
            node = current.parent
        }
        return navigationController.flatMap { $0.parent as? NMRDeckHost }
    }

    func nmrInstallHamburger(_ title: String) {
        navigationItem.title = title
        let item = UIBarButtonItem(title: "≡", style: .plain, target: self, action: #selector(nmrTapHamburger))
        item.setTitleTextAttributes([
            .font: NMRTypeface.extra(26),
            .foregroundColor: NMRPalette.magenta
        ], for: .normal)
        navigationItem.leftBarButtonItem = item
    }

    @objc func nmrTapHamburger() {
        nmrDeck?.nmrToggleDeck()
    }
}
