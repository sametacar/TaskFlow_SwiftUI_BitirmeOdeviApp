//
//  TaskService.swift
//  TaskFlow_SwiftUI_BitirmeOdevi
//
//  Created by vili on 21.10.2025.
//

import Foundation
import FirebaseFirestore

class TaskService {
    static let shared = TaskService()
    private let db = Firestore.firestore()

    private init() {}

    // Task'ı Firestore'a kaydet
    func saveTask(_ task: Task) async throws {
        let taskRef = db.collection("tasks").document("1")

        guard var taskDict = try? Firestore.Encoder().encode(task) as [String: Any] else {
            throw NSError(domain: "TaskService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Task encode edilemedi"])
        }

        // uid alanını kaldır
        taskDict.removeValue(forKey: "uid")

        // Category'yi enum key olarak kaydet
        if let categoryValue = taskDict["category"] as? String {
            // Eğer raw value ise, enum case adını bul
            if let category = Category(rawValue: categoryValue) {
                switch category {
                case .category_1: taskDict["category"] = "category_1"
                case .category_2: taskDict["category"] = "category_2"
                case .category_3: taskDict["category"] = "category_3"
                case .category_4: taskDict["category"] = "category_4"
                }
            }
        }

        // Status'u enum key olarak kaydet - (planned, willDo, onWorking, onCheck, done)
        if let statusValue = taskDict["status"] as? String {
            if let status = TaskStatus(rawValue: statusValue) {
                switch status {
                case .planned: taskDict["status"] = "planned"
                case .willDo: taskDict["status"] = "willDo"
                case .onWorking: taskDict["status"] = "onWorking"
                case .onCheck: taskDict["status"] = "onCheck"
                case .done: taskDict["status"] = "done"
                }
            }
        }

        let snapshot = try await taskRef.getDocument()
        var tasksDict: [String: Any] = [:]

        if let data = snapshot.data() {
            tasksDict = data
        }

        // Task'ı id'si ile dictionary'e ekle
        tasksDict[task.id] = taskDict

        try await taskRef.setData(tasksDict)
    }

    // Tüm task'ları getir (dictionary yapısından)
    func fetchTasks() async throws -> [Task] {
        let snapshot = try await db.collection("tasks").document("1").getDocument()

        guard let data = snapshot.data() else {
            return []
        }

        // Dictionary'deki her key-value çiftini Task'a dönüştür
        let tasks = data.compactMap { (key, value) -> Task? in
            guard let taskDict = value as? [String: Any] else {
                print("TaskService: \(key) için oluşturulamadı")
                return nil
            }

            // Status'u enum'a çevir
            var mutableTaskDict = taskDict
            if let statusString = taskDict["status"] as? String {
                // Enum case adından (planned) raw value'ya (Planlandı) çevir
                switch statusString {
                case "planned": mutableTaskDict["status"] = "Planlandı"
                case "willDo": mutableTaskDict["status"] = "Yapılacak"
                case "onWorking": mutableTaskDict["status"] = "Çalışmada"
                case "onCheck": mutableTaskDict["status"] = "Kontrol"
                case "done": mutableTaskDict["status"] = "Tamamlandı"
                default: break
                }
            }

            // Category'yi enum'a çevir
            if let categoryString = taskDict["category"] as? String {
                switch categoryString {
                case "category_1": mutableTaskDict["category"] = "Kategori 1"
                case "category_2": mutableTaskDict["category"] = "Kategori 2"
                case "category_3": mutableTaskDict["category"] = "Kategori 3"
                case "category_4": mutableTaskDict["category"] = "Kategori 4"
                default: break
                }
            }

            do {
                let task = try Firestore.Decoder().decode(Task.self, from: mutableTaskDict)
               
                return task
            } catch {
                print("TaskService: hata: \(error)")
                return nil
            }
        }

        return tasks
    }

    // Task status'unu güncelle
    func updateTaskStatus(taskId: String, status: TaskStatus) async throws {
        let taskRef = db.collection("tasks").document("1")

        // Status'u enum case adı olarak kaydet
        let statusString: String
        switch status {
        case .planned: statusString = "planned"
        case .willDo: statusString = "willDo"
        case .onWorking: statusString = "onWorking"
        case .onCheck: statusString = "onCheck"
        case .done: statusString = "done"
        }

        // Firestore'da güncelle statusu
        try await taskRef.updateData([
            "\(taskId).status": statusString,
            "\(taskId).updatedAt": Timestamp(date: Date())
        ])
    }

    // Task'ı güncelle
    func updateTask(
        taskId: String,
        description: String? = nil,
        slaTime: Date? = nil,
        category: Category? = nil,
        priority: Int? = nil
    ) async throws {
        let taskRef = db.collection("tasks").document("1")

        var updateData: [String: Any] = [
            "\(taskId).updatedAt": Timestamp(date: Date())
        ]

        //  nil olmayan alanları güncelle
        if let description = description {
            updateData["\(taskId).description"] = description
        }

        if let slaTime = slaTime {
            updateData["\(taskId).slaTime"] = Timestamp(date: slaTime)
        }

        if let category = category {
            let categoryString: String
            switch category {
            case .category_1: categoryString = "category_1"
            case .category_2: categoryString = "category_2"
            case .category_3: categoryString = "category_3"
            case .category_4: categoryString = "category_4"
            }
            updateData["\(taskId).category"] = categoryString
        }

        if let priority = priority {
            updateData["\(taskId).priority"] = priority
        }

        try await taskRef.updateData(updateData)
    }
}
