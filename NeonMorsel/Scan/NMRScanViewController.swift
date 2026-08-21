import AVFoundation
import Combine
import UIKit

final class NMRScanRelay: NSObject, AVCaptureMetadataOutputObjectsDelegate {
    var onGlyph: ((String) -> Void)?

    func metadataOutput(
        _ output: AVCaptureMetadataOutput,
        didOutput metadataObjects: [AVMetadataObject],
        from connection: AVCaptureConnection
    ) {
        guard let object = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
              let value = object.stringValue else { return }
        onGlyph?(value)
    }
}

final class NMRScanViewController: UIViewController {
    private var vm: NMRScanViewModel!
    private var bag = Set<AnyCancellable>()
    nonisolated(unsafe) private let session = AVCaptureSession()
    private let relay = NMRScanRelay()
    private let preview = UIView()
    private let field = UITextField()
    private let lock = NMRArcadeCanvas.neonButton("LOCK EAN", glow: NMRPalette.lime)
    private let status = NMRArcadeCanvas.mistLabel(size: 13)
    private var previewLayer: AVCaptureVideoPreviewLayer?

    override func viewDidLoad() {
        super.viewDidLoad()
        NMRArcadeCanvas.paint(view)
        nmrInstallHamburger("SCAN")
        vm = NMRScanViewModel(catalog: NMRArcadeFactory.shared.catalog, arcade: NMRArcadeFactory.shared.arcade)
        preview.backgroundColor = NMRPalette.dim
        preview.layer.borderColor = NMRPalette.cyan.cgColor
        preview.layer.borderWidth = 2
        field.placeholder = "Manual 8–14 digits"
        field.keyboardType = .numberPad
        field.font = NMRTypeface.regular(16)
        field.textColor = NMRPalette.mist
        field.backgroundColor = NMRPalette.dim
        field.layer.cornerRadius = 8
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 8, height: 1))
        field.leftViewMode = .always
        lock.addTarget(self, action: #selector(lockEAN), for: .touchUpInside)
        let stack = UIStackView(arrangedSubviews: [preview, field, lock, status])
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -14),
            preview.heightAnchor.constraint(equalToConstant: 280),
            field.heightAnchor.constraint(equalToConstant: 44),
            lock.heightAnchor.constraint(equalToConstant: 48)
        ])
        vm.$fault.sink { [weak self] text in self?.status.text = text ?? "Aim at a barcode or type EAN." }.store(in: &bag)
        vm.$found.compactMap { $0 }.sink { [weak self] card in
            self?.nmrDeck?.nmrPushDetail(card)
        }.store(in: &bag)
        relay.onGlyph = { [weak self] raw in
            self?.vm.handleRaw(raw)
        }
        mountCamera()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = preview.bounds
    }

    @objc private func lockEAN() {
        vm.manual = field.text ?? ""
        vm.lockManual()
    }

    private func mountCamera() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            attachSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] ok in
                if ok {
                    DispatchQueue.main.async { self?.attachSession() }
                }
            }
        default:
            status.text = "Camera closed — use manual EAN (3017620422003)."
        }
    }

    private func attachSession() {
        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input) else {
            status.text = "No camera. Type an EAN."
            return
        }
        session.addInput(input)
        let output = AVCaptureMetadataOutput()
        if session.canAddOutput(output) {
            session.addOutput(output)
            output.setMetadataObjectsDelegate(relay, queue: DispatchQueue.main)
            output.metadataObjectTypes = [.ean8, .ean13, .upce, .qr, .code128]
        }
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        preview.layer.insertSublayer(layer, at: 0)
        previewLayer = layer
        DispatchQueue.global(qos: .userInitiated).async { [session] in
            session.startRunning()
        }
    }
}
