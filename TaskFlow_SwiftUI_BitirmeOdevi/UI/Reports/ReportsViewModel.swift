//
//  ReportsViewModel.swift
//  TaskFlow_SwiftUI_BitirmeOdevi
//
//  Created by vili on 21.10.2025.
//

import Foundation
import SwiftUI
import SwiftData

class ReportsViewModel: ObservableObject {
    @Published var showDeleteConfirmation = false
    @Published var showPDFViewer = false
    @Published var selectedReport: Report?
    @Published var reportToDelete: Report?

    private let reportService = ReportService.shared
    private var modelContext: ModelContext?

    // ModelContext'i View'den set et
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
    }

    // Rapor seç ve PDF viewer'ı aç
    func selectReport(_ report: Report) {
        selectedReport = report
        showPDFViewer = true
    }

    // Rapor silme onayı göster
    func confirmDeleteReport(_ report: Report) {
        reportToDelete = report
        showDeleteConfirmation = true
    }

    // Rapor sil
    func deleteReport() {
        guard let report = reportToDelete,
              let modelContext = modelContext else {
            reportToDelete = nil
            return
        }

        let success = reportService.deleteReport(report, context: modelContext)

        if success {
            print("Rapor silindi: \(report.taskTitle)")
        } else {
            print("Rapor silinemedi: \(report.taskTitle)")
        }

        reportToDelete = nil
    }

    // PDF yükle
    func loadPDFData(for report: Report) -> Data? {
        return reportService.loadPDFFromFile(fileName: report.pdfFileName)
    }

    // Rapor paylaş
    func shareReport(_ report: Report) {
        guard let pdfData = loadPDFData(for: report) else {
            print("PDF yüklenemedi: \(report.pdfFileName)")
            return
        }

        let activityVC = UIActivityViewController(
            activityItems: [pdfData],
            applicationActivities: nil
        )

        // Root view controller'ı bul ve activity sheet'i göster
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootViewController = windowScene.windows.first?.rootViewController {
            rootViewController.present(activityVC, animated: true)
        }
    }

    // Seçili raporu iptal et
    func clearSelection() {
        selectedReport = nil
        showPDFViewer = false
    }
}
