import Foundation

enum PrayerMovement: String, CaseIterable {
    case niyet = "Niyet"
    case tekbir = "Tekbir"
    case kiyam = "Kıyam"
    case ruku = "Rükû"
    case rukuKalkis = "Rükû'dan Kalkış"
    case secde = "Secde"
    case secdeKalkis = "Secde'den Kalkış"
    case oturma = "Oturma"
    case selam = "Selam"
    
    var description: String {
        switch self {
        case .niyet:
            return "Namaz kılmaya niyet edin"
        case .tekbir:
            return "Allahu Ekber deyin ve ellerinizi kaldırın"
        case .kiyam:
            return "Ayakta durun ve sure okuyun"
        case .ruku:
            return "Ellerinizi dizlerinize koyun ve eğilin"
        case .rukuKalkis:
            return "Rükû'dan kalkarken 'Semi'allahu limen hamideh' deyin"
        case .secde:
            return "Yere secde edin, alnınız ve burnunuz yere değsin"
        case .secdeKalkis:
            return "Secde'den kalkın ve oturun"
        case .oturma:
            return "Oturarak Tahiyyat okuyun"
        case .selam:
            return "Sağa ve sola selam verin"
        }
    }
    
    var icon: String {
        switch self {
        case .niyet: return "heart.fill"
        case .tekbir: return "hand.raised.fill"
        case .kiyam: return "figure.stand"
        case .ruku: return "arrow.down.circle.fill"
        case .rukuKalkis: return "arrow.up.circle.fill"
        case .secde: return "arrow.down.square.fill"
        case .secdeKalkis: return "arrow.up.square.fill"
        case .oturma: return "figure.seated.side"
        case .selam: return "hand.wave.fill"
        }
    }
    
    var duration: TimeInterval {
        switch self {
        case .niyet: return 2.0
        case .tekbir: return 1.0
        case .kiyam: return 10.0
        case .ruku: return 3.0
        case .rukuKalkis: return 2.0
        case .secde: return 3.0
        case .secdeKalkis: return 1.0
        case .oturma: return 5.0
        case .selam: return 2.0
        }
    }
}

struct PrayerStep: Identifiable {
    let id: UUID
    let movement: PrayerMovement
    let surahs: [SurahInfo]
    let rekatNumber: Int
    let isFirstRekat: Bool
    let isLastRekat: Bool
    
    init(movement: PrayerMovement, surahs: [SurahInfo] = [], rekatNumber: Int, isFirstRekat: Bool = false, isLastRekat: Bool = false) {
        self.id = UUID()
        self.movement = movement
        self.surahs = surahs
        self.rekatNumber = rekatNumber
        self.isFirstRekat = isFirstRekat
        self.isLastRekat = isLastRekat
    }
}

struct DetailedPrayerGuide {
    static func getDetailedSteps(for prayerType: PrayerType, rekatNumber: Int, rekatType: RekatInfo.RekatType, difficulty: PrayerGuideStep.Difficulty) -> [PrayerStep] {
        var steps: [PrayerStep] = []
        let surahs = PrayerGuide.getSurahsForRekat(rekatNumber: rekatNumber, type: rekatType, difficulty: difficulty)
        
        if rekatNumber == 1 {
            steps.append(PrayerStep(movement: .niyet, rekatNumber: rekatNumber, isFirstRekat: true))
        }
        
        steps.append(PrayerStep(movement: .tekbir, rekatNumber: rekatNumber))
        steps.append(PrayerStep(movement: .kiyam, surahs: surahs, rekatNumber: rekatNumber))
        steps.append(PrayerStep(movement: .ruku, rekatNumber: rekatNumber))
        steps.append(PrayerStep(movement: .rukuKalkis, rekatNumber: rekatNumber))
        steps.append(PrayerStep(movement: .secde, rekatNumber: rekatNumber))
        steps.append(PrayerStep(movement: .secdeKalkis, rekatNumber: rekatNumber))
        steps.append(PrayerStep(movement: .secde, rekatNumber: rekatNumber))
        steps.append(PrayerStep(movement: .secdeKalkis, rekatNumber: rekatNumber))
        
        if rekatNumber == 2 || rekatNumber == 4 {
            steps.append(PrayerStep(movement: .kiyam, surahs: surahs, rekatNumber: rekatNumber))
            steps.append(PrayerStep(movement: .ruku, rekatNumber: rekatNumber))
            steps.append(PrayerStep(movement: .rukuKalkis, rekatNumber: rekatNumber))
            steps.append(PrayerStep(movement: .secde, rekatNumber: rekatNumber))
            steps.append(PrayerStep(movement: .secdeKalkis, rekatNumber: rekatNumber))
            steps.append(PrayerStep(movement: .secde, rekatNumber: rekatNumber))
            steps.append(PrayerStep(movement: .secdeKalkis, rekatNumber: rekatNumber))
        }
        
        if rekatNumber == 2 || rekatNumber == 4 {
            steps.append(PrayerStep(movement: .oturma, rekatNumber: rekatNumber, isLastRekat: true))
        }
        
        if rekatNumber == 2 || rekatNumber == 4 {
            steps.append(PrayerStep(movement: .selam, rekatNumber: rekatNumber, isLastRekat: true))
        }
        
        return steps
    }
}
