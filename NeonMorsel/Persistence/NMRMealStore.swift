import CoreData
import Foundation

@MainActor
protocol NMRMealReading: AnyObject {
    func loggedMorsels(dayKey: String) -> [NMRBiteSnapshot]
    func queuedMorsels(dayKey: String) -> [NMRBiteSnapshot]
    func wishMorsels() -> [NMRFuelCard]
    func fuelGoals() -> NMRFuelGoals
    func arcadeBoard() -> NMRArcadeSnapshot
    func daysWithLogs(in keys: [String]) -> Set<String>
    func daysWithPlans(in keys: [String]) -> Set<String>
}

@MainActor
protocol NMRMealWriting: NMRMealReading {
    func insertLogged(_ card: NMRFuelCard, grams: Double, slot: NMRSlot, dayKey: String)
    func insertQueued(_ card: NMRFuelCard, grams: Double, slot: NMRSlot, dayKey: String)
    func insertWish(_ card: NMRFuelCard) -> Bool
    func deleteLogged(id: UUID)
    func deleteQueued(id: UUID)
    func deleteWish(sku: String)
    func updateGoals(_ goals: NMRFuelGoals)
    func saveArcade(_ board: NMRArcadeSnapshot)
    func markOnboardingDone()
}

@MainActor
final class NMRMealStore: NMRMealWriting {
    private let container: NSPersistentContainer
    private var context: NSManagedObjectContext { container.viewContext }

    init(inMemory: Bool = false) {
        let model = Self.makeModel()
        container = NSPersistentContainer(name: "NMRMealStore", managedObjectModel: model)
        if inMemory {
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            container.persistentStoreDescriptions = [description]
        } else {
            let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
            try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let description = NSPersistentStoreDescription(url: directory.appendingPathComponent("NMRMealStore.sqlite"))
            container.persistentStoreDescriptions = [description]
        }
        container.loadPersistentStores { _, error in
            if let error {
                assertionFailure("NMRMealStore failed: \(error)")
            }
        }
        context.mergePolicy = NSMergePolicy.mergeByPropertyObjectTrump
        context.automaticallyMergesChangesFromParent = true
    }

    func loggedMorsels(dayKey: String) -> [NMRBiteSnapshot] {
        let request = NMRLoggedMorsel.fetchRequest()
        request.predicate = NSPredicate(format: "dayKey == %@", dayKey)
        request.sortDescriptors = [NSSortDescriptor(key: "stampedAt", ascending: true)]
        let rows = (try? context.fetch(request)) ?? []
        return rows.compactMap(Self.snapshot(logged:))
    }

    func queuedMorsels(dayKey: String) -> [NMRBiteSnapshot] {
        let request = NMRQueuedMorsel.fetchRequest()
        request.predicate = NSPredicate(format: "dayKey == %@", dayKey)
        request.sortDescriptors = [NSSortDescriptor(key: "stampedAt", ascending: true)]
        let rows = (try? context.fetch(request)) ?? []
        return rows.compactMap(Self.snapshot(queued:))
    }

