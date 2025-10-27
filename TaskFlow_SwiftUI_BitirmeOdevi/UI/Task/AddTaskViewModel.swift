//
//  AddTaskViewModel.swift
//  TaskFlow_SwiftUI_BitirmeOdevi
//
//  Created by vili on 21.10.2025.
//

import Foundation
import Combine

typealias TaskModel = Task

class AddTaskViewModel: ObservableObject {
    // Form alanları
    @Published var taskTitle: String = ""
    @Published var taskDescription: String = ""
    @Published var selectedSLADate: Date = Date()
    @Published var selectedUser: UserItem?
    @Published var selectedCategory: Category = .category_1
    @Published var selectedPriority: Int = 3
    @Published var locationLat: Double = 0.0
    @Published var locationLong: Double = 0.0

    // Kullanıcı listesi
    @Published var availableUsers: [UserItem] = []

    // UI state
    @Published var isLoading: Bool = false
    @Published var showSuccessAlert: Bool = false
    @Published var errorMessage: String?
    @Published var showErrorAlert: Bool = false

    private let taskService = TaskService.shared
    private let userService = UserService.shared
    private let locationManager = LocationManager.shared

    init() {
        loadUsers()
        loadLocation()
    }

    // Kullanıcıları Firestore'dan yükle
    func loadUsers() {
        isLoading = true

        _Concurrency.Task {
            do {
                let users = try await userService.fetchUsers()

                await MainActor.run {
                    self.isLoading = false
                    self.availableUsers = users

                    // İlk kullanıcıyı default seç
                    if let firstUser = users.first {
                        self.selectedUser = firstUser
                    }
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                    self.errorMessage = "Kullanıcılar yüklenemedi: \(error.localizedDescription)"
                    self.showErrorAlert = true
                }
            }
        }
    }

    // Konumu LocationManager'dan al
    func loadLocation() {
        if let lat = locationManager.currentLatitude,
           let long = locationManager.currentLongitude {
            locationLat = lat
            locationLong = long
        } else {
            // Konum henüz hazır değilse, tekrar dene
            locationManager.fetchCurrentLocation { [weak self] lat, long in
                DispatchQueue.main.async {
                    self?.locationLat = lat ?? 0.0
                    self?.locationLong = long ?? 0.0
                }
            }
        }
    }

    // Form validasyonu
    func validateForm() -> Bool {
        guard !taskTitle.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Görev adı boş olamaz"
            showErrorAlert = true
            return false
        }

        guard selectedUser != nil else {
            errorMessage = "Lütfen bir kullanıcı seçin"
            showErrorAlert = true
            return false
        }

        guard locationLat != 0.0 && locationLong != 0.0 else {
            errorMessage = "Konum bilgisi alınamadı. Lütfen tekrar deneyin."
            showErrorAlert = true
            return false
        }

        return true
    }

    // Görevi kaydet
    @MainActor
    func saveTask(completion: @escaping (Bool) -> Void) {
        guard validateForm() else {
            completion(false)
            return
        }

        guard let assignedUser = selectedUser else {
            completion(false)
            return
        }

        isLoading = true

        // Current user ID'sini al
        let currentUserId = AuthManager.shared.currentUser?.uid ?? ""

        let newTask = TaskModel(
            title: taskTitle,
            description: taskDescription,
            slaTime: selectedSLADate,
            assignedUser: assignedUser.uid ?? "", // Firebase Auth UID kullan
            status: .planned,
            locationLat: locationLat,
            locationLong: locationLong,
            priority: selectedPriority,
            category: selectedCategory,
            owner: currentUserId // Giriş yapan kullanıcının ID'si
        )

        _Concurrency.Task {
            do {
                try await taskService.saveTask(newTask)
                isLoading = false
                showSuccessAlert = true
                resetForm()
                completion(true)
            } catch {
                isLoading = false
                errorMessage = "Görev kaydedilemedi: \(error.localizedDescription)"
                showErrorAlert = true
                completion(false)
            }
        }
    }

    // Formu sıfırla
    func resetForm() {
        taskTitle = ""
        taskDescription = ""
        selectedSLADate = Date()
        selectedCategory = .category_1
        selectedPriority = 3
        selectedUser = availableUsers.first
        loadLocation()
    }

    // Konum string'i oluştur
    var locationString: String {
        if locationLat == 0.0 && locationLong == 0.0 {
            return "Konum alınıyor..."
        }
        return "Lat: \(String(format: "%.6f", locationLat)), Long: \(String(format: "%.6f", locationLong))"
    }
}
