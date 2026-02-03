import SwiftUI

struct ReadingGuideCard: View {
    let surah: SurahInfo
    
    @State private var animatedTips: [Bool] = []
    
    var guideParts: (title: String, description: String, tips: [String], note: String?) {
        parseReadingGuide(surah.readingGuide)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                LinearGradient(
                    colors: [AppColors.primary.opacity(0.2), AppColors.secondary.opacity(0.15)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                HStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [AppColors.primary, AppColors.secondary],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 50, height: 50)
                            .shadow(color: AppColors.primary.opacity(0.3), radius: 8, x: 0, y: 4)
                        
                        Image(systemName: "book.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.white)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Okuma Rehberi")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(AppColors.textPrimary)
                        
                        Text(guideParts.title)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(AppColors.textSecondary)
                    }
                    
                    Spacer()
                }
                .padding(20)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                if !surah.fullTransliteration.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 8) {
                            Image(systemName: "text.book.closed.fill")
                                .font(.system(size: 18))
                                .foregroundColor(AppColors.primary)
                            Text("Sure Metni (Latin Alfabesi)")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundColor(AppColors.textPrimary)
                        }
                        Text(surah.fullTransliteration)
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(AppColors.textPrimary)
                            .lineSpacing(8)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(AppColors.primary.opacity(0.08))
                            .cornerRadius(12)
                    }
                }
                
                if !guideParts.title.isEmpty && !guideParts.title.contains(surah.name) {
                    Text(guideParts.title)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(AppColors.textPrimary)
                        .padding(.bottom, 4)
                }
                
                if !guideParts.description.isEmpty {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "info.circle.fill")
                            .font(.system(size: 18))
                            .foregroundColor(AppColors.secondary)
                            .padding(.top, 2)
                        
                        Text(guideParts.description)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(AppColors.textPrimary)
                            .lineSpacing(4)
                    }
                    .padding()
                    .background(AppColors.secondary.opacity(0.1))
                    .cornerRadius(12)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Image(systemName: "lightbulb.fill")
                            .font(.system(size: 18))
                            .foregroundColor(AppColors.amber)
                        
                        Text("Okuma İpuçları")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(AppColors.textPrimary)
                    }
                    
                    if guideParts.tips.isEmpty {
                        let manualTips = extractTipsManually(surah.readingGuide)
                        if !manualTips.isEmpty {
                            ForEach(Array(manualTips.enumerated()), id: \.offset) { index, tip in
                                ReadingTipRow(
                                    tip: tip,
                                    number: index + 1,
                                    isAnimated: animatedTips.indices.contains(index) ? animatedTips[index] : false
                                )
                                .onAppear {
                                    DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.1) {
                                        if animatedTips.count <= index {
                                            animatedTips.append(true)
                                        } else {
                                            animatedTips[index] = true
                                        }
                                    }
                                }
                            }
                        } else {
                            Text(surah.readingGuide)
                                .font(.system(size: 15))
                                .foregroundColor(AppColors.textSecondary)
                                .lineSpacing(6)
                                .padding()
                                .background(AppColors.background)
                                .cornerRadius(12)
                        }
                    } else {
                        ForEach(Array(guideParts.tips.enumerated()), id: \.offset) { index, tip in
                            ReadingTipRow(
                                tip: tip,
                                number: index + 1,
                                isAnimated: animatedTips.indices.contains(index) ? animatedTips[index] : false
                            )
                            .onAppear {
                                DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.1) {
                                    if animatedTips.count <= index {
                                        animatedTips.append(true)
                                    } else {
                                        animatedTips[index] = true
                                    }
                                }
                            }
                        }
                    }
                }
                
                if let note = guideParts.note {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 18))
                            .foregroundColor(AppColors.accent)
                            .padding(.top, 2)
                        
                        Text(note)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(AppColors.textPrimary)
                            .lineSpacing(4)
                    }
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [AppColors.accent.opacity(0.15), AppColors.amber.opacity(0.1)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(12)
                }
            }
            .padding(20)
        }
        .background(AppColors.cardBackground)
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    LinearGradient(
                        colors: [AppColors.primary.opacity(0.3), AppColors.secondary.opacity(0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
        )
        .shadow(color: AppColors.primary.opacity(0.15), radius: 20, x: 0, y: 8)
    }
    
    private func parseReadingGuide(_ guide: String) -> (title: String, description: String, tips: [String], note: String?) {
        let allLines = guide.components(separatedBy: "\n")
        
        var title = ""
        var description = ""
        var tips: [String] = []
        var note: String? = nil
        var isInTips = false
        var isInNote = false
        var descriptionLines: [String] = []
        
        for line in allLines {
            let trimmedLine = line.trimmingCharacters(in: .whitespaces)
            
            guard !trimmedLine.isEmpty else { continue }
            
            if trimmedLine.contains("Suresi") {
                title = trimmedLine.replacingOccurrences(of: "📖", with: "").trimmingCharacters(in: .whitespaces)
                continue
            }
            
            if trimmedLine.contains("İpuçları") || trimmedLine.lowercased().contains("ipuçları") {
                isInTips = true
                isInNote = false
                continue
            }
            
            if trimmedLine.contains("Önemli:") || trimmedLine.contains("Not:") {
                isInNote = true
                isInTips = false
                let noteText = trimmedLine
                    .replacingOccurrences(of: "Önemli:", with: "")
                    .replacingOccurrences(of: "Not:", with: "")
                    .trimmingCharacters(in: .whitespaces)
                if !noteText.isEmpty {
                    note = noteText
                }
                continue
            }
            
            if isInTips {
                var tipText = trimmedLine
                
                if tipText.hasPrefix("•") || tipText.hasPrefix("-") || tipText.hasPrefix("·") {
                    tipText = tipText
                        .replacingOccurrences(of: "•", with: "")
                        .replacingOccurrences(of: "-", with: "")
                        .replacingOccurrences(of: "·", with: "")
                        .trimmingCharacters(in: .whitespaces)
                }
                
                if !tipText.isEmpty {
                    tips.append(tipText)
                }
                continue
            }
            
            if isInNote {
                if note == nil {
                    note = trimmedLine
                } else {
                    note = note! + " " + trimmedLine
                }
                continue
            }
            
            if !trimmedLine.contains("Suresi") && !trimmedLine.isEmpty {
                descriptionLines.append(trimmedLine)
            }
        }
        
        description = descriptionLines.joined(separator: " ")
        
        return (title.isEmpty ? surah.name : title, description, tips, note?.trimmingCharacters(in: .whitespaces))
    }
    
    private func extractTipsManually(_ guide: String) -> [String] {
        let lines = guide.components(separatedBy: "\n")
        var tips: [String] = []
        var foundTipsSection = false
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            
            if trimmed.contains("İpuçları") {
                foundTipsSection = true
                continue
            }
            
            if foundTipsSection {
                if trimmed.contains("Önemli:") || trimmed.contains("Not:") {
                    break
                }
                
                if trimmed.hasPrefix("•") || trimmed.hasPrefix("-") || trimmed.hasPrefix("·") {
                    let tip = trimmed
                        .replacingOccurrences(of: "•", with: "")
                        .replacingOccurrences(of: "-", with: "")
                        .replacingOccurrences(of: "·", with: "")
                        .trimmingCharacters(in: .whitespaces)
                    if !tip.isEmpty {
                        tips.append(tip)
                    }
                } else if !trimmed.isEmpty && !trimmed.contains("Suresi") {
                    tips.append(trimmed)
                }
            }
        }
        
        return tips
    }
}

struct ReadingTipRow: View {
    let tip: String
    let number: Int
    let isAnimated: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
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
                    .shadow(color: AppColors.primary.opacity(0.3), radius: 4, x: 0, y: 2)
                
                Text("\(number)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
            }
            
            Text(tip)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(AppColors.textPrimary)
                .lineSpacing(4)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(AppColors.background)
        )
    }
}
