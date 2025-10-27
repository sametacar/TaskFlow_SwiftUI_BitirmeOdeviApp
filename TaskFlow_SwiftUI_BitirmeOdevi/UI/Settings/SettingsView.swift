import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var viewModel: SettingsViewModel
    @State private var showLogoutAlert = false

    var body: some View {
        NavigationView {
            List {
                // Kullanıcı Bilgileri
                Section {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .foregroundColor(.blue)
                            .font(.system(size: 40))

                        VStack(alignment: .leading, spacing: 4) {
                            Text(AuthManager.shared.currentUserName ?? "Kullanıcı")
                                .font(.headline)

                            Text(AuthManager.shared.currentUser?.email ?? "")
                                .font(.caption)
                                .foregroundColor(.secondary)

                            if let role = AuthManager.shared.currentUserRole {
                                Text(role.capitalized)
                                    .font(.caption)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(role.lowercased() == "admin" ? Color.orange : Color.blue)
                                    .cornerRadius(4)
                            }
                        } //: VStack
                        .padding(.leading, 8)
                    } //: HStack
                    .padding(.vertical, 8)
                    .listRowBackground(Color.customSecondaryBackground)
                } header: {
                    Text("Hesap")
                }

                // Görünüm Ayarları
                Section {
                    Toggle(isOn: $viewModel.isDarkMode) {
                        HStack {
                            Image(systemName: viewModel.isDarkMode ? "moon.fill" : "sun.max.fill")
                                .foregroundColor(viewModel.isDarkMode ? .yellow : .orange)
                                .font(.title2)

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Dark Tema")
                                    .font(.headline)

                                Text(viewModel.isDarkMode ? "Karanlık mod aktif" : "Aydınlık mod aktif")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .tint(.blue)
                    .listRowBackground(Color.customSecondaryBackground)
                } header: {
                    Text("Görünüm")
                }

                // Çıkış Yap
                Section {
                    Button {
                        showLogoutAlert = true
                    } label: {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .foregroundColor(.red)
                                .font(.title2)

                            Text("Çıkış Yap")
                                .font(.headline)
                                .foregroundColor(.red)

                            Spacer()

                            if viewModel.isLoggingOut {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .red))
                            }
                        } //: HStack - Button
                    } //: Button
                    .disabled(viewModel.isLoggingOut)
                    .listRowBackground(Color.customSecondaryBackground)
                } //: Section
            } //: List
            .scrollContentBackground(.hidden)
            .background(Color.customBackground)
            .navigationTitle("Ayarlar")
            .alert("Çıkış Yap", isPresented: $showLogoutAlert) {
                Button("İptal", role: .cancel) { }
                Button("Çıkış Yap", role: .destructive) {
                    logout()
                }
            } message: {
                Text("Çıkış yapmak istediğinize emin misiniz?")
            }
            .onAppear {
                // ModelContext'i ViewModel'e set et
                viewModel.setModelContext(modelContext)
            }
        } //: NavigationView
    }

    // Logout işlemini ViewModel'e delege et
    private func logout() {
        _Concurrency.Task {
            await viewModel.logout()
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(SettingsViewModel())
}
