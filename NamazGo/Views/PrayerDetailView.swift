import SwiftUI

enum PrayerCompletionStep: Int, CaseIterable {
    case ready = 0
    case checklist = 1
    case complete = 2
}

struct PrayerDetailView: View {
    let prayerType: PrayerType
    let isCompleted: Bool
    let onComplete: () -> Int
    
    @Environment(\.dismiss) var dismiss
    @State private var currentStep: PrayerCompletionStep = .ready
    @State private var showCompletion = false
    @State private var checklistItems: [Bool] = []
    @State private var bounceScale: CGFloat = 1.0
    @State private var lastEarnedXP: Int = 0
    
    private var prayerEmoji: String {
        switch prayerType {
        case .sabah: return "🌅"
        case .ogle: return "☀️"
        case .ikindi: return "🌤"
        case .aksam: return "🌆"
        case .yatsi: return "🌙"
        case .cuma: return "🕌"
        case .bayram: return "🎉"
        case .teravih: return "✨"
        case .kadir: return "⭐"
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                AppColors.background.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    if !isCompleted {
                        HStack(spacing: 8) {
                            ForEach(0..<3, id: \.self) { index in
                                Circle()
                                    .fill(index <= currentStep.rawValue ? AppColors.primary : Color.gray.opacity(0.3))
                                    .frame(width: 10, height: 10)
                            }
                        }
                        .padding(.top, 12)
                    }
                    
                    ScrollView {
                        VStack(spacing: 24) {
                            if isCompleted {
                                completedView
                            } else {
                                switch currentStep {
                                case .ready:
                                    readyStepView
                                case .checklist:
                                    checklistStepView
                                case .complete:
                                    EmptyView()
                                }
                            }
                            Spacer(minLength: 120)
                        }
                    }
                    
                    if !isCompleted {
                        bottomButton
                    }
                }
            }
            .navigationTitle("Namaz Detayı")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") {
                        dismiss()
                    }
                }
            }
            .overlay {
                if showCompletion {
                    CompletionCelebrationView(xpGained: lastEarnedXP)
                }
            }
        }
        .onAppear {
            setupChecklist()
        }
    }
    
    private var readyStepView: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(AppColors.primary.opacity(0.2))
                    .frame(width: 140, height: 140)
                    .scaleEffect(bounceScale)
                
                Text(prayerEmoji)
                    .font(.system(size: 70))
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    bounceScale = 1.05
                }
            }
            
            Text("\(prayerType.displayName) Namazı Hazır \(prayerEmoji)")
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundColor(AppColors.textPrimary)
                .multilineTextAlignment(.center)
            
            Text("Namazını kılmaya hazır mısın?")
                .font(AppFonts.body)
                .foregroundColor(AppColors.textSecondary)
        }
        .padding(.top, 40)
    }
    
    private var checklistStepView: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Rekat Kontrolü")
                .font(AppFonts.headline)
                .foregroundColor(AppColors.textPrimary)
            
            RekatInfoView(rekats: prayerType.rekats)
                .padding()
                .background(AppColors.cardBackground)
                .cornerRadius(16)
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Kontrol Listesi")
                    .font(AppFonts.headline)
                    .foregroundColor(AppColors.textPrimary)
                
                ForEach(0..<checklistItems.count, id: \.self) { index in
                    PrayerChecklistRow(
                        title: checklistTitle(for: index),
                        isChecked: $checklistItems[index]
                    )
                }
            }
            .padding()
            .background(AppColors.cardBackground)
            .cornerRadius(16)
            
            HStack {
                Image(systemName: "star.fill")
                    .foregroundColor(AppColors.accent)
                Text("Tamamladığında \(prayerType.xpValue)+ XP kazanacaksın")
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.textPrimary)
            }
            .padding()
            .background(AppColors.accent.opacity(0.1))
            .cornerRadius(12)
        }
        .padding(.horizontal)
        .padding(.top, 24)
    }
    
    private func checklistTitle(for index: Int) -> String {
        let rekats = prayerType.rekats
        let titles: [String] = {
            var t = ["Abdest aldım", "Niyet ettim"]
            if rekats.sunnet > 0 { t.append("Sünnet (\(rekats.sunnet) rekat) kıldım") }
            if rekats.farz > 0 { t.append("Farz (\(rekats.farz) rekat) kıldım") }
            if rekats.vitr > 0 { t.append("Vitr (\(rekats.vitr) rekat) kıldım") }
            return t
        }()
        return index < titles.count ? titles[index] : "Adım \(index + 1)"
    }
    
    private var completedView: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(AppColors.primary.opacity(0.2))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(AppColors.primary)
            }
            
            Text(prayerType.displayName)
                .font(AppFonts.title)
                .foregroundColor(AppColors.textPrimary)
            
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(AppColors.primary)
                Text("Tamamlandı")
                    .font(AppFonts.caption)
                    .foregroundColor(AppColors.primary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(AppColors.primary.opacity(0.1))
            .cornerRadius(20)
        }
        .padding(.top, 60)
    }
    
    private var bottomButton: some View {
        Button(action: handleBottomButtonTap) {
            HStack(spacing: 12) {
                Image(systemName: bottomButtonIcon)
                    .font(.system(size: 20))
                Text(bottomButtonText)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                LinearGradient(
                    colors: [AppColors.primary, AppColors.secondary, AppColors.purple],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(20)
            .shadow(color: AppColors.primary.opacity(0.4), radius: 15, x: 0, y: 8)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 40)
    }
    
    private var bottomButtonIcon: String {
        switch currentStep {
        case .ready: return "arrow.right.circle.fill"
        case .checklist: return "checkmark.circle.fill"
        case .complete: return "checkmark.circle.fill"
        }
    }
    
    private var bottomButtonText: String {
        switch currentStep {
        case .ready: return "Başla"
        case .checklist:
            let allChecked = checklistItems.allSatisfy { $0 }
            return allChecked ? "Namaz Tamamlandı ✨" : "Tamamladım"
        case .complete: return "Tamamlandı ✓"
        }
    }
    
    private func setupChecklist() {
        let rekats = prayerType.rekats
        checklistItems = [false, false]
        if rekats.sunnet > 0 { checklistItems.append(false) }
        if rekats.farz > 0 { checklistItems.append(false) }
        if rekats.vitr > 0 { checklistItems.append(false) }
    }
    
    private func handleBottomButtonTap() {
        switch currentStep {
        case .ready:
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                currentStep = .checklist
            }
        case .checklist:
            let allChecked = checklistItems.allSatisfy { $0 }
            if allChecked {
                lastEarnedXP = onComplete()
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    showCompletion = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    dismiss()
                }
            } else {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    for i in checklistItems.indices {
                        checklistItems[i] = true
                    }
                }
            }
        case .complete:
            break
        }
    }
}

