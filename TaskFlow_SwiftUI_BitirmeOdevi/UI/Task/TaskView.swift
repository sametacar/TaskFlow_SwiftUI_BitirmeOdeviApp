//
//  TaskView.swift
//  TaskFlow_SwiftUI_BitirmeOdevi
//
//  Created by vili on 22.10.2025.
//

import SwiftUI
import SwiftData

struct TaskView: View {
    @StateObject private var viewModel: TaskViewModel
    @ObservedObject private var authManager = AuthManager.shared
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext

    // Edit mode state'leri
    @State private var isEditingDescription = false
    @State private var editedDescription = ""
    @State private var editedSLATime = Date()
    @State private var editedCategory = Category.category_1
    @State private var editedPriority = 3

    init(task: Task) {
        _viewModel = StateObject(wrappedValue: TaskViewModel(task: task))
    }

    var body: some View {
        ZStack {
            Color.customBackground
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    titleSection
                    statusAndPrioritySection
                    categorySection
                    assignedUserSection
                    ownerSection
                    slaSection
                    locationSection
                    descriptionSection
                    datesSection
                } //: VStack - main

                saveChangesButton
                changeStatusButton
                generateReportButton
            } //: ScrollView
            .padding()
        } //: ZStack
        .navigationTitle("Görev Detayı")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.setModelContext(modelContext)
        }
        .sheet(isPresented: $viewModel.showPDFPreview) {
            if let pdfData = viewModel.generatedPDFData {
                PDFPreviewView(
                    pdfData: pdfData,
                    task: viewModel.task,
                    onSave: {
                        viewModel.saveReport()
                    }
                )
            }
        }
        .alert("Başarılı", isPresented: $viewModel.showSuccessAlert) {
            Button("Tamam", role: .cancel) { }
        } message: {
            Text("Rapor başarıyla oluşturuldu ve kaydedildi.")
        }
        .alert("Hata", isPresented: $viewModel.showErrorAlert) {
            Button("Tamam", role: .cancel) { }
        } message: {
            Text("Rapor oluşturulurken bir hata oluştu.")
        }
        .alert("Güncelleme Başarılı", isPresented: $viewModel.showUpdateSuccessAlert) {
            Button("Tamam", role: .cancel) { }
        } message: {
            Text("Değişiklikler başarıyla kaydedildi.")
        }
        .alert("Güncelleme Hatası", isPresented: $viewModel.showUpdateErrorAlert) {
            Button("Tamam", role: .cancel) { }
        } message: {
            Text(viewModel.updateErrorMessage ?? "Güncelleme sırasında bir hata oluştu.")
        }
    } //: body

    // MARK: - View Components

    var titleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Görev Başlığı")
                .font(.caption)
                .foregroundColor(.secondary)

            Text(viewModel.task.title)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.customSecondaryBackground)
        .cornerRadius(12)
    }

    var statusAndPrioritySection: some View {
        HStack(spacing: 12) {
            statusBox
            priorityBox
        }
    }

    var statusBox: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Durum")
                .font(.caption)
                .foregroundColor(.secondary)

            Text(viewModel.task.status.displayName)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(viewModel.statusColor(for: viewModel.task.status))
                .cornerRadius(8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.customSecondaryBackground)
        .cornerRadius(12)
    }

    var priorityBox: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Öncelik")
                .font(.caption)
                .foregroundColor(.secondary)

            if canEditAdminFields {
                priorityPicker
            } else {
                priorityDisplay
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.customSecondaryBackground)
        .cornerRadius(12)
    }

    var priorityPicker: some View {
        Picker("Öncelik", selection: $editedPriority) {
            ForEach(1...5, id: \.self) { priority in
                HStack {
                    Image(systemName: "flag.fill")
                        .foregroundColor(viewModel.priorityColor(for: priority))
                    Text("\(priority)")
                }
                .tag(priority)
            }
        }
        .pickerStyle(.menu)
        .onAppear {
            editedPriority = viewModel.task.priority
        }
    }

    var priorityDisplay: some View {
        HStack {
            Image(systemName: "flag.fill")
                .foregroundColor(viewModel.priorityColor(for: viewModel.task.priority))
            Text("\(viewModel.task.priority)")
                .font(.title3)
                .fontWeight(.bold)
        }
    }

    var categorySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Kategori")
                .font(.caption)
                .foregroundColor(.secondary)

            if canEditAdminFields {
                categoryPicker
            } else {
                Text(viewModel.task.category.displayName)
                    .font(.subheadline)
                    .foregroundColor(.primary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.customSecondaryBackground)
        .cornerRadius(12)
    }

    var categoryPicker: some View {
        Picker("Kategori", selection: $editedCategory) {
            ForEach(Category.allCases) { category in
                Text(category.displayName).tag(category)
            }
        }
        .pickerStyle(.menu)
        .onAppear {
            editedCategory = viewModel.task.category
        }
    }

    var assignedUserSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Atanan Kişi")
                .font(.caption)
                .foregroundColor(.secondary)

            HStack {
                Image(systemName: "person.fill")
                    .foregroundColor(.blue)
                Text(viewModel.assignedUserName)
                    .font(.subheadline)
                    .foregroundColor(.primary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.customSecondaryBackground)
        .cornerRadius(12)
    }

    var ownerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Görev Sahibi")
                .font(.caption)
                .foregroundColor(.secondary)

            HStack {
                Image(systemName: "person.circle.fill")
                    .foregroundColor(.green)
                Text(viewModel.ownerName)
                    .font(.subheadline)
                    .foregroundColor(.primary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.customSecondaryBackground)
        .cornerRadius(12)
    }

    var slaSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Hedef Süre")
                .font(.caption)
                .foregroundColor(.secondary)

            if canEditAdminFields {
                slaPicker
            } else {
                slaDisplay
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.customSecondaryBackground)
        .cornerRadius(12)
    }

    var slaPicker: some View {
        DatePicker("", selection: $editedSLATime, displayedComponents: .date)
            .datePickerStyle(.compact)
            .labelsHidden()
            .onAppear {
                editedSLATime = viewModel.task.slaTime
            }
    }

    var slaDisplay: some View {
        HStack {
            Image(systemName: "calendar")
                .foregroundColor(.orange)
            Text(viewModel.formatDate(viewModel.task.slaTime))
                .font(.subheadline)
                .foregroundColor(.primary)
        }
    }

    var locationSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Konum")
                .font(.caption)
                .foregroundColor(.secondary)

            HStack {
                Image(systemName: "location.fill")
                    .foregroundColor(.red)
                Text(viewModel.task.locationString)
                    .font(.caption)
                    .foregroundColor(.primary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.customSecondaryBackground)
        .cornerRadius(12)
    }

    var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            descriptionHeader
            descriptionContent
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.customSecondaryBackground)
        .cornerRadius(12)
    }

    var descriptionHeader: some View {
        HStack {
            Text("Açıklama")
                .font(.caption)
                .foregroundColor(.secondary)

            Spacer()

            if canEditDescription {
                Button {
                    if isEditingDescription {
                        isEditingDescription = false
                    } else {
                        editedDescription = viewModel.task.description
                        isEditingDescription = true
                    }
                } label: {
                    Image(systemName: isEditingDescription ? "xmark.circle.fill" : "pencil.circle.fill")
                        .foregroundColor(isEditingDescription ? .red : .blue)
                        .font(.title3)
                }
            }
        }
    }

    var descriptionContent: some View {
        Group {
            if isEditingDescription {
                TextEditor(text: $editedDescription)
                    .frame(minHeight: 100)
                    .padding(8)
                    .background(Color.customBackground)
                    .cornerRadius(8)
            } else {
                Text(viewModel.task.description.isEmpty ? "Açıklama yok" : viewModel.task.description)
                    .font(.subheadline)
                    .foregroundColor(viewModel.task.description.isEmpty ? .secondary : .primary)
            }
        }
    }

    var datesSection: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Oluşturulma:")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text(viewModel.formatDateTime(viewModel.task.createdAt))
                    .font(.caption)
                    .foregroundColor(.primary)
            }

            HStack {
                Text("Son Güncelleme:")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text(viewModel.formatDateTime(viewModel.task.updatedAt))
                    .font(.caption)
                    .foregroundColor(.primary)
            }
        }
        .padding()
        .background(Color.customSecondaryBackground)
        .cornerRadius(12)
    }

    @ViewBuilder
    var saveChangesButton: some View {
        if canEditDescription || canEditAdminFields {
            Button {
                let _ = _Concurrency.Task {
                    await viewModel.saveAllChanges(
                        description: editedDescription,
                        slaTime: editedSLATime,
                        category: editedCategory,
                        priority: editedPriority
                    )
                    isEditingDescription = false
                }
            } label: {
                HStack {
                    if viewModel.isUpdating {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Image(systemName: "square.and.arrow.down.fill")
                        Text("Değişiklikleri Kaydet")
                            .font(.headline)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.green)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(viewModel.isUpdating)
            .padding(.horizontal)
            .padding(.top, 20)
        }
    }

    @ViewBuilder
    var changeStatusButton: some View {
        if canChangeStatus {
            Button {
                viewModel.moveToNextStatusAndUpdateCache()
            } label: {
                HStack {
                    Image(systemName: "arrow.right.circle.fill")
                    Text(nextStatusButtonText)
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(viewModel.nextStatusColor())
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .padding(.horizontal)
            .padding(.top, 20)
        }
    }

    @ViewBuilder
    var generateReportButton: some View {
        if viewModel.task.status == .done && canGenerateReport {
            Button {
                viewModel.generateReport()
            } label: {
                HStack {
                    if viewModel.isGeneratingPDF {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .padding(.trailing, 8)
                    } else {
                        Image(systemName: "doc.text.fill")
                    }
                    Text(viewModel.isGeneratingPDF ? "Oluşturuluyor..." : "Rapor Oluştur")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(viewModel.isGeneratingPDF ? Color.gray : Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(viewModel.isGeneratingPDF)
            .padding(.horizontal)
        }
    }

    // MARK: - Computed Properties

    // Status değiştirme yetkisi kontrolü
    var canChangeStatus: Bool {
        // Tamamlanmışsa buton gösterme
        guard viewModel.task.status != .done else { return false }

        // Admin veya atanan kullanıcı ise göster
        let isAdmin = AuthManager.shared.isAdmin
        let isAssignedUser = AuthManager.shared.currentUser?.uid == viewModel.task.assignedUser

        return isAdmin || isAssignedUser
    }

    // Rapor oluşturma yetkisi kontrolü
    var canGenerateReport: Bool {
        // Admin veya atanan kullanıcı ise göster
        let isAdmin = AuthManager.shared.isAdmin
        let isAssignedUser = AuthManager.shared.currentUser?.uid == viewModel.task.assignedUser

        return isAdmin || isAssignedUser
    }

    // Açıklama düzenleme yetkisi (admin veya atanan kullanıcı)
    var canEditDescription: Bool {
        let isAdmin = AuthManager.shared.isAdmin
        let isAssignedUser = AuthManager.shared.currentUser?.uid == viewModel.task.assignedUser

        return isAdmin || isAssignedUser
    }

    // SLA, Kategori, Öncelik düzenleme yetkisi (sadece admin)
    var canEditAdminFields: Bool {
        return AuthManager.shared.isAdmin
    }

    // Sonraki status buton metni
    var nextStatusButtonText: String {
        switch viewModel.task.status {
        case .planned: return "Yapılacak'a Geçir"
        case .willDo: return "Çalışmaya Başla"
        case .onWorking: return "Kontrole Gönder"
        case .onCheck: return "Tamamla"
        case .done: return ""
        }
    }
}

#Preview {
    NavigationView {
        TaskView(task: Task(
            title: "Örnek Görev",
            description: "Açıklama",
            slaTime: Date(),
            assignedUser: "user5",
            status: .planned,
            locationLat: 41.0082,
            locationLong: 28.9784,
            priority: 3,
            category: .category_1,
            owner: "user10"
        ))
    }
}
