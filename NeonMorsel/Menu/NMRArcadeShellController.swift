import UIKit

final class NMRArcadeShellController: UIViewController, NMRDeckHost {
    @IBOutlet private weak var contentHost: UIView?
    @IBOutlet private weak var menuHost: UIView?
    @IBOutlet private weak var dimmer: UIButton?

    private let nav = UINavigationController()
    private var deck: NMRSideDeckController?
    private var menuLeading: NSLayoutConstraint?
    private var deckOpen = false
    private var built = false

    override func viewDidLoad() {
        super.viewDidLoad()
        NMRArcadeCanvas.paint(view)
        if contentHost == nil { assemble() }
        embedIfNeeded()
        dimmer?.addTarget(self, action: #selector(closeDeck), for: .touchUpInside)
        dimmer?.backgroundColor = UIColor.black.withAlphaComponent(0.45)
        dimmer?.alpha = 0
        nmrShow(.today)
    }

    func nmrToggleDeck() {
        deckOpen.toggle()
        applyDeck()
    }

    func nmrShow(_ page: NMRMenuPage) {
        let child: UIViewController = NMRArcadeFactory.shared.make(page.storyboardID)
        nav.setViewControllers([child], animated: false)
        closeDeck()
    }

    func nmrPushSearch() {
        let search: NMRSearchViewController = NMRArcadeFactory.shared.make("NMRSearchViewController")
        nav.pushViewController(search, animated: true)
        closeDeck()
    }

    func nmrPushDetail(_ card: NMRFuelCard) {
        let detail: NMRDetailViewController = NMRArcadeFactory.shared.make("NMRDetailViewController")
        detail.install(card: card)
        nav.pushViewController(detail, animated: true)
        closeDeck()
    }

    @objc private func closeDeck() {
        deckOpen = false
        applyDeck()
    }

    private func applyDeck() {
        menuLeading?.constant = deckOpen ? 0 : -292
        UIView.animate(withDuration: 0.28) {
            self.dimmer?.alpha = self.deckOpen ? 1 : 0
            self.view.layoutIfNeeded()
        }
    }

    private func assemble() {
        let content = UIView()
        let menu = UIView()
        let dim = UIButton(type: .custom)
        [content, menu, dim].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        contentHost = content
        menuHost = menu
        dimmer = dim
        let leading = menu.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: -292)
        menuLeading = leading
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: view.topAnchor),
            content.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            content.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            dim.topAnchor.constraint(equalTo: view.topAnchor),
            dim.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dim.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            dim.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            leading,
            menu.topAnchor.constraint(equalTo: view.topAnchor),
            menu.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            menu.widthAnchor.constraint(equalToConstant: 280)
        ])
        view.bringSubviewToFront(dim)
        view.bringSubviewToFront(menu)
    }

    private func embedIfNeeded() {
        guard !built, let contentHost, let menuHost else { return }
        built = true
        nav.setNavigationBarHidden(false, animated: false)
        addChild(nav)
        nav.view.translatesAutoresizingMaskIntoConstraints = false
        contentHost.addSubview(nav.view)
        NSLayoutConstraint.activate([
            nav.view.topAnchor.constraint(equalTo: contentHost.topAnchor),
            nav.view.leadingAnchor.constraint(equalTo: contentHost.leadingAnchor),
            nav.view.trailingAnchor.constraint(equalTo: contentHost.trailingAnchor),
            nav.view.bottomAnchor.constraint(equalTo: contentHost.bottomAnchor)
        ])
        nav.didMove(toParent: self)

        let side: NMRSideDeckController = NMRArcadeFactory.shared.make("NMRSideDeckController")
        deck = side
        addChild(side)
        side.view.translatesAutoresizingMaskIntoConstraints = false
        menuHost.addSubview(side.view)
        NSLayoutConstraint.activate([
            side.view.topAnchor.constraint(equalTo: menuHost.topAnchor),
            side.view.leadingAnchor.constraint(equalTo: menuHost.leadingAnchor),
            side.view.trailingAnchor.constraint(equalTo: menuHost.trailingAnchor),
            side.view.bottomAnchor.constraint(equalTo: menuHost.bottomAnchor)
        ])
        side.didMove(toParent: self)
        side.host = self
    }
}
