import Combine
import UIKit

final class NMROnboardingViewController: UIViewController {
    private let vm = NMROnboardingViewModel()
    private var bag = Set<AnyCancellable>()
    private let art = UIImageView()
    private let titleLabel = NMRArcadeCanvas.mistLabel(size: 26, extra: true)
    private let body = NMRArcadeCanvas.mistLabel(size: 16)
    private let dots = UIPageControl()
    private let nextButton = NMRArcadeCanvas.neonButton("NEXT", glow: NMRPalette.cyan)
    private let skip = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        NMRArcadeCanvas.paint(view)
        art.contentMode = .scaleAspectFit
        titleLabel.textColor = NMRPalette.magenta
        body.textColor = NMRPalette.mist
        dots.numberOfPages = vm.pages.count
        dots.currentPageIndicatorTintColor = NMRPalette.cyan
        dots.pageIndicatorTintColor = NMRPalette.dim
        nextButton.addTarget(self, action: #selector(advance), for: .touchUpInside)
        skip.setTitle("SKIP", for: .normal)
        skip.setTitleColor(NMRPalette.violet, for: .normal)
        skip.titleLabel?.font = NMRTypeface.bold(14)
        skip.addTarget(self, action: #selector(finish), for: .touchUpInside)
        let stack = UIStackView(arrangedSubviews: [art, titleLabel, body, dots, nextButton, skip])
        stack.axis = .vertical
        stack.spacing = 14
        stack.alignment = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            art.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.38),
            nextButton.heightAnchor.constraint(equalToConstant: 50)
        ])
        vm.$index.sink { [weak self] _ in self?.paint() }.store(in: &bag)
        paint()
    }

    @objc private func advance() {
        if vm.advance() { finish() }
        nextButton.setTitle(vm.isLast ? "PLAY" : "NEXT", for: .normal)
        paint()
    }

    @objc private func finish() {
        let factory = NMRArcadeFactory.shared
        factory.store.markOnboardingDone()
        let shell: NMRArcadeShellController = factory.make("NMRArcadeShellController")
        view.window?.rootViewController = shell
    }

    private func paint() {
        let page = vm.page
        art.image = UIImage(named: page.art)
        titleLabel.text = page.title
        body.text = page.body
        dots.currentPage = vm.index
        nextButton.setTitle(vm.isLast ? "PLAY" : "NEXT", for: .normal)
    }
}
