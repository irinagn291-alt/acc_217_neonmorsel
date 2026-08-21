import CoreData

@objc(NMRLoggedMorsel)
final class NMRLoggedMorsel: NSManagedObject {
    @NSManaged var morselID: UUID
    @NSManaged var dayKey: String
    @NSManaged var slotRaw: String
    @NSManaged var sku: String
    @NSManaged var titleText: String
    @NSManaged var gramsValue: Double
    @NSManaged var kcalValue: Double
    @NSManaged var proteinValue: Double
    @NSManaged var carbValue: Double
    @NSManaged var fatValue: Double
    @NSManaged var stampedAt: Date
}

@objc(NMRQueuedMorsel)
final class NMRQueuedMorsel: NSManagedObject {
    @NSManaged var morselID: UUID
    @NSManaged var dayKey: String
    @NSManaged var slotRaw: String
    @NSManaged var sku: String
    @NSManaged var titleText: String
    @NSManaged var gramsValue: Double
    @NSManaged var kcalValue: Double
    @NSManaged var proteinValue: Double
    @NSManaged var carbValue: Double
    @NSManaged var fatValue: Double
    @NSManaged var stampedAt: Date
}

@objc(NMRWishMorsel)
final class NMRWishMorsel: NSManagedObject {
    @NSManaged var sku: String
    @NSManaged var titleText: String
    @NSManaged var brandText: String
    @NSManaged var barcode: String
    @NSManaged var kcalHundred: Double
    @NSManaged var proteinHundred: Double
    @NSManaged var carbHundred: Double
    @NSManaged var fatHundred: Double
    @NSManaged var artName: String?
}

@objc(NMRArcadeBoard)
final class NMRArcadeBoard: NSManagedObject {
    @NSManaged var xpValue: Int64
    @NSManaged var streakValue: Int64
    @NSManaged var lastPlayDay: String
    @NSManaged var badgesCSV: String
    @NSManaged var onboardingDone: Bool
    @NSManaged var demoSeeded: Bool
    @NSManaged var goalKcal: Double
    @NSManaged var goalProtein: Double
    @NSManaged var goalCarb: Double
    @NSManaged var goalFat: Double
}
