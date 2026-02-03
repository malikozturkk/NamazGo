import SwiftUI

struct PrayerGuideView: View {
    @EnvironmentObject var viewModel: GameViewModel
    @State private var selectedPrayer: PrayerType?
    @State private var difficulty: PrayerGuideStep.Difficulty = .beginner
    @State private var selectedRekat = 1
    @State private var currentMovementStep = 0
    
    var remainingPrayers: [PrayerType] {
        viewModel.todaysPrayers.filter { !viewModel.completedPrayersToday.contains($0) }
    }
    
    var allPrayersCompleted: Bool {
        remainingPrayers.isEmpty && !viewModel.todaysPrayers.isEmpty
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                AppColors.background.ignoresSafeArea()
                
                if allPrayersCompleted {
                    AllPrayersCompletedView()
                } else if remainingPrayers.isEmpty {
                    EmptyStateView()
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            VStack(spacing: 8) {
                                Text("Kalan Namazlar")
                                    .font(.system(size: 28, weight: .bold, design: .rounded))
                                    .foregroundColor(AppColors.textPrimary)
                                
                                Text("\(remainingPrayers.count) namaz kaldı")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(AppColors.textSecondary)
                            }
                            .padding(.top, 20)
                            .padding(.bottom, 8)
                            
                            ForEach(remainingPrayers, id: \.self) { prayerType in
                                RemainingPrayerCard(
                                    prayerType: prayerType,
                                    onTap: {
                                        selectedRekat = 1
                                        currentMovementStep = 0
                                        selectedPrayer = prayerType
                                    }
                                )
                                .padding(.horizontal)
                            }
                            
                            Spacer(minLength: 100)
                        }
                    }
                }
            }
            .navigationTitle("Rehber")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $selectedPrayer) { prayer in
                DetailedPrayerGuideView(
                    prayerType: prayer,
                    difficulty: $difficulty,
                    selectedRekat: $selectedRekat,
                    currentMovementStep: $currentMovementStep
                )
            }
            .onAppear {
                viewModel.updateCompletedPrayers()
            }
        }
    }
}

struct RemainingPrayerCard: View {
    let prayerType: PrayerType
    let onTap: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            onTap()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isPressed = false
            }
        }) {
            HStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(
                            AppColors.prayerGradient(for: prayerType)
                        )
                        .frame(width: 70, height: 70)
                        .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: 5)
                    
                    Image(systemName: "moon.stars.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(prayerType.displayName)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(AppColors.textPrimary)
                    
                    Text("\(prayerType.rekats.total) Rekat")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(AppColors.textSecondary)
                    
                    HStack(spacing: 6) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 12))
                        Text("\(prayerType.xpValue) XP")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundColor(AppColors.accent)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(AppColors.primary)
            }
            .padding(20)
            .background(
                LinearGradient(
                    colors: [AppColors.cardBackground, AppColors.cardBackground],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(24)
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(
                        LinearGradient(
                            colors: [
                                AppColors.primary.opacity(0.3),
                                AppColors.secondary.opacity(0.2)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2
                    )
            )
            .shadow(color: Color.black.opacity(0.1), radius: 15, x: 0, y: 6)
            .scaleEffect(isPressed ? 0.98 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct AllPrayersCompletedView: View {
    @State private var scale: CGFloat = 0.8
    @State private var glowOpacity: Double = 0.5
    @State private var textOpacity: Double = 0
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            ZStack {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    AppColors.primary.opacity(glowOpacity - Double(index) * 0.15),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 30,
                                endRadius: 150
                            )
                        )
                        .frame(width: 300 + CGFloat(index * 50), height: 300 + CGFloat(index * 50))
                        .blur(radius: 20)
                }
                
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [AppColors.primary, AppColors.secondary, AppColors.purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 200, height: 200)
                        .shadow(color: AppColors.primary.opacity(0.6), radius: 30, x: 0, y: 15)
                    
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 100))
                        .foregroundColor(.white)
                }
                .scaleEffect(scale)
            }
            
            VStack(spacing: 16) {
                Text("Harika!")
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [AppColors.primary, AppColors.secondary],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .opacity(textOpacity)
                
                Text("Bugün tüm namazlarını tamamladın!")
                    .font(.system(size: 20, weight: .medium, design: .rounded))
                    .foregroundColor(AppColors.textPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .opacity(textOpacity)
                
                Text("Yarın yeni namazlarla devam edebilirsin")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .opacity(textOpacity)
            }
            
            ConfettiView()
                .opacity(textOpacity)
            
            Spacer()
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                scale = 1.0
            }
            
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                glowOpacity = 0.8
            }
            
            withAnimation(.easeOut(duration: 0.8).delay(0.3)) {
                textOpacity = 1.0
            }
        }
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "moon.stars")
                .font(.system(size: 80))
                .foregroundColor(AppColors.textSecondary.opacity(0.5))
            
            Text("Henüz bugünkü namazlar hazır değil")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(AppColors.textSecondary)
        }
    }
}

