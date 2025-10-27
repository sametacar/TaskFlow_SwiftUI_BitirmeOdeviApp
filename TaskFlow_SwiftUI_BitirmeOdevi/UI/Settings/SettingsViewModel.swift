//
//  SettingsViewModel.swift
//  TaskFlow_SwiftUI_BitirmeOdevi
//
//  Created by vili on 21.10.2025.
//

import SwiftUI
import SwiftData

class SettingsViewModel: ObservableObject {
    @Published var isDarkMode: Bool {
        didSet {
            UserDefaults.standard.set(isDarkMode, forKey: "isDarkMode")
        }
    }

    @Published var isLoggingOut: Bool = false

    private var modelContext: ModelContext?

    init() {
        // Default olarak dark mode açık
        self.isDarkMode = UserDefaults.standard.object(forKey: "isDarkMode") as? Bool ?? true
    }

    // ModelContext'i View'den set et
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }

    // Çıkış yap
    func logout() async {
        await MainActor.run {
            isLoggingOut = true
        }

        // SwiftData'daki tüm verileri sil
        await MainActor.run {
            deleteAllSwiftData()
        }

        // AuthManager'dan çıkış (UI güncellemeleri tetikler, main thread'de olmalı)
        await MainActor.run {
            AuthManager.shared.logout()
        }

        await MainActor.run {
            isLoggingOut = false
        }
    }

    // SwiftData'daki tüm verileri sil
    func deleteAllSwiftData() {
        // SwiftData var mı
        guard let modelContext = modelContext else {
            return
        }

        do {
            // Tüm Task'ları sil
            try modelContext.delete(model: Task.self)

            // Tüm Report'ları sil
            try modelContext.delete(model: Report.self)

            try modelContext.save()

            print("Tüm SwiftData verileri silindi")
        } catch {}
    }
}
