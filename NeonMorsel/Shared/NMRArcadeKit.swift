import UIKit

enum NMRPalette {
    static let void = UIColor(red: 10 / 255, green: 6 / 255, blue: 20 / 255, alpha: 1)
    static let magenta = UIColor(red: 1, green: 43 / 255, blue: 214 / 255, alpha: 1)
    static let cyan = UIColor(red: 43 / 255, green: 1, blue: 242 / 255, alpha: 1)
    static let lime = UIColor(red: 182 / 255, green: 1, blue: 43 / 255, alpha: 1)
    static let violet = UIColor(red: 155 / 255, green: 92 / 255, blue: 1, alpha: 1)
    static let mist = UIColor(red: 244 / 255, green: 240 / 255, blue: 1, alpha: 1)
    static let dim = UIColor(red: 36 / 255, green: 28 / 255, blue: 58 / 255, alpha: 1)
}

enum NMRTypeface {
    static func regular(_ size: CGFloat) -> UIFont {
        UIFont(name: "Nunito-Regular", size: size) ?? .systemFont(ofSize: size)
    }

    static func bold(_ size: CGFloat) -> UIFont {
        UIFont(name: "Nunito-Bold", size: size) ?? .boldSystemFont(ofSize: size)
    }

    static func extra(_ size: CGFloat) -> UIFont {
        UIFont(name: "Nunito-ExtraBold", size: size) ?? .systemFont(ofSize: size, weight: .heavy)
    }
}

enum NMRDayStamp {
    private static let stamp: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    static var today: String { stamp.string(from: Date()) }

    static func key(_ date: Date) -> String { stamp.string(from: date) }

    static func date(from key: String) -> Date? { stamp.date(from: key) }

    static func shift(_ key: String, days: Int) -> String {
        guard let date = date(from: key),
              let next = Calendar.current.date(byAdding: .day, value: days, to: date) else { return key }
        return Self.key(next)
    }
}

extension Notification.Name {
    static let nmrArcadeMutated = Notification.Name("nmrArcadeMutated")
}

enum NMRArcadeCanvas {
    static func installChrome() {
        let bar = UINavigationBarAppearance()
        bar.configureWithOpaqueBackground()
        bar.backgroundColor = NMRPalette.void
        bar.titleTextAttributes = [
            .foregroundColor: NMRPalette.cyan,
            .font: NMRTypeface.extra(18)
        ]
        bar.shadowColor = NMRPalette.magenta
        UINavigationBar.appearance().standardAppearance = bar
        UINavigationBar.appearance().scrollEdgeAppearance = bar
        UINavigationBar.appearance().tintColor = NMRPalette.magenta
        UITableView.appearance().backgroundColor = .clear
        UITableViewCell.appearance().backgroundColor = NMRPalette.dim
    }

    static func paint(_ view: UIView) {
        view.backgroundColor = NMRPalette.void
        if view.viewWithTag(8801) == nil {
            let texture = UIImageView(image: UIImage(named: "NMRTexGrid"))
            texture.tag = 8801
            texture.contentMode = .scaleAspectFill
            texture.alpha = 0.28
            texture.translatesAutoresizingMaskIntoConstraints = false
            view.insertSubview(texture, at: 0)
            NSLayoutConstraint.activate([
                texture.topAnchor.constraint(equalTo: view.topAnchor),
                texture.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                texture.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                texture.bottomAnchor.constraint(equalTo: view.bottomAnchor)
            ])
        }
        if view.viewWithTag(8802) == nil {
            let scan = UIImageView(image: UIImage(named: "NMRTexScanline"))
            scan.tag = 8802
            scan.contentMode = .scaleToFill
            scan.alpha = 0.12
            scan.isUserInteractionEnabled = false
            scan.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(scan)
            NSLayoutConstraint.activate([
                scan.topAnchor.constraint(equalTo: view.topAnchor),
                scan.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                scan.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                scan.bottomAnchor.constraint(equalTo: view.bottomAnchor)
            ])
        }
    }

    static func neonButton(_ title: String, glow: UIColor) -> UIButton {
        let button = UIButton(type: .custom)
        button.setTitle(title, for: .normal)
        button.setTitleColor(NMRPalette.void, for: .normal)
        button.titleLabel?.font = NMRTypeface.extra(14)
        button.backgroundColor = glow
        button.layer.cornerRadius = 8
        button.layer.borderWidth = 2
        button.layer.borderColor = NMRPalette.mist.withAlphaComponent(0.35).cgColor
        button.layer.shadowColor = glow.cgColor
        button.layer.shadowRadius = 8
        button.layer.shadowOpacity = 0.8
        button.layer.shadowOffset = .zero
        button.setBackgroundImage(nil, for: .normal)
        button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 10, bottom: 8, right: 10)
        return button
    }

    static func mistLabel(size: CGFloat, extra: Bool = false) -> UILabel {
        let label = UILabel()
        label.textColor = NMRPalette.mist
        label.font = extra ? NMRTypeface.extra(size) : NMRTypeface.bold(size)
        label.numberOfLines = 0
        return label
    }

    static func bar() -> UIProgressView {
        let bar = UIProgressView(progressViewStyle: .bar)
        bar.trackTintColor = NMRPalette.dim
        bar.progressTintColor = NMRPalette.cyan
        bar.layer.cornerRadius = 3
        bar.clipsToBounds = true
        return bar
    }
}

enum NMRMenuPage: String, CaseIterable {
    case today = "TODAY"
    case eaten = "EATEN"
    case plan = "PLAN"
    case wish = "WISH"
    case scan = "SCAN"
    case settings = "SETTINGS"

    var storyboardID: String {
        switch self {
        case .today: "NMRTodayViewController"
        case .eaten: "NMREatenViewController"
        case .plan: "NMRPlanViewController"
        case .wish: "NMRWishViewController"
        case .scan: "NMRScanViewController"
        case .settings: "NMRSettingsViewController"
        }
    }
}

@MainActor
protocol NMRDeckHost: AnyObject {
    func nmrToggleDeck()
    func nmrShow(_ page: NMRMenuPage)
    func nmrPushSearch()
    func nmrPushDetail(_ card: NMRFuelCard)
}
