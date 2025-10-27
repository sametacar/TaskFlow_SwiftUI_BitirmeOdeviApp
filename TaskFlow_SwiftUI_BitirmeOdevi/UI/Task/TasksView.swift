//
//  TasksView.swift
//  TaskFlow_SwiftUI_BitirmeOdevi
//
//  Created by vili on 21.10.2025.
//

import SwiftUI
import SwiftData

struct TasksView: View {
    @StateObject private var viewModel = TasksViewModel()
    @ObservedObject private var authManager = AuthManager.shared
    @State private var showAddTask = false
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationView {
            ZStack {
                Color.customBackground
                    .ignoresSafeArea()

                if viewModel.isLoading {
                    ProgressView("Yükleniyor...")
                } else if viewModel.tasks.isEmpty {
                    VStack {
                        Text("Henüz görev yok")
                            .font(.title2)
                            .foregroundColor(.secondary)
                        Text("Yeni görev eklemek için + butonuna tıklayın")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.top, 4)
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(viewModel.tasks) { task in
                                NavigationLink(destination: TaskView(task: task)) {
                                    TaskRowView(task: task, viewModel: viewModel)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding()
                        .onAppear {
                            // TaskView'den geri dönüldüğünde cache'i yeniden yükle
                            viewModel.refreshFromCache()
                        }
                    } //:ScrollView
                }
            }
            .navigationTitle("Görevler")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Sadece admin kullanıcılar görev ekleyebilir
                if authManager.isAdmin {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button {
                            showAddTask = true
                        } label: {
                            Image(systemName: "plus")
                                .font(.title2)
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
            .sheet(isPresented: $showAddTask, onDismiss: {
                // Sheet kapandığında görevleri yeniden yükle
                viewModel.loadData()
            }) {
                AddTaskView()
            }
            .alert("Hata", isPresented: $viewModel.showErrorAlert) {
                Button("Tamam", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage ?? "Bilinmeyen hata")
            }
            .onAppear {
                // Model context'i viewModel'e set et
                viewModel.setModelContext(modelContext)
            }
        }
    }
}

// Task satırı
struct TaskRowView: View {
    let task: Task
    let viewModel: TasksViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(task.title)
                    .font(.headline)
                    .foregroundColor(.primary)

                Spacer()

                // Status badge
                Text(task.status.displayName)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statusColor(for: task.status))
                    .foregroundColor(.white)
                    .cornerRadius(8)
            } //: HStack

            HStack {
                Image(systemName: "person.fill")
                    .font(.caption)
                    .foregroundColor(.blue)

                Text("Atanan: \(viewModel.getUserName(by: task.assignedUser))")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Spacer()

                // Priority
                HStack(spacing: 2) {
                    Image(systemName: "flag.fill")
                        .font(.caption)
                        .foregroundColor(priorityColor(for: task.priority))
                    Text("Öncelik: \(task.priority)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } //: HStack - priority
            } //: HStack
        } //: VStack - main
        .padding()
        .background(backgroundColorForSLA)
        .cornerRadius(12)
    } //: body

    // SLA süresine göre arka plan rengi
    var backgroundColorForSLA: Color {
        // Tamamlanmış görevler için normal arka plan
        guard task.status != .done else {
            return Color.customSecondaryBackground
        }

        let calendar = Calendar.current
        let now = Date()

        // SLA tarihi ile şu anki tarih arasındaki gün farkını hesapla
        if let daysDifference = calendar.dateComponents([.day], from: now, to: task.slaTime).day {
            // 1 gün veya daha az kaldıysa kırmızı tonlu arka plan
            if daysDifference <= 1 {
                return Color.red.opacity(0.15)
            }
        }

        return Color.customSecondaryBackground
    }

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

    // Öncelik rengi
    func priorityColor(for priority: Int) -> Color {
        switch priority {
        case 1, 2: return .green
        case 3: return .orange
        case 4, 5: return .red
        default: return .gray
        }
    }
}

#Preview {
    TasksView()
}
