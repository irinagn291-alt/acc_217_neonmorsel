import Foundation

enum NMRSlot: String, CaseIterable, Sendable {
    case stage1 = "STAGE 1"
    case stage2 = "STAGE 2"
    case boss = "BOSS"
    case bonus = "BONUS"

    var allowsPlan: Bool { self != .bonus }

    var artName: String {
        switch self {
        case .stage1: "NMRSlotStage1"
        case .stage2: "NMRSlotStage2"
        case .boss: "NMRSlotBoss"
        case .bonus: "NMRSlotBonus"
        }
    }
}

enum NMRFuelMath {
    static let kjBridge = 4.184

    static func portion(_ perHundred: Double, grams: Double) -> Double {
        guard perHundred.isFinite, grams.isFinite else { return 0 }
        return (perHundred * grams) / 100.0
    }

    static func kcal(fromKiloJoules kiloJoules: Double) -> Double {
        guard kiloJoules.isFinite, kiloJoules > 0 else { return 0 }
        return kiloJoules / kjBridge
    }

    static func plate(card: NMRFuelCard, grams: Double) -> (kcal: Double, protein: Double, carbs: Double, fat: Double) {
        (
            portion(card.kcalHundred, grams: grams),
            portion(card.proteinHundred, grams: grams),
            portion(card.carbHundred, grams: grams),
            portion(card.fatHundred, grams: grams)
        )
    }
}

enum NMRBarcodeGlyph {
    static func distill(_ raw: String) -> String? {
        let candidate = extract(from: raw)
        let digits = candidate.filter(\.isNumber)
        guard (8...14).contains(digits.count) else { return nil }
        if digits.count == 12 { return "0" + digits }
        return digits
    }

    private static func extract(from raw: String) -> String {
        if let comps = URLComponents(string: raw) {
            let keys = ["ean", "gtin", "barcode", "code"]
            if let items = comps.queryItems {
                for key in keys {
                    if let value = items.first(where: { $0.name.lowercased() == key })?.value, !value.isEmpty {
                        return value
                    }
                }
            }
            if let last = comps.path.split(separator: "/").map(String.init).last, last.contains(where: \.isNumber) {
                return last
            }
        }
        return raw
    }
}

struct NMRFuelCard: Hashable, Sendable, Identifiable {
    var id: String { sku }
    let sku: String
    let title: String
    let brand: String
    let barcode: String
    let kcalHundred: Double
    let proteinHundred: Double
    let carbHundred: Double
    let fatHundred: Double
    let artName: String?
}

struct NMRBiteSnapshot: Hashable, Sendable, Identifiable {
    let id: UUID
    let dayKey: String
    let slot: NMRSlot
    let sku: String
    let title: String
    let grams: Double
    let kcal: Double
    let protein: Double
    let carbs: Double
    let fat: Double
}

struct NMRFuelGoals: Hashable, Sendable {
    var kcal: Double
    var protein: Double
    var carbs: Double
    var fat: Double

    static let arcadeDefault = NMRFuelGoals(kcal: 2150, protein: 92, carbs: 248, fat: 71)
}

struct NMRArcadeSnapshot: Hashable, Sendable {
    var xp: Int
    var streak: Int
    var lastPlayDay: String
    var badges: [String]
    var onboardingDone: Bool
    var demoSeeded: Bool
}

struct NMRSlotCard: Hashable, Sendable {
    let slot: NMRSlot
    let kcal: Double
    let bites: Int
}

enum NMRArcadeShelf {
    static let tiles: [NMRFuelCard] = [
        NMRFuelCard(sku: "nmr-ramen", title: "Neon Ramen Cup", brand: "Stage Kitchen", barcode: "9900000000017", kcalHundred: 436, proteinHundred: 10, carbHundred: 62, fatHundred: 16, artName: "NMRFoodRamen"),
        NMRFuelCard(sku: "nmr-burger", title: "Pixel Burger Patty", brand: "Bit Grill", barcode: "9900000000024", kcalHundred: 295, proteinHundred: 17, carbHundred: 24, fatHundred: 16, artName: "NMRFoodBurger"),
        NMRFuelCard(sku: "nmr-sushi", title: "Glow Sushi Roll", brand: "Cyan Dock", barcode: "9900000000031", kcalHundred: 145, proteinHundred: 6, carbHundred: 21, fatHundred: 3.5, artName: "NMRFoodSushi"),
        NMRFuelCard(sku: "nmr-cola", title: "Arcade Cola Can", brand: "Volt Fizz", barcode: "9900000000048", kcalHundred: 42, proteinHundred: 0, carbHundred: 10.6, fatHundred: 0, artName: "NMRFoodCola"),
        NMRFuelCard(sku: "nmr-apple", title: "Cyber Apple", brand: "Grid Orchard", barcode: "9900000000055", kcalHundred: 52, proteinHundred: 0.3, carbHundred: 14, fatHundred: 0.2, artName: "NMRFoodApple"),
        NMRFuelCard(sku: "nmr-taco", title: "Volt Taco", brand: "Lime Alley", barcode: "9900000000062", kcalHundred: 226, proteinHundred: 9, carbHundred: 20, fatHundred: 12, artName: "NMRFoodTaco"),
        NMRFuelCard(sku: "nmr-yogurt", title: "Plasma Yogurt", brand: "Pink Lab", barcode: "9900000000079", kcalHundred: 73, proteinHundred: 4, carbHundred: 9, fatHundred: 2.5, artName: "NMRFoodYogurt"),
        NMRFuelCard(sku: "nmr-banana", title: "Bit Banana", brand: "Yellow Pixel", barcode: "9900000000086", kcalHundred: 89, proteinHundred: 1.1, carbHundred: 23, fatHundred: 0.3, artName: "NMRFoodBanana")
    ]

    static func tile(sku: String) -> NMRFuelCard? {
        tiles.first { $0.sku == sku }
    }
}

enum NMRBadgeID {
    static let firstCoin = "FIRST_COIN"
    static let combo3 = "COMBO_3"
    static let combo7 = "COMBO_7"
    static let bossClear = "BOSS_CLEAR"
    static let bonusSnack = "BONUS_SNACK"
    static let wishMaker = "WISH_MAKER"
    static let scanAce = "SCAN_ACE"
    static let centurion = "CENTURION"
}
