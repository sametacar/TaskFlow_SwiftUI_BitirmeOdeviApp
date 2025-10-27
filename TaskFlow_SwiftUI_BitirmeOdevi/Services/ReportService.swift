//
//  ReportService.swift
//  TaskFlow_SwiftUI_BitirmeOdevi
//
//  Created by Claude on 2025-10-22.
//

import Foundation
import SwiftData

class ReportService {
    static let shared = ReportService()

    private init() {}

    // PDF'i dosya sistemine kaydet
    func savePDFToFile(data: Data, fileName: String) -> URL? {
        guard let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            print("Documents directory bulunamadı")
            return nil
        }

        let fileURL = documentsDirectory.appendingPathComponent(fileName)

        do {
            try data.write(to: fileURL)
            print("PDF kaydedildi: \(fileURL.path)")
            return fileURL
        } catch {
            print("PDF kaydedilemedi: \(error.localizedDescription)")
            return nil
        }
    }

    // PDF'i dosya sisteminden yükle
    func loadPDFFromFile(fileName: String) -> Data? {
        guard let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            print("Documents directory bulunamadı")
            return nil
        }

        let fileURL = documentsDirectory.appendingPathComponent(fileName)

        do {
            let data = try Data(contentsOf: fileURL)
            return data
        } catch {
            print("PDF yüklenemedi: \(error.localizedDescription)")
            return nil
        }
    }

    // PDF'i dosya sisteminden sil
    func deletePDFFile(fileName: String) -> Bool {
        guard let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return false
        }

        let fileURL = documentsDirectory.appendingPathComponent(fileName)

        do {
            try FileManager.default.removeItem(at: fileURL)
            print("PDF silindi: \(fileURL.path)")
            return true
        } catch {
            print("PDF silinemedi: \(error.localizedDescription)")
            return false
        }
    }

    // Rapor oluştur ve SwiftData'ya kaydet
    func createReport(
        from task: Task,
        assignedUserName: String,
        ownerName: String,
        context: ModelContext
    ) -> Report? {
        // PDF oluştur
        guard let pdfData = PDFGenerator.generateTaskReport(
            task: task,
            assignedUserName: assignedUserName,
            ownerName: ownerName
        ) else {
            print("PDF oluşturulamadı")
            return nil
        }

        // Dosya adı oluştur
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyyMMdd_HHmmss"
        let dateString = dateFormatter.string(from: Date())
        let fileName = "report_\(task.id)_\(dateString).pdf"

        // PDF'i dosya sistemine kaydet
        guard savePDFToFile(data: pdfData, fileName: fileName) != nil else {
            print("PDF dosya sistemine kaydedilemedi")
            return nil
        }

        // Report nesnesi
        let report = Report(
            taskId: task.id,
            taskTitle: task.title,
            taskDescription: task.taskDescription,
            taskStatus: task.status.rawValue,
            assignedUser: assignedUserName,
            owner: ownerName,
            priority: task.priority,
            category: task.category.rawValue,
            slaTime: task.slaTime,
            createdAt: task.createdAt,
            completedAt: Date(),
            pdfFileName: fileName
        )

        // SwiftData'ya kaydet
        context.insert(report)

        do {
            try context.save()
            print("Rapor SwiftData'ya kaydedildi")
            return report
        } catch {
            print("Rapor SwiftData'ya kaydedilemedi: \(error.localizedDescription)")
            return nil
        }
    }

    // Tüm raporları getir
    func fetchAllReports(context: ModelContext) -> [Report] {
        let descriptor = FetchDescriptor<Report>(
            sortBy: [SortDescriptor(\.completedAt, order: .reverse)]
        )

        do {
            let reports = try context.fetch(descriptor)
            return reports
        } catch {
            return []
        }
    }

    // Raporu sil
    func deleteReport(_ report: Report, context: ModelContext) -> Bool {
        // PDF dosyasını sil
        let pdfDeleted = deletePDFFile(fileName: report.pdfFileName)

        // SwiftData'dan sil
        context.delete(report)

        do {
            try context.save()
           
            return pdfDeleted
        } catch {
            print("Rapor SwiftData'dan silinemedi: \(error.localizedDescription)")
            return false
        }
    }
}
