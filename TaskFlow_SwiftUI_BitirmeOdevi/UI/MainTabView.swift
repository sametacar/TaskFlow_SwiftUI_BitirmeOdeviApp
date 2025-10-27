
import SwiftUI

struct MainTabView: View {
    init() {
        // TabBar görünümünü özelleştir - opaque background
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.customSecondaryBackground)

        UITabBar.appearance().standardAppearance = appearance
    }

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Anasayfa", systemImage: "house")
                }
            
            TasksView()
                .tabItem {
                    Label("Görevler", systemImage: "checklist")
                }

            ReportsView()
                .tabItem {
                    Label("Raporlar", systemImage: "chart.bar.fill")
                }

            MapView()
                .tabItem {
                    Label("Konum", systemImage: "location.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Ayarlar", systemImage: "gearshape.fill")
                }
        }
    }
}

#Preview {
    MainTabView()
}