struct DetailedPrayerGuideView: View {
    let prayerType: PrayerType
    @Binding var difficulty: PrayerGuideStep.Difficulty
    @Binding var selectedRekat: Int
    @Binding var currentMovementStep: Int
    
    @Environment(\.dismiss) var dismiss
    
    var rekats: PrayerRekats {
        prayerType.rekats
    }
    
    var currentRekatSteps: [PrayerStep] {
        let rekatType: RekatInfo.RekatType = {
            if selectedRekat <= rekats.sunnet {
                return .sunnet
            } else if selectedRekat <= rekats.sunnet + rekats.farz {
                return .farz
            } else {
                return .vitr
            }
        }()
        
        let rekatNumber = selectedRekat
        return DetailedPrayerGuide.getDetailedSteps(
            for: prayerType,
            rekatNumber: rekatNumber,
            rekatType: rekatType,
            difficulty: difficulty
        )
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                AppColors.background.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    VStack(spacing: 12) {
                        Text(prayerType.displayName)
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundStyle(
                                AppColors.prayerGradient(for: prayerType)
                            )
                        
                        Text("\(prayerType.rekats.total) Rekat")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(AppColors.textSecondary)
                    }
                    .padding(.vertical, 20)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Fatiha Sonrası Sure")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(AppColors.textSecondary)
                        Picker("Sure", selection: $difficulty) {
                            Text("İhlas").tag(PrayerGuideStep.Difficulty.beginner)
                            Text("Kevser").tag(PrayerGuideStep.Difficulty.advanced)
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: difficulty) { _ in
                            currentMovementStep = 0
                        }
                        Text("İkisi de geçerlidir. Ezberlediğiniz sureyi seçin.")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(AppColors.textSecondary)
                    }
                    .padding(.horizontal)
                    
                    RekatSelectorView(
                        rekats: rekats,
                        selectedRekat: $selectedRekat,
                        currentMovementStep: $currentMovementStep
                    )
                    .padding(.vertical, 12)
                    
