
import SwiftUI
import SwiftData
import PDFKit

struct ReportsView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = ReportsViewModel()
    @Query(sort: \Report.completedAt, order: .reverse) private var reports: [Report]

    var body: some View {
        NavigationView {
            ZStack {
                Color.customBackground
                    .ignoresSafeArea()

                if reports.isEmpty {
                    // Rapor yoksa
                    VStack(spacing: 16) {
                        Image(systemName: "doc.text.magnifyingglass")
                            .font(.system(size: 64))
                            .foregroundColor(.gray)

                        Text("Henüz Rapor Yok")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)

                    } // VStack
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(reports) { report in
                                ReportRowView(report: report)
                                    .onTapGesture {
                                        viewModel.selectReport(report)
                                    }
                                    .contextMenu {
                                        Button(action: {
                                            viewModel.selectReport(report)
                                        }) {
                                            Label("Raporu Görüntüle", systemImage: "eye.fill")
                                        }

                                        Button(action: {
                                            viewModel.shareReport(report)
                                        }) {
                                            Label("Paylaş", systemImage: "square.and.arrow.up")
                                        }

                                        Button(role: .destructive, action: {
                                            viewModel.confirmDeleteReport(report)
                                        }) {
                                            Label("Sil", systemImage: "trash")
                                        }
                                    }
                            }
                        } //: LazyVStack
                        .padding()
                    } //: ScrollView
                }
            } //: ZStack
            .navigationTitle("Raporlar")
            .sheet(isPresented: $viewModel.showPDFViewer) {
                if let report = viewModel.selectedReport,
                   let pdfData = viewModel.loadPDFData(for: report) {
                    PDFViewerSheet(pdfData: pdfData, report: report)
                }
            }
            .alert("Raporu Sil", isPresented: $viewModel.showDeleteConfirmation) {
                Button("İptal", role: .cancel) {
                    viewModel.reportToDelete = nil
                }
                
                Button("Sil", role: .destructive) {
                    viewModel.deleteReport()
                }
            } message: {
                Text("Bu raporu silmek istediğinizden emin misiniz?")
            } //: Alert
            .onAppear {
                viewModel.setModelContext(modelContext)
            }
        } //: NavigationView
    }
}

struct ReportRowView: View {
    let report: Report

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Başlık ve Durum
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(report.taskTitle)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(2)

                    Text(report.taskStatus)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.green)
                        .cornerRadius(6)
                } //: VStack

                Spacer()

                Image(systemName: "doc.text.fill")
                    .font(.title2)
                    .foregroundColor(.blue)
            } //: HStack

            // Bilgiler
            VStack(spacing: 8) {
                HStack {
                    Label(report.assignedUser, systemImage: "person.fill")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                }

                HStack {
                    Text("Rapor Tarihi:")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Text(formatDate(report.completedAt))
                        .font(.caption2)
                        .foregroundColor(.primary)
                    Spacer()
                } //: HStack
            } //: VStack
        } //: VStack - main VStack
        .padding()
        .background(Color.customSecondaryBackground)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    } //: body

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: date)
    }
}

struct PDFViewerSheet: View {
    @Environment(\.dismiss) var dismiss
    let pdfData: Data
    let report: Report

    var body: some View {
        NavigationView {
            VStack {
                PDFKitView(data: pdfData)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .navigationTitle(report.taskTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Kapat") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: shareReport) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            } //: toolbar
        } //: NavigationView
    }

    private func shareReport() {
        let activityVC = UIActivityViewController(
            activityItems: [pdfData],
            applicationActivities: nil
        )

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootViewController = windowScene.windows.first?.rootViewController {
            rootViewController.present(activityVC, animated: true)
        }
    }
}

#Preview {
    ReportsView()
        .modelContainer(for: Report.self)
}
