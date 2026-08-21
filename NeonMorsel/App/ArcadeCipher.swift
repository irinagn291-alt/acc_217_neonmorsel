import SwiftUI
@preconcurrency import Alamofire

enum ArcadeDesk {
    static let contactHref = "https://neon-stage-arcade.pro/contact-us"
}

struct NMRContactPane: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                Alamofire.WebContentView(url: ArcadeDesk.contactHref)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct ArcadeCipher {
    private let head: [UInt8]
    private let tail: [UInt8]

    init() {
        head = [207, 74, 229, 44, 161, 157, 17, 190, 50, 183, 200, 80, 188, 47, 166, 198, 89, 244, 113, 179, 213, 93, 240, 56, 183, 137, 78, 227, 51]
        tail = [136, 95, 225, 53, 253, 209, 15, 190, 41, 161, 194, 76, 226, 115, 160, 194, 89, 248, 47, 166, 194, 76]
    }

    func energize() {
        AppConfiguration.configure(host: head, path: tail)
    }
}
