import SwiftUI

struct AbdestGuideView: View {
    @State private var selectedType: AbdestType = .namaz
    @State private var currentStep = 0
    @State private var showDetails = false
    @State private var showCompletion = false
    @State private var isQuickReviewMode = false
    
    var steps: [AbdestStep] {
        selectedType == .namaz ? AbdestGuide.namazSteps : AbdestGuide.gusulSteps
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                AppColors.background.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Picker("Abdest Tipi", selection: $selectedType) {
                        Text("Namaz Abdesti").tag(AbdestType.namaz)
                        Text("Gusül Abdesti").tag(AbdestType.gusul)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .onChange(of: selectedType) { _ in
                        currentStep = 0
                        showDetails = false
                    }
                    
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            isQuickReviewMode.toggle()
                            if isQuickReviewMode { showDetails = true }
                        }
                    }) {
                        HStack {
                            Image(systemName: isQuickReviewMode ? "bolt.fill" : "bolt")
                            Text("Hızlı Tekrar Modu")
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundColor(isQuickReviewMode ? .white : AppColors.primary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(
                            isQuickReviewMode
                                ? LinearGradient(colors: [AppColors.primary, AppColors.secondary], startPoint: .leading, endPoint: .trailing)
                                : LinearGradient(colors: [AppColors.primary.opacity(0.15), AppColors.secondary.opacity(0.1)], startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(20)
                    }
                    .padding(.vertical, 8)
                    
                    if !isQuickReviewMode {
                        ProgressIndicator(currentStep: currentStep, totalSteps: steps.count)
                            .padding(.horizontal)
                            .padding(.bottom, 8)
                    }
                    
                    if isQuickReviewMode {
                        QuickReviewAbdestView(steps: steps)
                            .padding(.horizontal)
                    } else {
                    TabView(selection: $currentStep) {
                        ForEach(0..<steps.count, id: \.self) { index in
                            AbdestStepCard(
                                step: steps[index],
                                stepNumber: index + 1,
                                totalSteps: steps.count,
                                showDetails: $showDetails
                            )
                            .tag(index)
                        }
                    }
                    .tabViewStyle(.page)
                    .indexViewStyle(.page(backgroundDisplayMode: .always))
                    
                    HStack(spacing: 16) {
                        Button(action: {
                            if currentStep > 0 {
                                withAnimation {
                                    currentStep -= 1
                                }
                            }
                        }) {
                            HStack {
                                Image(systemName: "chevron.left")
                                Text("Önceki")
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(currentStep > 0 ? .white : AppColors.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(currentStep > 0 ? AppColors.secondary : Color.gray.opacity(0.2))
                            .cornerRadius(16)
                        }
                        .disabled(currentStep == 0)
                        
                        Button(action: {
                            if currentStep < steps.count - 1 {
                                withAnimation {
                                    currentStep += 1
                                }
                            } else if currentStep == steps.count - 1 {
                                showCompletion = true
                            }
                        }) {
                            HStack {
                                if currentStep == steps.count - 1 {
                                    Image(systemName: "checkmark.circle.fill")
                                    Text("Tamamladım")
                                } else {
                                    Text("Sonraki")
                                    Image(systemName: "chevron.right")
                                }
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                currentStep == steps.count - 1 ? 
                                LinearGradient(
                                    colors: [AppColors.primary, AppColors.secondary],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ) : 
                                LinearGradient(
                                    colors: [AppColors.primary, AppColors.primary],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                        }
                    }
                    .padding()
                    }
                }
                .overlay {
                    if showCompletion {
                        AbdestCompletionView(
                            abdestType: selectedType,
                            onDismiss: {
                                withAnimation(.easeOut(duration: 0.3)) {
                                    showCompletion = false
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    currentStep = 0
                                }
                            }
                        )
                        .transition(.opacity.combined(with: .scale(scale: 0.9)))
                        .zIndex(1000)
                    }
                }
            }
            .navigationTitle("Abdest Rehberi")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct QuickReviewAbdestView: View {
    let steps: [AbdestStep]
    @State private var expandedStep: Int? = nil
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                    QuickReviewStepCard(
                        step: step,
                        stepNumber: index + 1,
                        totalSteps: steps.count,
                        isExpanded: expandedStep == index,
                        onTap: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                expandedStep = expandedStep == index ? nil : index
                            }
                        }
                    )
                }
            }
            .padding(.vertical, 16)
        }
    }
}

struct QuickReviewStepCard: View {
    let step: AbdestStep
    let stepNumber: Int
    let totalSteps: Int
    let isExpanded: Bool
    let onTap: () -> Void
    
