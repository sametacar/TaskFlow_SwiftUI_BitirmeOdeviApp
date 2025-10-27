import Foundation
import Combine
import SwiftData

class HomeViewModel: ObservableObject {
    @Published var tasks: [Task] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showErrorAlert: Bool = false

    // İstatistik  görev sayı değişkenleri
    @Published var pendingTasksCount: Int = 0      // Planned + WillDo
    @Published var activeTasksCount: Int = 0       // OnWorking + OnCheck
    @Published var completedTasksCount: Int = 0    // Done
    @Published var myTasksCount: Int = 0  // Bana ait task sayısı

    private let taskService = TaskService.shared
    private var modelContext: ModelContext?

    init() {}

    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
        loadData()
    }

    func loadData() {
        isLoading = true

        // SwiftData'dan cache'i yükle
        loadTasksFromCache()
        calculateStatistics()

        // Firestore'dan güncel veriyi çek
        _Concurrency.Task {
            do {
                let fetchedTasks = try await taskService.fetchTasks()

                await MainActor.run {
                    self.tasks = fetchedTasks
                    self.isLoading = false

                    // İstatistikleri hesapla
                    self.calculateStatistics()

                    // SwiftData'ya kaydet
                    self.saveTasksToCache(self.tasks)
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Veriler yüklenemedi: \(error.localizedDescription)"
                    self.showErrorAlert = true
                    self.isLoading = false

                    // Hata varsa cache kullan
                    self.calculateStatistics()
                }
            }
        }
    }

    // Cache'i yeniden yükle
    func refreshFromCache() {
        guard let modelContext = modelContext else { return }

        do {
            let descriptor = FetchDescriptor<Task>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
            let cachedTasks = try modelContext.fetch(descriptor)

            if !cachedTasks.isEmpty {
                self.tasks = cachedTasks
                calculateStatistics()
            }
        } catch {
            print("HomeViewModel: Cache'ten yenileme hatası: \(error)")
        }
    }

    // SwiftData'dan yükle
    private func loadTasksFromCache() {
        guard let modelContext = modelContext else { return }

        do {
            let descriptor = FetchDescriptor<Task>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
            let cachedTasks = try modelContext.fetch(descriptor)

            if !cachedTasks.isEmpty {
                self.tasks = cachedTasks
            }
        } catch {
            print("Cache'ten yükleme hatası: \(error)")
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
                print("HomeViewModel: Cache temizleme hatası: \(error)")
            }

            // Yeni task'ları kaydet
            for task in tasks {
                modelContext.insert(task)
            }

            do {
                try modelContext.save()
            } catch {
                print("HomeViewModel: Cache'e kaydetme hatası: \(error)")
            }
        }
    }

    // İstatistikleri hesapla
    private func calculateStatistics() {
        // Bekleyen Görevler: Planned + WillDo
        pendingTasksCount = tasks.filter { task in
            task.status == .planned || task.status == .willDo
        }.count

        // Aktif Görevler: OnWorking + OnCheck
        activeTasksCount = tasks.filter { task in
            task.status == .onWorking || task.status == .onCheck
        }.count

        // Tamamlanan Görevler: Done
        completedTasksCount = tasks.filter { task in
            task.status == .done
        }.count
        
        // Bana ait task sayısı (done olanlar dahil)
        myTasksCount = tasks.filter { $0.assignedUser == AuthManager.shared.currentUser?.uid }.count
    }
}
