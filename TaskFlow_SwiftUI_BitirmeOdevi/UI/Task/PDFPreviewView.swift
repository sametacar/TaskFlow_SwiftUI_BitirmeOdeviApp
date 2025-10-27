//
//  PDFPreviewView.swift
//  TaskFlow_SwiftUI_BitirmeOdevi
//
//  Created by Claude on 2025-10-22.
//

import SwiftUI
import PDFKit

struct PDFPreviewView: View {
    @Environment(\.dismiss) var dismiss
    let pdfData: Data
    let task: Task
    var onSave: () -> Void

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // PDF Önizleme
                PDFKitView(data: pdfData)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                // Alt Butonlar
                HStack(spacing: 16) {
                    Button(action: {
                        dismiss()
                    }) {
                        HStack {
                            Image(systemName: "xmark.circle.fill")
                            Text("İptal")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.gray)
                        .cornerRadius(12)
                    }

                    Button(action: {
                        onSave()
                        dismiss()
                    }) {
                        HStack {
                            Image(systemName: "arrow.down.doc.fill")
                            Text("Kaydet")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                    }
                }
                .padding()
                .background(Color(.systemBackground))
            }
            .navigationTitle("Rapor Önizleme")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: sharePDF) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
        }
    }

    private func sharePDF() {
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

// PDFKit View Wrapper
struct PDFKitView: UIViewRepresentable {
    let data: Data

    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true
        pdfView.displayMode = .singlePageContinuous
        pdfView.displayDirection = .vertical
        pdfView.backgroundColor = UIColor.systemGray6
        return pdfView
    }

    func updateUIView(_ pdfView: PDFView, context: Context) {
        if let document = PDFDocument(data: data) {
            pdfView.document = document
        }
    }
}

#Preview {
    PDFPreviewView(
        pdfData: Data(),
        task: Task(
            id: "1",
            title: "Test Task",
            description: "Test Description",
            slaTime: Date(),
            assignedUser: "user1",
            status: .done,
            locationLat: 0.0,
            locationLong: 0.0,
            priority: 3,
            category: .category_1,
            owner: "owner1",
            createdAt: Date(),
            updatedAt: Date()
        ),
        onSave: {}
    )
}
