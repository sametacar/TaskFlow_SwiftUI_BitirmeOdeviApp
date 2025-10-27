//
//  TaskViewModel.swift
//  TaskFlow_SwiftUI_BitirmeOdevi
//
//  Created by vili on 22.10.2025.
//

import Foundation
import Combine
import SwiftData
import SwiftUI

class TaskViewModel: ObservableObject {
    @Published var task: Task
    @Published var assignedUserName: String = ""
    @Published var ownerName: String = ""
    @Published var isLoading: Bool = false
    @Published var isUpdatingStatus: Bool = false
    @Published var isUpdating: Bool = false
    @Published var showUpdateSuccessAlert: Bool = false
    @Published var showUpdateErrorAlert: Bool = false
    @Published var updateErrorMessage: String?
    @Published var isGeneratingPDF: Bool = false
    @Published var generatedPDFData: Data?
    @Published var showPDFPreview: Bool = false
    @Published var showSuccessAlert: Bool = false
    @Published var showErrorAlert: Bool = false

    private let userService = UserService.shared
    let taskService = TaskService.shared
    private let reportService = ReportService.shared
    private var modelContext: ModelContext?

    init(task: Task) {
        self.task = task
        loadUserNames()
    }

    // ModelContext'i View'den set et
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }

    // User isimlerini getir
    func loadUserNames() {
        isLoading = true

        _Concurrency.Task { @MainActor in
            do {
                let users = try await userService.fetchUsers()

                // Atanan kullanıcı adını bul
                self.assignedUserName = self.findUserName(userId: self.task.assignedUser, users: users)

                // Task açanın adını bul
                self.ownerName = self.findUserName(userId: self.task.owner, users: users)

                self.isLoading = false
            } catch {
                self.assignedUserName = "Hata"
                self.ownerName = "Hata"
                self.isLoading = false
            }
        }
    }

    // User ID'den user adını bul (uid ile de ara)
    private func findUserName(userId: String, users: [UserItem]) -> String {
        //  ID ile arıyoruz
        if let user = users.first(where: { $0.id == userId }) {
            return user.name
        }

        //  Yoksa UID ile arıyoruz (Firebase Auth UID)
        if let user = users.first(where: { $0.uid == userId }) {
            return user.name
        }

       return "Kullanıcı Yok"
    }

    // Status'u bir sonraki aşamaya geçirme ve cache'i güncelleme
    func moveToNextStatusAndUpdateCache() {
        guard !isUpdatingStatus else { return }

        // Sonraki status'u hesapla
        let currentStatus = task.status
        let nextStatus: TaskStatus
        switch currentStatus {
        case .planned:
            nextStatus = .willDo
        case .willDo:
            nextStatus = .onWorking
        case .onWorking:
            nextStatus = .onCheck
        case .onCheck:
            nextStatus = .done
        case .done:
            return // Tamamlanmışsa işlem yapma
        }

        isUpdatingStatus = true
        let taskId = task.id

        _Concurrency.Task {
            do {
                // Task'ın status'unu güncelle
                await MainActor.run {
                    self.task.status = nextStatus
                    self.task.updatedAt = Date()
                }

                // Firestore'a kaydet
                try await self.taskService.updateTaskStatus(taskId: taskId, status: nextStatus)

                print("Status güncellendi: \(nextStatus.displayName)")

                await MainActor.run {
                    self.isUpdatingStatus = false

                    // Cache'i güncelle (kısa bir süre sonra)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                        self?.updateSwiftDataCache()
                    }
                }
            } catch {
                print("Status güncellenemedi: \(error)")
                await MainActor.run {
                    self.isUpdatingStatus = false
                }
            }
        }
    }

    // SwiftData cache'i güncelle
    func updateSwiftDataCache() {
        guard let modelContext = modelContext else { return }

        let taskId = task.id
        let descriptor = FetchDescriptor<Task>(predicate: #Predicate { task in
            task.id == taskId
        })

        do {
            let cachedTasks = try modelContext.fetch(descriptor)
            if let cachedTask = cachedTasks.first {
                // Tüm güncel değerleri cache'e yaz
                cachedTask.status = task.status
                cachedTask.description = task.description
                cachedTask.slaTime = task.slaTime
                cachedTask.category = task.category
                cachedTask.priority = task.priority
                cachedTask.updatedAt = task.updatedAt

                try modelContext.save()
            }
        } catch { }
    }

    // Tüm değişiklikleri kaydet
    func saveAllChanges(description: String, slaTime: Date, category: Category, priority: Int) async {
        await MainActor.run {
            isUpdating = true
        }

        do {
            // Tüm alanları tek seferde güncelle
            try await taskService.updateTask(
                taskId: task.id,
                description: description,
                slaTime: slaTime,
                category: category,
                priority: priority
            )

            // Local state'i güncelleyelim
            await MainActor.run {
                self.task.description = description
                self.task.slaTime = slaTime
                self.task.category = category
                self.task.priority = priority
                self.task.updatedAt = Date()

                // SwiftData cache'i güncelle
                self.updateSwiftDataCache()

                self.isUpdating = false
                self.showUpdateSuccessAlert = true
            }
        } catch {
            print("Değişiklikler kaydedilemedi: \(error)")
            await MainActor.run {
                self.isUpdating = false
                self.updateErrorMessage = "Değişiklikler kaydedilemedi: \(error.localizedDescription)"
                self.showUpdateErrorAlert = true
            }
        }
    }

    // Rapor oluştur
    func generateReport() {
        guard task.status == .done else { return }

        isGeneratingPDF = true

        DispatchQueue.global(qos: .userInitiated).async {
            // PDF oluştur
            if let pdfData = PDFGenerator.generateTaskReport(
                task: self.task,
                assignedUserName: self.assignedUserName,
                ownerName: self.ownerName
            ) {
                DispatchQueue.main.async {
                    self.generatedPDFData = pdfData
                    self.showPDFPreview = true
                    self.isGeneratingPDF = false
                }
            } else {
                DispatchQueue.main.async {
                    self.isGeneratingPDF = false
                    self.showErrorAlert = true
                }
            }
        }
    }

    // Raporu kaydet
    func saveReport() {
        guard let pdfData = generatedPDFData,
              let modelContext = modelContext else {
            showErrorAlert = true
            return
        }

        // Dosya adı oluştur
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyyMMdd_HHmmss"
        let dateString = dateFormatter.string(from: Date())
        let fileName = "report_\(task.id)_\(dateString).pdf"

        // PDF'i dosya sistemine kaydet
        guard let _ = reportService.savePDFToFile(data: pdfData, fileName: fileName) else {
            showErrorAlert = true
            return
        }

        // Report nesnesi oluştur
        let report = Report(
            taskId: task.id,
            taskTitle: task.title,
            taskDescription: task.description,
            taskStatus: task.status.displayName,
            assignedUser: assignedUserName,
            owner: ownerName,
            priority: task.priority,
            category: task.category.displayName,
            slaTime: task.slaTime,
            createdAt: task.createdAt,
            completedAt: Date(),
            pdfFileName: fileName
        )

        // SwiftData'ya kaydet
        modelContext.insert(report)

        do {
            try modelContext.save()
            print("Rapor kaydedildi: \(fileName)")
            showSuccessAlert = true
            generatedPDFData = nil
            showPDFPreview = false
        } catch {
            print("Rapor kaydedilemedi: \(error)")
            showErrorAlert = true
        }
    }

    // MARK: - Helper Functions

    // Status rengi
    func statusColor(for status: TaskStatus) -> Color {
        switch status {
        case .planned: return .blue
        case .willDo: return .orange
        case .onWorking: return .purple
        case .onCheck: return .yellow
        case .done: return .green
        }
    }

    // Sonraki status rengi
    func nextStatusColor() -> Color {
        switch task.status {
        case .planned: return .orange  // Yapılacak
        case .willDo: return .purple   // Çalışmada
        case .onWorking: return .yellow // Kontrol
        case .onCheck: return .green   // Tamamlandı
        case .done: return .gray
        }
    }

    // Öncelik rengi
    func priorityColor(for priority: Int) -> Color {
        switch priority {
        case 1, 2: return .green
        case 3: return .orange
        case 4, 5: return .red
        default: return .gray
        }
    }

    // Tarih formatlama
    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: date)
    }

    // Tarih ve saat formatlama
    func formatDateTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: date)
    }
}
