import Foundation

enum AbdestType {
    case namaz
    case gusul
}

struct AbdestStep: Identifiable {
    let id: UUID
    let title: String
    let description: String
    let detailedDescription: String
    let icon: String
    let bodyPart: String
    let count: Int
    let tips: [String]
    let visualGuide: String
    
    init(title: String, description: String, detailedDescription: String, icon: String, bodyPart: String, count: Int = 1, tips: [String] = [], visualGuide: String = "") {
        self.id = UUID()
        self.title = title
        self.description = description
        self.detailedDescription = detailedDescription
        self.icon = icon
        self.bodyPart = bodyPart
        self.count = count
        self.tips = tips
        self.visualGuide = visualGuide
    }
}

struct AbdestGuide {
    static let namazSteps: [AbdestStep] = [
        AbdestStep(
            title: "Niyet",
            description: "Abdest almaya niyet edin",
            detailedDescription: "Kalbinizle abdest almaya niyet edin. 'Niyet ettim Allah rızası için abdest almaya' diyebilirsiniz.",
            icon: "heart.fill",
            bodyPart: "Kalp",
            tips: ["Niyet kalple yapılır", "Dil ile söylemek sünnettir"]
        ),
        AbdestStep(
            title: "Besmele",
            description: "Bismillahirrahmanirrahim deyin",
            detailedDescription: "Bismillahirrahmanirrahim diyerek başlayın. Bu, abdestin sünnetlerindendir.",
            icon: "text.quote",
            bodyPart: "Dil",
            tips: ["Besmele çekmek sünnettir", "Suya başlamadan önce söylenir"]
        ),
        AbdestStep(
            title: "Elleri Yıkama",
            description: "Ellerinizi üç kez yıkayın",
            detailedDescription: "Önce sağ elinizi, sonra sol elinizi bileklerinize kadar üç kez yıkayın. Parmak aralarınızı da temizleyin.",
            icon: "hand.raised.fill",
            bodyPart: "Eller",
            count: 3,
            tips: ["Önce sağ el, sonra sol el", "Parmak aralarını temizleyin", "Bileklere kadar yıkayın"],
            visualGuide: "Sağ el → Sol el → Parmak araları"
        ),
        AbdestStep(
            title: "Ağız",
            description: "Ağzınızı üç kez çalkalayın",
            detailedDescription: "Sağ elinizle ağzınıza su alın ve üç kez çalkalayın. Dişlerinizi de temizleyin.",
            icon: "mouth.fill",
            bodyPart: "Ağız",
            count: 3,
            tips: ["Sağ elle su alın", "Ağzı iyice çalkalayın", "Diş temizliği önemlidir"]
        ),
        AbdestStep(
            title: "Burun",
            description: "Burnunuzu üç kez temizleyin",
            detailedDescription: "Sağ elinizle burnunuza su çekin ve sol elinizle temizleyin. Üç kez tekrarlayın.",
            icon: "nose.fill",
            bodyPart: "Burun",
            count: 3,
            tips: ["Sağ elle su çekin", "Sol elle temizleyin", "Fazla su çekmeyin"]
        ),
        AbdestStep(
            title: "Yüz",
            description: "Yüzünüzü üç kez yıkayın",
            detailedDescription: "Yüzünüzü saç çizgisinden çene altına, kulak yumuşağından diğer kulak yumuşağına kadar üç kez yıkayın.",
            icon: "face.smiling",
            bodyPart: "Yüz",
            count: 3,
            tips: ["Saç çizgisinden başlayın", "Çene altına kadar yıkayın", "Kulak yumuşakları dahil"],
            visualGuide: "Saç çizgisi → Çene → Kulaklar"
        ),
        AbdestStep(
            title: "Kollar",
            description: "Kollarınızı dirseklerle birlikte üç kez yıkayın",
            detailedDescription: "Önce sağ kolunuzu dirseklerle birlikte, sonra sol kolunuzu üç kez yıkayın. Parmak uçlarından başlayıp dirseklere kadar çıkın.",
            icon: "figure.arms.open",
            bodyPart: "Kollar",
            count: 3,
            tips: ["Önce sağ kol", "Parmak uçlarından başlayın", "Dirseklere kadar yıkayın"],
            visualGuide: "Sağ kol → Sol kol → Dirsekler dahil"
        ),
        AbdestStep(
            title: "Baş",
            description: "Başınızın dörtte birini mesh edin",
            detailedDescription: "Islak ellerinizle başınızın dörtte birini mesh edin. Parmaklarınızı açarak başınızın üzerinden geçirin.",
            icon: "person.fill",
            bodyPart: "Baş",
            tips: ["Islak elle mesh edin", "Dörtte biri yeterlidir", "Parmaklarınızı açın"]
        ),
        AbdestStep(
            title: "Kulaklar",
            description: "Kulaklarınızı mesh edin",
            detailedDescription: "Baş parmaklarınızla kulaklarınızın içini, diğer parmaklarınızla dışını mesh edin.",
            icon: "ear.fill",
            bodyPart: "Kulaklar",
            tips: ["Baş parmakla iç kısım", "Diğer parmaklarla dış kısım", "Tek seferde yeterli"]
        ),
        AbdestStep(
            title: "Ayaklar",
            description: "Ayaklarınızı topuklarla birlikte üç kez yıkayın",
            detailedDescription: "Önce sağ ayağınızı, sonra sol ayağınızı topuklarla birlikte üç kez yıkayın. Parmak aralarınızı da temizleyin.",
            icon: "figure.walk",
            bodyPart: "Ayaklar",
            count: 3,
            tips: ["Önce sağ ayak", "Parmak aralarını temizleyin", "Topuklara kadar yıkayın"],
            visualGuide: "Sağ ayak → Sol ayak → Parmak araları"
        )
    ]
    