struct PrayerChecklistRow: View {
    let title: String
    @Binding var isChecked: Bool
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isChecked.toggle()
            }
        }) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .stroke(isChecked ? AppColors.primary : Color.gray.opacity(0.5), lineWidth: 2)
                        .frame(width: 28, height: 28)
                    
                    if isChecked {
                        Circle()
                            .fill(AppColors.primary)
                            .frame(width: 28, height: 28)
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                
                Text(title)
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.textPrimary)
                    .strikethrough(isChecked)
                
                Spacer()
            }
            .padding()
            .background(isChecked ? AppColors.primary.opacity(0.08) : AppColors.cardBackground)
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct RekatInfoView: View {
    let rekats: PrayerRekats
    
    var body: some View {
        VStack(spacing: 12) {
            if rekats.sunnet > 0 {
                RekatRow(type: "Sünnet", count: rekats.sunnet)
            }
            
            if rekats.farz > 0 {
                RekatRow(type: "Farz", count: rekats.farz)
            }
            
            if rekats.vitr > 0 {
                RekatRow(type: "Vitr", count: rekats.vitr)
            }
            
            Divider()
            
            HStack {
                Text("Toplam")
                    .font(AppFonts.headline)
                    .foregroundColor(AppColors.textPrimary)
                
                Spacer()
                
                Text("\(rekats.total) Rekat")
                    .font(AppFonts.headline)
                    .foregroundColor(AppColors.primary)
            }
        }
    }
}

struct RekatRow: View {
    let type: String
    let count: Int
    
    var body: some View {
        HStack {
            Text(type)
                .font(AppFonts.body)
                .foregroundColor(AppColors.textPrimary)
            
            Spacer()
            
            Text("\(count) Rekat")
                .font(AppFonts.body)
                .foregroundColor(AppColors.textSecondary)
        }
    }
}
