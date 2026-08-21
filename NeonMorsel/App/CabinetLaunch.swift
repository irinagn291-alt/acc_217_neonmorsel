import SwiftUI
import UIKit
@preconcurrency import Alamofire

enum CabinetRoute {
    case web(String)
    case arcade

    static func from(_ mode: Alamofire.DisplayMode, _ raw: String?) -> CabinetRoute {
        if mode == .webContent, let raw, raw.isEmpty == false { return .web(raw) }
        return .arcade
    }

    static func lit(_ raw: String) -> String {
        if let url = URL(string: raw), url.scheme != nil { return raw }
        return "https://\(raw)"
    }
}

@MainActor
final class CabinetLaunch {
    private var item: DispatchWorkItem?
    private var taken = false
    private weak var window: UIWindow?

    func ignite(on window: UIWindow) {
        self.window = window
        window.rootViewController = CabinetHold()
        window.makeKeyAndVisible()

        if let saved = Alamofire.DataCache.shared.contentURL, saved.isEmpty == false {
            reveal(.web(saved))
        }

        let work = DispatchWorkItem { [weak self] in
            self?.reveal(.arcade)
        }
        item = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.8, execute: work)

        Alamofire.NetworkService.shared.performRegistration(pushToken: "") { [weak self] mode, url in
            DispatchQueue.main.async { self?.reveal(.from(mode, url)) }
        }
    }

    private func reveal(_ route: CabinetRoute) {
        guard taken == false, let window else { return }
        taken = true
        item?.cancel()
        item = nil

        let next: UIViewController
        switch route {
        case .web(let raw):
            next = UIHostingController(
                rootView: ZStack {
                    Color.black.ignoresSafeArea()
                    Alamofire.WebContentView(url: CabinetRoute.lit(raw))
                }
                .preferredColorScheme(.dark)
            )
        case .arcade:
            next = NMRArcadeFactory.shared.bootController()
        }

        UIView.transition(with: window, duration: 0.22, options: .transitionCrossDissolve) {
            window.rootViewController = next
        }
    }
}

private final class CabinetHold: UIViewController {
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = NMRPalette.void
        let spin = UIActivityIndicatorView(style: .large)
        spin.color = NMRPalette.cyan
        spin.translatesAutoresizingMaskIntoConstraints = false
        spin.startAnimating()
        view.addSubview(spin)
        NSLayoutConstraint.activate([
            spin.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spin.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }
}