    static let gusulSteps: [AbdestStep] = [
        AbdestStep(
            title: "Niyet",
            description: "Gusül almaya niyet edin",
            detailedDescription: "Kalbinizle gusül almaya niyet edin. 'Niyet ettim Allah rızası için gusül almaya' diyebilirsiniz.",
            icon: "heart.fill",
            bodyPart: "Kalp",
            tips: ["Niyet kalple yapılır"]
        ),
        AbdestStep(
            title: "Besmele",
            description: "Bismillahirrahmanirrahim deyin",
            detailedDescription: "Bismillahirrahmanirrahim diyerek başlayın.",
            icon: "text.quote",
            bodyPart: "Dil"
        ),
        AbdestStep(
            title: "Eller",
            description: "Ellerinizi yıkayın",
            detailedDescription: "Önce ellerinizi bileklere kadar yıkayın ve temizleyin.",
            icon: "hand.raised.fill",
            bodyPart: "Eller",
            tips: ["Önce temizlik yapın"]
        ),
        AbdestStep(
            title: "Özel Bölgeler",
            description: "Özel bölgelerinizi temizleyin",
            detailedDescription: "Özel bölgelerinizi iyice temizleyin. Bu guslün farzlarındandır.",
            icon: "person.fill",
            bodyPart: "Özel bölgeler",
            tips: ["İyice temizleyin", "Farz bir adımdır"]
        ),
        AbdestStep(
            title: "Namaz Abdesti",
            description: "Normal abdest alın",
            detailedDescription: "Normal namaz abdesti gibi ağız, burun, yüz, kollar, baş ve ayakları yıkayın.",
            icon: "drop.fill",
            bodyPart: "Tüm vücut",
            tips: ["Namaz abdesti gibi alın"]
        ),
        AbdestStep(
            title: "Saç",
            description: "Saç diplerine su ulaştırın",
            detailedDescription: "Saçlarınızı ıslatın ve saç diplerine suyun ulaştığından emin olun. Örgülü saçlar için de geçerlidir.",
            icon: "person.fill",
            bodyPart: "Saç",
            tips: ["Saç diplerine su ulaşmalı", "Örgülü saçlar için de geçerli"]
        ),
        AbdestStep(
            title: "Vücut",
            description: "Tüm vücudunuzu yıkayın",
            detailedDescription: "Tüm vücudunuzu baştan ayağa, hiçbir yer kuru kalmayacak şekilde yıkayın. Önce sağ taraf, sonra sol taraf.",
            icon: "figure.stand",
            bodyPart: "Tüm vücut",
            tips: ["Hiçbir yer kuru kalmamalı", "Önce sağ, sonra sol"],
            visualGuide: "Baş → Gövde → Bacaklar → Ayaklar"
        ),
        AbdestStep(
            title: "Ayaklar",
            description: "Ayaklarınızı yıkayın",
            detailedDescription: "Son olarak ayaklarınızı yıkayın ve guslün tamamlandığından emin olun.",
            icon: "figure.walk",
            bodyPart: "Ayaklar"
        )
    ]
}