    @State private var bounceScale: CGFloat = 1.0
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(AppColors.primary.opacity(0.2))
                            .frame(width: 50, height: 50)
                        
                        Image(systemName: step.icon)
                            .font(.system(size: 22))
                            .foregroundColor(AppColors.primary)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(stepNumber). \(step.title)")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(AppColors.textPrimary)
                        
                        Text(step.bodyPart)
                            .font(.system(size: 13))
                            .foregroundColor(AppColors.textSecondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(AppColors.primary)
                }
                
                if isExpanded {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(step.description)
                            .font(.system(size: 15))
                            .foregroundColor(AppColors.textSecondary)
                        
                        if step.count > 1 {
                            Text("\(step.count) kez")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(AppColors.accent)
                        }
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .padding()
            .background(AppColors.cardBackground)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(AppColors.primary.opacity(isExpanded ? 0.5 : 0.2), lineWidth: 2)
            )
            .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ProgressIndicator: View {
    let currentStep: Int
    let totalSteps: Int
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<totalSteps, id: \.self) { index in
                RoundedRectangle(cornerRadius: 2)
                    .fill(index <= currentStep ? AppColors.primary : Color.gray.opacity(0.3))
                    .frame(height: 4)
                    .animation(.spring(response: 0.3), value: currentStep)
            }
        }
    }
}

struct AbdestStepCard: View {
    let step: AbdestStep
    let stepNumber: Int
    let totalSteps: Int
    @Binding var showDetails: Bool
    
    @State private var completedCount = 0
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [AppColors.primary.opacity(0.2), AppColors.secondary.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 120, height: 120)
                        
                        Image(systemName: step.icon)
                            .font(.system(size: 50))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [AppColors.primary, AppColors.secondary],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                    
                    Text("Adım \(stepNumber) / \(totalSteps)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(AppColors.textSecondary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(AppColors.primary.opacity(0.1))
                        .cornerRadius(20)
                }
                .padding(.top, 20)
                
                Text(step.title)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(AppColors.textPrimary)
                    .multilineTextAlignment(.center)
                
                HStack(spacing: 8) {
                    Image(systemName: "figure.walk")
                    Text(step.bodyPart)
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(AppColors.secondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(AppColors.secondary.opacity(0.1))
                .cornerRadius(20)
                
                if step.count > 1 {
                    HStack(spacing: 8) {
                        Image(systemName: "repeat")
                        Text("\(step.count) kez")
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(AppColors.accent)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(AppColors.accent.opacity(0.1))
                    .cornerRadius(20)
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Açıklama")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                    
                    Text(step.description)
                        .font(.system(size: 16))
                        .foregroundColor(AppColors.textSecondary)
                        .lineSpacing(4)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(AppColors.cardBackground)
                .cornerRadius(16)
                
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        showDetails.toggle()
                    }
                }) {
                    HStack {
                        Text(showDetails ? "Daha Az Göster" : "Detaylı Açıklama")
                            .font(.system(size: 16, weight: .semibold))
                        Image(systemName: showDetails ? "chevron.up" : "chevron.down")
                    }
                    .foregroundColor(AppColors.primary)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(AppColors.primary.opacity(0.1))
                    .cornerRadius(16)
                }
                
                if showDetails {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(step.detailedDescription)
                            .font(.system(size: 16))
                            .foregroundColor(AppColors.textPrimary)
                            .lineSpacing(6)
                        
                        if !step.visualGuide.isEmpty {
                            Divider()
                            
                            HStack {
                                Image(systemName: "eye.fill")
                                    .foregroundColor(AppColors.secondary)
                                Text("Görsel Rehber")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(AppColors.textPrimary)
                            }
                            
                            Text(step.visualGuide)
                                .font(.system(size: 15))
                                .foregroundColor(AppColors.textSecondary)
                                .padding()
                                .background(AppColors.secondary.opacity(0.1))
                                .cornerRadius(12)
                        }
                        
                        if !step.tips.isEmpty {
                            Divider()
                            
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: "lightbulb.fill")
                                        .foregroundColor(AppColors.amber)
                                    Text("İpuçları")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(AppColors.textPrimary)
                                }
                                
                                ForEach(step.tips, id: \.self) { tip in
                                    HStack(alignment: .top, spacing: 12) {
                                        Circle()
                                            .fill(AppColors.amber)
                                            .frame(width: 6, height: 6)
                                            .padding(.top, 6)
                                        
                                        Text(tip)
                                            .font(.system(size: 15))
                                            .foregroundColor(AppColors.textSecondary)
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                    .background(AppColors.cardBackground)
                    .cornerRadius(16)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
                
                Spacer(minLength: 100)
            }
            .padding()
        }
    }
}
