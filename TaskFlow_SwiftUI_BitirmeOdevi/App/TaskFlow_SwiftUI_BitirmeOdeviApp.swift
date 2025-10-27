import SwiftUI
import FirebaseCore
import SwiftData

@main
struct TaskFlow_SwiftUI_BitirmeOdeviApp: App {
    @StateObject private var settingsViewModel = SettingsViewModel()
    @StateObject private var locationManager = LocationManager.shared
    @StateObject private var authManager = AuthManager.shared

    // SwiftData container
    let modelContainer: ModelContainer

    init() {
        FirebaseApp.configure()

        // SwiftData container oluştur
        do {
            modelContainer = try ModelContainer(for: Task.self, Report.self)
        } catch {
            fatalError("SwiftData container oluşturulamadı: \(error)")
        }

        // Uygulama açılır açılmaz konumu al
        LocationManager.shared.fetchCurrentLocation { latitude, longitude in
            if let lat = latitude, let long = longitude {
                print("Konum alındı - Lat: \(lat), Long: \(long)")
            } else {
                print("Konum alınamadı")
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            if authManager.isAuthenticated {
                // Kullanıcı giriş yapmış - Ana uygulamayı göster
                MainTabView()
                    .environmentObject(settingsViewModel)
                    .environmentObject(locationManager)
                    .preferredColorScheme(settingsViewModel.isDarkMode ? .dark : .light)
            } else {
                // Kullanıcı giriş yapmamış - Login sayfasını göster
                LoginView()
                    .environmentObject(settingsViewModel)
                    .preferredColorScheme(settingsViewModel.isDarkMode ? .dark : .light)
            }
        }
        .modelContainer(modelContainer)
    }
}
