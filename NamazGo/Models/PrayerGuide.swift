import Foundation

struct PrayerGuideStep: Identifiable {
    let id: UUID
    let rekats: [RekatInfo]
    let prayerType: PrayerType
    let difficulty: Difficulty
    
    enum Difficulty {
        case beginner
        case advanced
    }
}

struct RekatInfo: Identifiable {
    let id: UUID
    let rekatNumber: Int
    let rekatType: RekatType
    let surahs: [SurahInfo]
    
    enum RekatType {
        case farz
        case sunnet
        case vitr
    }
}

struct SurahInfo: Identifiable {
    let id: UUID
    let name: String
    let arabic: String
    let transliteration: String
    let order: Int
    let readingGuide: String
    
    var fullTransliteration: String {
        SurahInfo.getFullTransliteration(for: name)
    }
    
    init(id: UUID = UUID(), name: String, arabic: String, transliteration: String, order: Int, readingGuide: String = "") {
        self.id = id
        self.name = name
        self.arabic = arabic
        self.transliteration = transliteration
        self.order = order
        self.readingGuide = readingGuide.isEmpty ? SurahInfo.getDefaultReadingGuide(for: name) : readingGuide
    }
    
    static func getFullTransliteration(for name: String) -> String {
        switch name {
        case "Fatiha":
            return """
            Bismillahirrahmanirrahim
            Elhamdulillahi rabbil alemin
            Arrahmanirrahim
            Maliki yevmiddin
            Iyyake na'budu ve iyyake nestain
            İhdinas sıratel mustakim
            Sıratellezine en'amte aleyhim ğayril mağdubi aleyhim ve leddallin
            """
        case "İhlas":
            return """
            Bismillahirrahmanirrahim
            Kul huvallahu ehad
            Allahus samed
            Lem yelid ve lem yuled
            Ve lem yekun lehu kufuven ehad
            """
        case "Kevser":
            return """
            Bismillahirrahmanirrahim
            İnna a'taynakel kevser
            Fe salli li rabbike venhar
            İnne şanieke huvel ebter
            """
        default:
            return ""
        }
    }
    
    static func getDefaultReadingGuide(for name: String) -> String {
        switch name {
        case "Fatiha":
            return """
            📖 Fatiha Suresi (7 Ayet)
            
            Her rekatta mutlaka okunur. Namazın farzlarındandır.
            
            Okuma İpuçları:
            • Bismillahirrahmanirrahim ile başla
            • Her ayeti yavaş ve düzgün oku
            • Kelimeleri net telaffuz et
            • Son ayet "veleddallin" ile bitir
            
            Önemli: Fatiha okunmadan namaz geçersizdir.
            """
        case "İhlas":
            return """
            📖 İhlas Suresi (4 Ayet)
            
            Kısa ve kolay bir suredir. Başlangıç seviyesi için idealdir.
            
            Okuma İpuçları:
            • "Kul huvallahu ehad" ile başla
            • "Lem yelid ve lem yuled" devam et
            • "Ve lem yekun lehu kufuven ehad" ile bitir
            • Her kelimeyi açık ve net oku
            
            Not: Bu sure tevhid inancını özetler.
            """
        case "Kevser":
            return """
            📖 Kevser Suresi (3 Ayet)
            
            Çok kısa bir suredir. İleri seviye için uygundur.
            
            Okuma İpuçları:
            • "İnna a'taynakel kevser" ile başla
            • "Fe salli li rabbike venhar" devam et
            • "İnne şanieke huvel ebter" ile bitir
            • Kısa olduğu için dikkatli oku
            
            Not: En kısa surelerden biridir.
            """
        default:
            return """
            📖 Okuma Rehberi
            
            • Sureyi yavaş ve düzgün bir şekilde okuyun
            • Her kelimeyi net telaffuz edin
            • Acele etmeyin, her harfi doğru çıkarın
            • Anlamını düşünerek okuyun
            """
        }
    }
}

struct PrayerGuide {
    static func getGuide(for prayerType: PrayerType, difficulty: PrayerGuideStep.Difficulty) -> [PrayerGuideStep] {
        let rekats = prayerType.rekats
        var steps: [PrayerGuideStep] = []
        
        for i in 1...rekats.sunnet {
            steps.append(PrayerGuideStep(
                id: UUID(),
                rekats: [RekatInfo(
                    id: UUID(),
                    rekatNumber: i,
                    rekatType: .sunnet,
                    surahs: getSurahsForRekat(rekatNumber: i, type: .sunnet, difficulty: difficulty)
                )],
                prayerType: prayerType,
                difficulty: difficulty
            ))
        }
        
        for i in 1...rekats.farz {
            steps.append(PrayerGuideStep(
                id: UUID(),
                rekats: [RekatInfo(
                    id: UUID(),
                    rekatNumber: i,
                    rekatType: .farz,
                    surahs: getSurahsForRekat(rekatNumber: i, type: .farz, difficulty: difficulty)
                )],
                prayerType: prayerType,
                difficulty: difficulty
            ))
        }
        
        if rekats.vitr > 0 {
            for i in 1...rekats.vitr {
                steps.append(PrayerGuideStep(
                    id: UUID(),
                    rekats: [RekatInfo(
                        id: UUID(),
                        rekatNumber: i,
                        rekatType: .vitr,
                        surahs: getSurahsForRekat(rekatNumber: i, type: .vitr, difficulty: difficulty)
                    )],
                    prayerType: prayerType,
                    difficulty: difficulty
                ))
            }
        }
        
        return steps
    }
    
    static func getSurahsForRekat(rekatNumber: Int, type: RekatInfo.RekatType, difficulty: PrayerGuideStep.Difficulty) -> [SurahInfo] {
        var surahs: [SurahInfo] = []
        
        if rekatNumber == 1 || rekatNumber == 3 {
            surahs.append(SurahInfo(
                id: UUID(),
                name: "Fatiha",
                arabic: "الْفَاتِحَة",
                transliteration: "Al-Fatiha",
                order: 1
            ))
            
            if difficulty == .beginner {
                surahs.append(SurahInfo(
                    id: UUID(),
                    name: "İhlas",
                    arabic: "الْإِخْلَاص",
                    transliteration: "Al-Ikhlas",
                    order: 2
                ))
            } else {
                surahs.append(SurahInfo(
                    id: UUID(),
                    name: "Kevser",
                    arabic: "الْكَوْثَر",
                    transliteration: "Al-Kawthar",
                    order: 2
                ))
            }
        }
        
        if rekatNumber == 2 || rekatNumber == 4 {
            surahs.append(SurahInfo(
                id: UUID(),
                name: "Fatiha",
                arabic: "الْفَاتِحَة",
                transliteration: "Al-Fatiha",
                order: 1
            ))
        }
        
        return surahs
    }
}
