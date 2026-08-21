import Combine
import Foundation

@MainActor
final class NMRScanViewModel: ObservableObject {
    @Published var manual = ""
    @Published private(set) var busy = false
    @Published private(set) var fault: String?
    @Published private(set) var found: NMRFuelCard?

    private let catalog: NMRCatalogClient
    private let arcade: NMRArcadeEngine
    private var lastGlyph: String?

    init(catalog: NMRCatalogClient, arcade: NMRArcadeEngine) {
        self.catalog = catalog
        self.arcade = arcade
    }

    func lockManual() {
        resolve(manual)
    }

    func handleRaw(_ raw: String) {
        resolve(raw)
    }

    private func resolve(_ raw: String) {
        guard let glyph = NMRBarcodeGlyph.distill(raw) else {
            fault = "Need 8–14 digits."
            return
        }
        guard glyph != lastGlyph else { return }
        lastGlyph = glyph
        busy = true
        fault = nil
        Task { [weak self] in
            guard let self else { return }
            do {
                if let card = try await catalog.inspect(code: glyph) {
                    self.found = card
                    self.arcade.registerScan()
                    self.busy = false
                } else if let shelf = NMRArcadeShelf.tiles.first(where: { $0.barcode == glyph }) {
                    self.found = shelf
                    self.arcade.registerScan()
                    self.busy = false
                } else {
                    self.busy = false
                    self.fault = "Code \(glyph) is not in the cabinet."
                }
            } catch {
                self.busy = false
                self.fault = "Scan hop failed."
            }
        }
    }
}
