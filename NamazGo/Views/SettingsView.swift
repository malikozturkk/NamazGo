import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var viewModel: GameViewModel
    @State private var notificationsEnabled = true
    @State private var showStreakFreezeSuccess = false
    @State private var showStreakFreezeError = false
    @State private var showResetConfirmation = false
    
    var body: some View {
        NavigationView {
            ZStack {
                AppColors.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Günlük Hedef")
                                .font(AppFonts.headline)
                                .foregroundColor(AppColors.textPrimary)
                            
                            Text("Streakat için günde kaç namaz kılman gerekiyor?")
                                .font(AppFonts.caption)
                                .foregroundColor(AppColors.textSecondary)
                            
                            VStack(spacing: 8) {
                                ForEach(DailyGoal.allCases, id: \.rawValue) { goal in
                                    Button(action: {
                                        viewModel.setDailyGoal(goal)
                                    }) {
                                        HStack {
                                            Text(goal.displayName)
                                                .font(AppFonts.body)
                                                .foregroundColor(AppColors.textPrimary)
                                            Spacer()
                                            if viewModel.userProgress.dailyGoal == goal {
                                                Image(systemName: "checkmark.circle.fill")
                                                    .foregroundColor(AppColors.primary)
                                            }
                                        }
                                        .padding()
                                        .background(
                                            viewModel.userProgress.dailyGoal == goal
                                                ? AppColors.primary.opacity(0.1)
                                                : Color.clear
                                        )
                                        .cornerRadius(12)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding()
                            .background(AppColors.cardBackground)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Streakat Bilgisi")
                                .font(AppFonts.headline)
                                .foregroundColor(AppColors.textPrimary)
                            
                            VStack(spacing: 12) {
                                HStack {
                                    Text("Mevcut Streakat")
                                        .font(AppFonts.body)
                                        .foregroundColor(AppColors.textPrimary)
                                    
                                    Spacer()
                                    
                                    Text("\(viewModel.userProgress.currentStreak) gün")
                                        .font(AppFonts.body)
                                        .foregroundColor(AppColors.primary)
                                }
                                
                                Divider()
                                
                                HStack {
                                    Text("Streakat Freeze")
                                        .font(AppFonts.body)
                                        .foregroundColor(AppColors.textPrimary)
                                    
                                    Spacer()
                                    
                                    Text("\(viewModel.userProgress.streakFreezeCount)")
                                        .font(AppFonts.body)
                                        .foregroundColor(.blue)
                                }
                                
                                Text("Streakat freeze, bir günü kaçırdığında streakat'ini korur.")
                                    .font(.system(size: 12))
                                    .foregroundColor(AppColors.textSecondary)
                                    .padding(.top, 4)
                                
                                Button(action: {
                                    if viewModel.buyStreakFreeze() {
                                        showStreakFreezeSuccess = true
                                    } else {
                                        showStreakFreezeError = true
                                    }
                                }) {
                                    HStack {
                                        Image(systemName: "snowflake")
                                        Text("Streakat Freeze Satın Al (\(GameConstants.streakFreezeCost) XP)")
                                            .font(.system(size: 14, weight: .semibold))
                                    }
                                    .foregroundColor(viewModel.canAffordStreakFreeze() ? .white : AppColors.textSecondary)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(
                                        viewModel.canAffordStreakFreeze()
                                            ? LinearGradient(
                                                colors: [AppColors.teal, AppColors.secondary],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                            : LinearGradient(
                                                colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.2)],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                    )
                                    .cornerRadius(12)
                                }
                                .disabled(!viewModel.canAffordStreakFreeze())
                                .padding(.top, 8)
                            }
                            .padding()
                            .background(AppColors.cardBackground)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Bildirimler")
                                .font(AppFonts.headline)
                                .foregroundColor(AppColors.textPrimary)
                            
                            Toggle("Namaz Vakti Hatırlatmaları", isOn: $notificationsEnabled)
                                .font(AppFonts.body)
                                .padding()
                                .background(AppColors.cardBackground)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Veriler")
                                .font(AppFonts.headline)
                                .foregroundColor(AppColors.textPrimary)
                            
                            Button(action: { showResetConfirmation = true }) {
                                HStack {
                                    Image(systemName: "arrow.counterclockwise")
                                    Text("Tüm Verileri Sıfırla")
                                        .font(AppFonts.body)
                                }
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(AppColors.cardBackground)
                                .cornerRadius(12)
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            Text("Onboarding ekranından yeniden başlarsın. Tüm ilerleme silinir.")
                                .font(.system(size: 12))
                                .foregroundColor(AppColors.textSecondary)
                        }
                        .padding(.horizontal)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Hakkında")
                                .font(AppFonts.headline)
                                .foregroundColor(AppColors.textPrimary)
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("NamazGo")
                                    .font(AppFonts.body)
                                    .foregroundColor(AppColors.textPrimary)
                                
                                Text("Oyunlaştırılmış namaz takip uygulaması")
                                    .font(AppFonts.caption)
                                    .foregroundColor(AppColors.textSecondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(AppColors.cardBackground)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        
                        Spacer(minLength: 100)
                    }
                }
            }
            .navigationTitle("Ayarlar")
            .navigationBarTitleDisplayMode(.large)
        }
        .alert("Streakat Freeze Satın Alındı! 🛡️", isPresented: $showStreakFreezeSuccess) {
            Button("Tamam", role: .cancel) { }
        } message: {
            Text("Streakat'ini korumak için bir Streakat Freeze kazandın!")
        }
        .alert("Yetersiz XP", isPresented: $showStreakFreezeError) {
            Button("Tamam", role: .cancel) { }
        } message: {
            Text("Streakat Freeze satın almak için en az \(GameConstants.streakFreezeCost) XP gerekiyor. Şu an \(viewModel.userProgress.totalXP) XP'n var.")
        }
        .alert("Tüm Verileri Sıfırla?", isPresented: $showResetConfirmation) {
            Button("İptal", role: .cancel) { }
            Button("Sıfırla", role: .destructive) {
                PersistenceService.shared.resetAllData()
                NotificationCenter.default.post(name: .appDidReset, object: nil)
            }
        } message: {
            Text("Tüm ilerleme, streak ve ayarlar silinecek. Onboarding ekranından yeniden başlayacaksın.")
        }
        .onAppear {
            NotificationService.shared.requestAuthorization()
            if notificationsEnabled {
                NotificationService.shared.schedulePrayerReminders()
                NotificationService.shared.scheduleStreakReminder()
            }
        }
        .onChange(of: notificationsEnabled) { newValue in
            if newValue {
                NotificationService.shared.schedulePrayerReminders()
                NotificationService.shared.scheduleStreakReminder()
            } else {
                NotificationService.shared.cancelAllNotifications()
            }
        }
    }
}