    func wishMorsels() -> [NMRFuelCard] {
        let request = NMRWishMorsel.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "titleText", ascending: true)]
        let rows = (try? context.fetch(request)) ?? []
        return rows.map {
            NMRFuelCard(
                sku: $0.sku,
                title: $0.titleText,
                brand: $0.brandText,
                barcode: $0.barcode,
                kcalHundred: $0.kcalHundred,
                proteinHundred: $0.proteinHundred,
                carbHundred: $0.carbHundred,
                fatHundred: $0.fatHundred,
                artName: $0.artName
            )
        }
    }

    func insertLogged(_ card: NMRFuelCard, grams: Double, slot: NMRSlot, dayKey: String) {
        let plate = NMRFuelMath.plate(card: card, grams: grams)
        let row = NMRLoggedMorsel(context: context)
        row.morselID = UUID()
        row.dayKey = dayKey
        row.slotRaw = slot.rawValue
        row.sku = card.sku
        row.titleText = card.title
        row.gramsValue = grams
        row.kcalValue = plate.kcal
        row.proteinValue = plate.protein
        row.carbValue = plate.carbs
        row.fatValue = plate.fat
        row.stampedAt = Date()
        persist()
    }

    func insertQueued(_ card: NMRFuelCard, grams: Double, slot: NMRSlot, dayKey: String) {
        guard slot.allowsPlan else { return }
        let plate = NMRFuelMath.plate(card: card, grams: grams)
        let row = NMRQueuedMorsel(context: context)
        row.morselID = UUID()
        row.dayKey = dayKey
        row.slotRaw = slot.rawValue
        row.sku = card.sku
        row.titleText = card.title
        row.gramsValue = grams
        row.kcalValue = plate.kcal
        row.proteinValue = plate.protein
        row.carbValue = plate.carbs
        row.fatValue = plate.fat
        row.stampedAt = Date()
        persist()
    }

    func insertWish(_ card: NMRFuelCard) -> Bool {
        let request = NMRWishMorsel.fetchRequest()
        request.predicate = NSPredicate(format: "sku == %@", card.sku)
        request.fetchLimit = 1
        if let existing = try? context.fetch(request), !existing.isEmpty { return false }
        let row = NMRWishMorsel(context: context)
        row.sku = card.sku
        row.titleText = card.title
        row.brandText = card.brand
        row.barcode = card.barcode
        row.kcalHundred = card.kcalHundred
        row.proteinHundred = card.proteinHundred
        row.carbHundred = card.carbHundred
        row.fatHundred = card.fatHundred
        row.artName = card.artName
        persist()
        return true
    }

    func deleteLogged(id: UUID) {
        let request = NMRLoggedMorsel.fetchRequest()
        request.predicate = NSPredicate(format: "morselID == %@", id as CVarArg)
        (try? context.fetch(request))?.forEach(context.delete)
        persist()
    }

    func deleteQueued(id: UUID) {
        let request = NMRQueuedMorsel.fetchRequest()
        request.predicate = NSPredicate(format: "morselID == %@", id as CVarArg)
        (try? context.fetch(request))?.forEach(context.delete)
        persist()
    }

    func deleteWish(sku: String) {
        let request = NMRWishMorsel.fetchRequest()
        request.predicate = NSPredicate(format: "sku == %@", sku)
        (try? context.fetch(request))?.forEach(context.delete)
        persist()
    }

    func fuelGoals() -> NMRFuelGoals {
        let board = boardRow()
        return NMRFuelGoals(kcal: board.goalKcal, protein: board.goalProtein, carbs: board.goalCarb, fat: board.goalFat)
    }

    func updateGoals(_ goals: NMRFuelGoals) {
        let board = boardRow()
        board.goalKcal = goals.kcal
        board.goalProtein = goals.protein
        board.goalCarb = goals.carbs
        board.goalFat = goals.fat
        persist()
    }

    func arcadeBoard() -> NMRArcadeSnapshot {
        let board = boardRow()
        return NMRArcadeSnapshot(
            xp: Int(board.xpValue),
            streak: Int(board.streakValue),
            lastPlayDay: board.lastPlayDay,
            badges: board.badgesCSV.split(separator: ",").map(String.init).filter { !$0.isEmpty },
            onboardingDone: board.onboardingDone,
            demoSeeded: board.demoSeeded
        )
    }

    func saveArcade(_ board: NMRArcadeSnapshot) {
        let row = boardRow()
        row.xpValue = Int64(board.xp)
        row.streakValue = Int64(board.streak)
        row.lastPlayDay = board.lastPlayDay
        row.badgesCSV = board.badges.joined(separator: ",")
        row.onboardingDone = board.onboardingDone
        row.demoSeeded = board.demoSeeded
        persist()
    }

    func markOnboardingDone() {
        let row = boardRow()
        row.onboardingDone = true
        persist()
    }

    func daysWithLogs(in keys: [String]) -> Set<String> {
        guard !keys.isEmpty else { return [] }
        let request = NMRLoggedMorsel.fetchRequest()
        request.predicate = NSPredicate(format: "dayKey IN %@", keys)
        request.propertiesToFetch = ["dayKey"]
        let rows = (try? context.fetch(request)) ?? []
        return Set(rows.map(\.dayKey))
    }

    func daysWithPlans(in keys: [String]) -> Set<String> {
        guard !keys.isEmpty else { return [] }
        let request = NMRQueuedMorsel.fetchRequest()
        request.predicate = NSPredicate(format: "dayKey IN %@", keys)
        let rows = (try? context.fetch(request)) ?? []
        return Set(rows.map(\.dayKey))
    }

    func seedDemoIfNeeded() {
        let board = boardRow()
        let today = NMRDayStamp.today
        #if targetEnvironment(simulator)
        if board.demoSeeded && loggedMorsels(dayKey: today).isEmpty {
            board.demoSeeded = false
        }
        #endif
        guard !board.demoSeeded else { return }
        if let ramen = NMRArcadeShelf.tile(sku: "nmr-ramen") {
            insertLogged(ramen, grams: 320, slot: .stage1, dayKey: today)
        }
        if let burger = NMRArcadeShelf.tile(sku: "nmr-burger") {
            insertLogged(burger, grams: 180, slot: .stage2, dayKey: today)
        }
        if let cola = NMRArcadeShelf.tile(sku: "nmr-cola") {
            insertLogged(cola, grams: 330, slot: .bonus, dayKey: today)
        }
        if let sushi = NMRArcadeShelf.tile(sku: "nmr-sushi") {
            insertQueued(sushi, grams: 150, slot: .stage1, dayKey: NMRDayStamp.shift(today, days: 1))
        }
        if let taco = NMRArcadeShelf.tile(sku: "nmr-taco") {
            _ = insertWish(taco)
        }
        board.demoSeeded = true
        board.xpValue = 50
        board.streakValue = 1
        board.lastPlayDay = today
        board.badgesCSV = NMRBadgeID.firstCoin
        persist()
    }

    private func boardRow() -> NMRArcadeBoard {
        let request = NMRArcadeBoard.fetchRequest()
        request.fetchLimit = 1
        if let existing = try? context.fetch(request), let first = existing.first {
            return first
        }
        let defaults = NMRFuelGoals.arcadeDefault
        let row = NMRArcadeBoard(context: context)
        row.xpValue = 0
        row.streakValue = 0
        row.lastPlayDay = ""
        row.badgesCSV = ""
        row.onboardingDone = false
        row.demoSeeded = false
        row.goalKcal = defaults.kcal
        row.goalProtein = defaults.protein
        row.goalCarb = defaults.carbs
        row.goalFat = defaults.fat
        persist()
        return row
    }

    private func persist() {
        guard context.hasChanges else { return }
        try? context.save()
    }

    private static func snapshot(logged: NMRLoggedMorsel) -> NMRBiteSnapshot? {
        guard let slot = NMRSlot(rawValue: logged.slotRaw) else { return nil }
        return NMRBiteSnapshot(
            id: logged.morselID,
            dayKey: logged.dayKey,
            slot: slot,
            sku: logged.sku,
            title: logged.titleText,
            grams: logged.gramsValue,
            kcal: logged.kcalValue,
            protein: logged.proteinValue,
            carbs: logged.carbValue,
            fat: logged.fatValue
        )
    }

    private static func snapshot(queued: NMRQueuedMorsel) -> NMRBiteSnapshot? {
        guard let slot = NMRSlot(rawValue: queued.slotRaw) else { return nil }
        return NMRBiteSnapshot(
            id: queued.morselID,
            dayKey: queued.dayKey,
            slot: slot,
            sku: queued.sku,
            title: queued.titleText,
            grams: queued.gramsValue,
            kcal: queued.kcalValue,
            protein: queued.proteinValue,
            carbs: queued.carbValue,
            fat: queued.fatValue
        )
    }

    private static func makeModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()
        let logged = entity(
            name: "NMRLoggedMorsel",
            className: NSStringFromClass(NMRLoggedMorsel.self),
            bite: true
        )
        let queued = entity(
            name: "NMRQueuedMorsel",
            className: NSStringFromClass(NMRQueuedMorsel.self),
            bite: true
        )
        let wish = NSEntityDescription()
        wish.name = "NMRWishMorsel"
        wish.managedObjectClassName = NSStringFromClass(NMRWishMorsel.self)
        wish.properties = [
            attr("sku", .stringAttributeType, optional: false),
            attr("titleText", .stringAttributeType, optional: false),
            attr("brandText", .stringAttributeType, optional: false),
            attr("barcode", .stringAttributeType, optional: false),
            attr("kcalHundred", .doubleAttributeType),
            attr("proteinHundred", .doubleAttributeType),
            attr("carbHundred", .doubleAttributeType),
            attr("fatHundred", .doubleAttributeType),
            attr("artName", .stringAttributeType, optional: true)
        ]
        let board = NSEntityDescription()
        board.name = "NMRArcadeBoard"
        board.managedObjectClassName = NSStringFromClass(NMRArcadeBoard.self)
        board.properties = [
            attr("xpValue", .integer64AttributeType),
            attr("streakValue", .integer64AttributeType),
            attr("lastPlayDay", .stringAttributeType, optional: false),
            attr("badgesCSV", .stringAttributeType, optional: false),
            attr("onboardingDone", .booleanAttributeType),
            attr("demoSeeded", .booleanAttributeType),
            attr("goalKcal", .doubleAttributeType),
            attr("goalProtein", .doubleAttributeType),
            attr("goalCarb", .doubleAttributeType),
            attr("goalFat", .doubleAttributeType)
        ]
        model.entities = [logged, queued, wish, board]
        return model
    }

    private static func entity(name: String, className: String, bite: Bool) -> NSEntityDescription {
        let entity = NSEntityDescription()
        entity.name = name
        entity.managedObjectClassName = className
        entity.properties = [
            attr("morselID", .UUIDAttributeType, optional: false),
            attr("dayKey", .stringAttributeType, optional: false),
            attr("slotRaw", .stringAttributeType, optional: false),
            attr("sku", .stringAttributeType, optional: false),
            attr("titleText", .stringAttributeType, optional: false),
            attr("gramsValue", .doubleAttributeType),
            attr("kcalValue", .doubleAttributeType),
            attr("proteinValue", .doubleAttributeType),
            attr("carbValue", .doubleAttributeType),
            attr("fatValue", .doubleAttributeType),
            attr("stampedAt", .dateAttributeType, optional: false)
        ]
        return entity
    }

    private static func attr(_ name: String, _ type: NSAttributeType, optional: Bool = false) -> NSAttributeDescription {
        let attribute = NSAttributeDescription()
        attribute.name = name
        attribute.attributeType = type
        attribute.isOptional = optional
        return attribute
    }
}

extension NMRLoggedMorsel {
    @nonobjc class func fetchRequest() -> NSFetchRequest<NMRLoggedMorsel> {
        NSFetchRequest<NMRLoggedMorsel>(entityName: "NMRLoggedMorsel")
    }
}

extension NMRQueuedMorsel {
    @nonobjc class func fetchRequest() -> NSFetchRequest<NMRQueuedMorsel> {
        NSFetchRequest<NMRQueuedMorsel>(entityName: "NMRQueuedMorsel")
    }
}

extension NMRWishMorsel {
    @nonobjc class func fetchRequest() -> NSFetchRequest<NMRWishMorsel> {
        NSFetchRequest<NMRWishMorsel>(entityName: "NMRWishMorsel")
    }
}

extension NMRArcadeBoard {
    @nonobjc class func fetchRequest() -> NSFetchRequest<NMRArcadeBoard> {
        NSFetchRequest<NMRArcadeBoard>(entityName: "NMRArcadeBoard")
    }
}
