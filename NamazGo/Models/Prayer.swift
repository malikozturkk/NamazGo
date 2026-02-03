import Foundation

enum PrayerType: String, CaseIterable, Codable, Identifiable {
    case sabah = "Sabah"
    case ogle = "Öğle"
    case ikindi = "İkindi"
    case aksam = "Akşam"
    case yatsi = "Yatsı"
    case cuma = "Cuma"
    case bayram = "Bayram"
    case teravih = "Teravih"
    case kadir = "Kadir Gecesi"
    
    var id: String { rawValue }
    var displayName: String { rawValue }
    
    var xpValue: Int {
        switch self {
        case .sabah: return 50
        case .ogle, .ikindi, .aksam, .yatsi: return 30
        case .cuma: return 40
        case .bayram: return 60
        case .teravih: return 35
        case .kadir: return 100
        }
    }
    
    var rekats: PrayerRekats {
        switch self {
        case .sabah:
            return PrayerRekats(farz: 2, sunnet: 2)
        case .ogle:
            return PrayerRekats(farz: 4, sunnet: 4)
        case .ikindi:
            return PrayerRekats(farz: 4, sunnet: 4)
        case .aksam:
            return PrayerRekats(farz: 3, sunnet: 2)
        case .yatsi:
            return PrayerRekats(farz: 4, sunnet: 2, vitr: 3)
        case .cuma:
            return PrayerRekats(farz: 2, sunnet: 4)
        case .bayram:
            return PrayerRekats(farz: 2, sunnet: 2)
        case .teravih:
            return PrayerRekats(farz: 0, sunnet: 20)
        case .kadir:
            return PrayerRekats(farz: 0, sunnet: 0)
        }
    }
    
    var timeRange: (start: Int, end: Int)? {
        switch self {
        case .sabah: return (5, 7)
        case .ogle: return (12, 15)
        case .ikindi: return (15, 18)
        case .aksam: return (18, 20)
        case .yatsi: return (20, 23)
        default: return nil
        }
    }
}

struct PrayerRekats: Codable {
    let farz: Int
    let sunnet: Int
    var vitr: Int = 0
    
    var total: Int {
        farz + sunnet + vitr
    }
}

struct Prayer: Identifiable, Codable {
    let id: UUID
    let type: PrayerType
    let date: Date
    var isCompleted: Bool
    
    init(type: PrayerType, date: Date = Date(), isCompleted: Bool = false) {
        self.id = UUID()
        self.type = type
        self.date = date
        self.isCompleted = isCompleted
    }
}
