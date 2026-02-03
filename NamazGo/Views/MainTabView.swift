import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var viewModel: GameViewModel
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .environmentObject(viewModel)
                .tabItem {
                    Label("Ana Sayfa", systemImage: "house.fill")
                }
                .tag(0)
            
            PrayerGuideView()
                .environmentObject(viewModel)
                .tabItem {
                    Label("Kalan Namazlar", systemImage: "book.fill")
                }
                .tag(1)
            
            AbdestGuideView()
                .tabItem {
                    Label("Abdest", systemImage: "drop.fill")
                }
                .tag(2)
            
            StatsView()
                .environmentObject(viewModel)
                .tabItem {
                    Label("İstatistik", systemImage: "chart.bar.fill")
                }
                .tag(3)
            
            SettingsView()
                .environmentObject(viewModel)
                .tabItem {
                    Label("Ayarlar", systemImage: "gearshape.fill")
                }
                .tag(4)
        }
        .accentColor(AppColors.primary)
        .sheet(isPresented: $viewModel.showStreakRecoveryDialog) {
            VStack {
                Spacer()
                StreakRecoveryView(viewModel: viewModel) {
                    viewModel.showStreakRecoveryDialog = false
                }
                Spacer()
            }
            .background(AppColors.background.opacity(0.95))
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }
}
