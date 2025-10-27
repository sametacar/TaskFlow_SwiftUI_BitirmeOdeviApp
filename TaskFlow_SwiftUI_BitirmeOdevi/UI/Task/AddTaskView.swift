import SwiftUI

struct AddTaskView: View {
    @StateObject private var viewModel = AddTaskViewModel()
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            ZStack {
                Color.customBackground
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // 1. Görev Adı
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Görev Adı")
                                .font(.headline)
                                .foregroundColor(.primary)

                            TextField("Görev adını girin", text: $viewModel.taskTitle)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 12)
                                .background(Color.customSecondaryBackground)
                                .cornerRadius(10)
                        } //: VStack
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)

                        // 2. Konum (Read-only)
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Konum")
                                .font(.headline)
                                .foregroundColor(.primary)

                            HStack(spacing: 8) {
                                // Konum input (80%)
                                HStack {
                                    Image(systemName: "location.fill")
                                        .foregroundColor(.blue)

                                    Text(viewModel.locationString)
                                        .font(.caption)
                                        .foregroundColor(.secondary)

                                    Spacer()
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 12)
                                .background(Color.customSecondaryBackground.opacity(0.5))
                                .cornerRadius(10)
                                .frame(maxWidth: .infinity)

                                // Refresh butonu (20%)
                                Button {
                                    viewModel.loadLocation()
                                } label: {
                                    Image(systemName: "arrow.clockwise")
                                        .foregroundColor(.white)
                                        .font(.system(size: 16, weight: .semibold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(Color.blue)
                                        .cornerRadius(10)
                                } //: button
                                .frame(width: 50)
                            } //: HStack
                        } //: VStack
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)

                        // 3. Hedef Süre ve Atanan Kişi (Yan Yana)
                        HStack(spacing: 12) {
                            // Hedef Süre
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Hedef Süre")
                                    .font(.headline)
                                    .foregroundColor(.primary)

                                DatePicker("", selection: $viewModel.selectedSLADate, displayedComponents: .date)
                                    .datePickerStyle(.compact)
                                    .labelsHidden()
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color.customSecondaryBackground)
                                    .cornerRadius(10)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)

                            // Atanan
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Atanan Kişi")
                                    .font(.headline)
                                    .foregroundColor(.primary)

                                Picker("Kullanıcı Seçin", selection: $viewModel.selectedUser) {
                                    ForEach(viewModel.availableUsers) { user in
                                        Text(user.name).tag(user as UserItem?)
                                    }
                                }
                                .pickerStyle(.menu)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.customSecondaryBackground)
                                .cornerRadius(10)
                            } // VSTack
                            .frame(maxWidth: .infinity, alignment: .leading)
                        } //: HStack
                        .padding(.horizontal)

                        // 4. Kategori
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Kategori")
                                .font(.headline)
                                .foregroundColor(.primary)

                            Picker("Kategori Seçin", selection: $viewModel.selectedCategory) {
                                ForEach(Category.allCases) { category in
                                    Text(category.displayName).tag(category)
                                }
                            }
                            .pickerStyle(.menu)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.customSecondaryBackground)
                            .cornerRadius(10)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)

                        // 5. Öncelik (Priority: 1-5)
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Öncelik: \(viewModel.selectedPriority)")
                                .font(.headline)
                                .foregroundColor(.primary)

                            HStack(spacing: 8) {
                                ForEach(1...5, id: \.self) { priority in
                                    Button {
                                        viewModel.selectedPriority = priority
                                    } label: {
                                        Text("\(priority)")
                                            .font(.headline)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 12)
                                            .background(viewModel.selectedPriority == priority ? Color.blue : Color.customSecondaryBackground)
                                            .foregroundColor(viewModel.selectedPriority == priority ? .white : .primary)
                                            .cornerRadius(10)
                                    }
                                }
                            } //: HStack
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)

                        // Açıklama (Textarea)
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Açıklama")
                                .font(.headline)
                                .foregroundColor(.primary)

                            TextEditor(text: $viewModel.taskDescription)
                                .frame(height: 120)
                                .padding(8)
                                .background(Color.customSecondaryBackground)
                                .cornerRadius(10)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)

                        // Kaydet Butonu
                        Button {
                            viewModel.saveTask { success in
                                if success {
                                    // 1 saniye bekle, sonra kapat
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                        dismiss()
                                    }
                                }
                            }
                        } label: {
                            HStack {
                                if viewModel.isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Image(systemName: "checkmark.circle.fill")
                                    Text("Kaydet")
                                        .font(.headline)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        } //: Button - kaydet
                        .disabled(viewModel.isLoading)
                        .padding(.horizontal)
                        .padding(.top, 10)
                    } //: VStack
                    .padding(.vertical)
                } //: ScrollView
            } //: ZStack
            .navigationTitle("Yeni Görev")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                }
            }
            .alert("Başarılı", isPresented: $viewModel.showSuccessAlert) {
                Button("Tamam", role: .cancel) { }
            } message: {
                Text("Görev başarıyla kaydedildi!")
            }
            .alert("Hata", isPresented: $viewModel.showErrorAlert) {
                Button("Tamam", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage ?? "Bilinmeyen hata")
            }
        }
    }
}

#Preview {
    AddTaskView()
}