                    if !currentRekatSteps.isEmpty {
                        TabView(selection: $currentMovementStep) {
                            ForEach(0..<currentRekatSteps.count, id: \.self) { index in
                                PrayerMovementCard(
                                    step: currentRekatSteps[index],
                                    stepNumber: index + 1,
                                    totalSteps: currentRekatSteps.count,
                                    rekatNumber: selectedRekat
                                )
                                .tag(index)
                            }
                        }
                        .tabViewStyle(.page)
                        .indexViewStyle(.page(backgroundDisplayMode: .always))
                    }
                }
            }
            .navigationTitle("Nasıl Kılınır?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct RekatSelectorView: View {
    let rekats: PrayerRekats
    @Binding var selectedRekat: Int
    @Binding var currentMovementStep: Int
    
    var totalRekats: Int {
        rekats.sunnet + rekats.farz + rekats.vitr
    }
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                if rekats.sunnet > 0 {
                    ForEach(1...rekats.sunnet, id: \.self) { num in
                        RekatButton(
                            number: num,
                            type: "Sünnet",
                            isSelected: selectedRekat == num,
                            action: {
                                withAnimation {
                                    selectedRekat = num
                                    currentMovementStep = 0
                                }
                            }
                        )
                    }
                }
                
                if rekats.farz > 0 {
                    ForEach((rekats.sunnet + 1)...(rekats.sunnet + rekats.farz), id: \.self) { num in
                        RekatButton(
                            number: num,
                            type: "Farz",
                            isSelected: selectedRekat == num,
                            action: {
                                withAnimation {
                                    selectedRekat = num
                                    currentMovementStep = 0
                                }
                            }
                        )
                    }
                }
                
                if rekats.vitr > 0 {
                    ForEach((rekats.sunnet + rekats.farz + 1)...totalRekats, id: \.self) { num in
                        RekatButton(
                            number: num,
                            type: "Vitr",
                            isSelected: selectedRekat == num,
                            action: {
                                withAnimation {
                                    selectedRekat = num
                                    currentMovementStep = 0
                                }
                            }
                        )
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

struct RekatButton: View {
    let number: Int
    let type: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text("\(number)")
                    .font(.system(size: 18, weight: .bold))
                Text(type)
                    .font(.system(size: 11, weight: .medium))
            }
            .foregroundColor(isSelected ? .white : AppColors.textPrimary)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(
                isSelected ?
                LinearGradient(
                    colors: [AppColors.primary, AppColors.secondary],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ) :
                LinearGradient(
                    colors: [AppColors.cardBackground, AppColors.cardBackground],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(16)
            .shadow(
                color: isSelected ? AppColors.primary.opacity(0.3) : Color.clear,
                radius: 8,
                x: 0,
                y: 4
            )
        }
    }
}

struct PrayerMovementCard: View {
    let step: PrayerStep
    let stepNumber: Int
    let totalSteps: Int
    let rekatNumber: Int
    
    @State private var expandedSurahs: Set<UUID> = []
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                ProgressIndicator(currentStep: stepNumber - 1, totalSteps: totalSteps)
                    .padding(.horizontal)
                    .padding(.top, 20)
                
                VStack(spacing: 16) {
                    PrayerMovementIcon(movement: step.movement)
                    
                    Text("Adım \(stepNumber) / \(totalSteps)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(AppColors.textSecondary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(AppColors.primary.opacity(0.1))
                        .cornerRadius(20)
                    
                    Text(step.movement.rawValue)
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AppColors.primary, AppColors.secondary],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                }
                
                Text(step.movement.description)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(AppColors.textPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                
                if !step.surahs.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Okunacak Sureler")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(AppColors.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        ForEach(step.surahs) { surah in
                            SurahCard(
                                surah: surah,
                                isExpanded: expandedSurahs.contains(surah.id),
                                onToggle: {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                        if expandedSurahs.contains(surah.id) {
                                            expandedSurahs.remove(surah.id)
                                        } else {
                                            expandedSurahs.insert(surah.id)
                                        }
                                    }
                                }
                            )
                        }
                    }
                    .padding()
                    .background(AppColors.cardBackground)
                    .cornerRadius(20)
                    .padding(.horizontal)
                }
                
                MovementInstructionsCard(movement: step.movement)
                    .padding(.horizontal)
                
                Spacer(minLength: 100)
            }
        }
    }
}

struct PrayerMovementIcon: View {
    let movement: PrayerMovement
    
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [AppColors.primary.opacity(0.2), AppColors.secondary.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 140, height: 140)
            
            Image(systemName: movement.icon)
                .font(.system(size: 60))
                .foregroundStyle(
                    LinearGradient(
                        colors: [AppColors.primary, AppColors.secondary],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }
}

struct SurahCard: View {
    let surah: SurahInfo
    let isExpanded: Bool
    let onToggle: () -> Void
    @State private var cardScale: CGFloat = 1.0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(surah.name)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(AppColors.textPrimary)
                
