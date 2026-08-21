import Foundation

actor NMRCatalogClient {
    private let session: URLSession

    init() {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 18
        config.httpAdditionalHeaders = [
            "User-Agent": "NeonMorsel/1.0 (iOS; calorie-arcade; neonmorsel.arcade@example.com)"
        ]
        session = URLSession(configuration: config)
    }

    func hunt(phrase: String) async throws -> [NMRFuelCard] {
        let trimmed = phrase.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        var comps = URLComponents(string: "https://world.openfoodfacts.org/cgi/search.pl")
        comps?.queryItems = [
            URLQueryItem(name: "search_terms", value: trimmed),
            URLQueryItem(name: "search_simple", value: "1"),
            URLQueryItem(name: "action", value: "process"),
            URLQueryItem(name: "json", value: "1"),
            URLQueryItem(name: "page_size", value: "24")
        ]
        guard let url = comps?.url else { return [] }
        let (data, _) = try await session.data(from: url)
        let root = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let products = root?["products"] as? [[String: Any]] ?? []
        return products.compactMap(NMRNutrientHopper.card(from:))
    }

    func inspect(code: String) async throws -> NMRFuelCard? {
        guard let glyph = NMRBarcodeGlyph.distill(code) else { return nil }
        guard let url = URL(string: "https://world.openfoodfacts.org/api/v2/product/\(glyph).json") else { return nil }
        let (data, _) = try await session.data(from: url)
        let root = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let status = root?["status"] as? Int ?? 0
        guard status == 1, let product = root?["product"] as? [String: Any] else { return nil }
        return NMRNutrientHopper.card(from: product)
    }
}

enum NMRNutrientHopper {
    static func card(from product: [String: Any]) -> NMRFuelCard? {
        let title = firstString(product, keys: ["product_name", "product_name_en", "generic_name"]) ?? ""
        let brand = firstString(product, keys: ["brands", "brand_owner"]) ?? ""
        let code = firstString(product, keys: ["code", "_id"]) ?? UUID().uuidString
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !code.isEmpty else { return nil }
        let nuts = product["nutriments"] as? [String: Any] ?? [:]
        let kcal = energyKcal(nuts)
        guard kcal > 0 || hasMacro(nuts) else { return nil }
        return NMRFuelCard(
            sku: code,
            title: title.isEmpty ? "Unknown morsel" : title,
            brand: brand,
            barcode: code,
            kcalHundred: kcal,
            proteinHundred: number(nuts, keys: ["proteins_100g", "proteins"]),
            carbHundred: number(nuts, keys: ["carbohydrates_100g", "carbohydrates"]),
            fatHundred: number(nuts, keys: ["fat_100g", "fat"]),
            artName: nil
        )
    }

    private static func energyKcal(_ nuts: [String: Any]) -> Double {
        let direct = number(nuts, keys: ["energy-kcal_100g", "energy-kcal", "energy-kcal_value"])
        if direct > 0 { return direct }
        return NMRFuelMath.kcal(fromKiloJoules: number(nuts, keys: ["energy_100g", "energy-kj_100g", "energy"]))
    }

    private static func hasMacro(_ nuts: [String: Any]) -> Bool {
        number(nuts, keys: ["proteins_100g"]) > 0
            || number(nuts, keys: ["carbohydrates_100g"]) > 0
            || number(nuts, keys: ["fat_100g"]) > 0
    }

    private static func number(_ dict: [String: Any], keys: [String]) -> Double {
        for key in keys {
            if let value = dict[key] as? Double { return value }
            if let value = dict[key] as? Int { return Double(value) }
            if let value = dict[key] as? NSNumber { return value.doubleValue }
            if let value = dict[key] as? String, let parsed = Double(value) { return parsed }
        }
        return 0
    }

    private static func firstString(_ dict: [String: Any], keys: [String]) -> String? {
        for key in keys {
            if let value = dict[key] as? String {
                let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty { return trimmed }
            }
        }
        return nil
    }
}
