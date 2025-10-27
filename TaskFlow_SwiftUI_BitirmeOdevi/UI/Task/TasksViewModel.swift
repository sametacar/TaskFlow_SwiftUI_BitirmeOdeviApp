//
//  TasksViewModel.swift
//  TaskFlow_SwiftUI_BitirmeOdevi
//
//  Created by vili on 21.10.2025.
//

import Foundation
import Combine
import SwiftData

class TasksViewModel: ObservableObject {
    @Published var tasks: [Task] = []
    @Published var users: [UserItem] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showErrorAlert: Bool = false

    private let taskService = TaskService.shared
    private let userService = UserService.shared
    private var modelContext: ModelContext?

    init() {
    }

    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
        loadData()
    }

    // Görevleri ve kullanıcıları yükle
    func loadData() {
        isLoading = true

        // 1. Önce SwiftData'dan cache'i yükle (offline support)
        loadTasksFromCache()

        // 2. Sonra Firestore'dan güncel veriyi çek
        _Concurrency.Task {
            do {
                // Paralel olarak hem taskları hem kullanıcıları yükle
                async let tasksResult = taskService.fetchTasks()
                async let usersResult = userService.fetchUsers()

                let (fetchedTasks, fetchedUsers) = try await (tasksResult, usersResult)

                await MainActor.run {
                    self.tasks = fetchedTasks
                    self.users = fetchedUsers
                }

                await MainActor.run {
                    self.isLoading = false

                    // SwiftData'ya kaydet
                    self.saveTasksToCache(self.tasks)
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Veriler yüklenemedi: \(error.localizedDescription)"
                    self.showErrorAlert = true
                    self.isLoading = false

                    // Hata durumunda cache'ten yüklenen veriyi kullan
                    print("TasksViewModel: Firestore hatası, cache kullanılıyor")
                }
            }
        }
    }

    // Cache'i yeniden yükle (public - TaskView'den dönüldüğünde çağrılır)
    func refreshFromCache() {
        guard let modelContext = modelContext else { return }

        do {
            let descriptor = FetchDescriptor<Task>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
            let cachedTasks = try modelContext.fetch(descriptor)

            if !cachedTasks.isEmpty {
                self.tasks = cachedTasks
            }
        } catch {}
    }

    // SwiftData'dan cache'i yükle
    private func loadTasksFromCache() {
        guard let modelContext = modelContext else { return }

        do {
            let descriptor = FetchDescriptor<Task>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
            let cachedTasks = try modelContext.fetch(descriptor)

            if !cachedTasks.isEmpty {
                self.tasks = cachedTasks
            }
        } catch {
            print("TasksViewModel: Cache'ten yükleme hatası: \(error)")
        }
    }

    // SwiftData'ya kaydet
    private func saveTasksToCache(_ tasks: [Task]) {
        guard let modelContext = modelContext else { return }

        _Concurrency.Task { @MainActor in
            // Önce mevcut cache'i temizle
            do {
                let descriptor = FetchDescriptor<Task>()
                let existingTasks = try modelContext.fetch(descriptor)
                for task in existingTasks {
                    modelContext.delete(task)
                }
            } catch {
                print("TasksViewModel: Cache temizleme hatası: \(error)")
            }

            // Yeni task'ları kaydet
            for task in tasks {
                modelContext.insert(task)
            }

            do {
                try modelContext.save()
                print("TasksViewModel: \(tasks.count) task cache'e kaydedildi")
            } catch {
                print("TasksViewModel: Cache'e kaydetme hatası: \(error)")
            }
        }
    }

    // User ID'den user adını bul (uid ile de ara)
    func getUserName(by userId: String) -> String {
        // 1. ID ile ara
        if let user = users.first(where: { $0.id == userId }) {
            return user.name
        }

        // 2. UID ile ara (Firebase Auth UID)
        if let user = users.first(where: { $0.uid == userId }) {
            return user.name
        }

        // 3. Email ile ara
        if let user = users.first(where: { $0.email?.lowercased() == userId.lowercased() }) {
            return user.name
        }

        return "Bilinmeyen"
    }
}