                Spacer()
                
                Text("\(surah.order). Sure")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(AppColors.textSecondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(AppColors.primary.opacity(0.1))
                    .cornerRadius(12)
            }
            
            Text(surah.arabic)
                .font(.system(size: 28, weight: .medium))
                .foregroundColor(AppColors.textPrimary)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)
            
            Text(surah.transliteration)
                .font(.system(size: 16))
                .foregroundColor(AppColors.textSecondary)
            
            Button(action: onToggle) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [AppColors.primary, AppColors.secondary],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 32, height: 32)
                        
                        Image(systemName: isExpanded ? "xmark" : "book.fill")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    Text(isExpanded ? "Rehberi Gizle" : "Nasıl Okunur?")
                        .font(.system(size: 16, weight: .bold))
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .padding(.horizontal, 16)
                .background(
                    LinearGradient(
                        colors: [AppColors.primary, AppColors.secondary, AppColors.purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
                .shadow(color: AppColors.primary.opacity(0.4), radius: 12, x: 0, y: 6)
            }
            
            if isExpanded {
                ReadingGuideCard(surah: surah)
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.95).combined(with: .opacity),
                        removal: .scale(scale: 0.95).combined(with: .opacity)
                    ))
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [AppColors.cardBackground, AppColors.background],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    LinearGradient(
                        colors: [AppColors.primary.opacity(0.2), AppColors.secondary.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
        .shadow(color: Color.black.opacity(0.08), radius: 15, x: 0, y: 6)
        .scaleEffect(cardScale)
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                cardScale = 1.0
            }
        }
    }
}

struct MovementInstructionsCard: View {
    let movement: PrayerMovement
    
    var instructions: [String] {
        switch movement {
        case .niyet:
            return ["Kalbinizle niyet edin", "Dil ile söylemek sünnettir"]
        case .tekbir:
            return ["Ellerinizi kulak hizasına kaldırın", "Baş parmaklarınız kulak memesine değsin", "'Allahu Ekber' deyin"]
        case .kiyam:
            return ["Ayakta dik durun", "Ellerinizi göbek altında bağlayın", "Sağ el sol elin üzerinde", "Sureleri okuyun"]
        case .ruku:
            return ["Ellerinizi dizlerinize koyun", "Sırtınızı düz tutun", "Başınızı düz tutun", "'Sübhane Rabbiyel Azim' deyin (3 kez)"]
        case .rukuKalkis:
            return ["Yavaşça doğrulun", "'Semi'allahu limen hamideh' deyin", "Ayakta durun"]
        case .secde:
            return ["Önce dizlerinizi, sonra ellerinizi yere koyun", "Alnınız ve burnunuz yere değsin", "Elleriniz omuz hizasında", "'Sübhane Rabbiyel A'la' deyin (3 kez)"]
        case .secdeKalkis:
            return ["Yavaşça kalkın", "Oturun", "Bir saniye bekleyin"]
        case .oturma:
            return ["Sol ayağınızı yatırın", "Sağ ayağınızı dik tutun", "Tahiyyat okuyun", "Salli ve Barik okuyun"]
        case .selam:
            return ["Önce sağa selam verin", "'Esselamü Aleyküm ve Rahmetullah' deyin", "Sonra sola selam verin"]
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "list.bullet.rectangle")
                    .foregroundColor(AppColors.secondary)
                Text("Nasıl Yapılır?")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(AppColors.textPrimary)
            }
            
            ForEach(instructions, id: \.self) { instruction in
                HStack(alignment: .top, spacing: 12) {
                    Circle()
                        .fill(AppColors.primary)
                        .frame(width: 8, height: 8)
                        .padding(.top, 6)
                    
                    Text(instruction)
                        .font(.system(size: 16))
                        .foregroundColor(AppColors.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(AppColors.cardBackground)
        .cornerRadius(20)
    }
}
