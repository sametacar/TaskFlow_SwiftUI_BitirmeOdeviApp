import SwiftUI
import SwiftData

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationView {
            ZStack {
                Color.customBackground
                    .ignoresSafeArea()

                if viewModel.isLoading {
                    ProgressView("Yükleniyor...")
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            // Hoşgeldin mesajı
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Anasayfa")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundColor(.primary)

                                Text("Görev özet bilgileriniz")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                            .padding(.top)

                            // Toplam görev sayısı
                            TotalTasksCard(totalCount: viewModel.tasks.count)
                                .padding(.horizontal)

                            // İstatistik kartları (2x2 grid)
                            VStack(spacing: 16) {
                                HStack(spacing: 16) {
                                    // Bekleyen Görevler
                                    StatCard(
                                        title: "Bekleyen",
                                        count: viewModel.pendingTasksCount,
                                        icon: "clock.fill",
                                        color: .blue
                                    )

                                    // Aktif Görevler
                                    StatCard(
                                        title: "Aktif",
                                        count: viewModel.activeTasksCount,
                                        icon: "bolt.fill",
                                        color: .purple
                                    )
                                } //: HStack

                                HStack(spacing: 16) {
                                    // Tamamlanan Görevler
                                    StatCard(
                                        title: "Tamamlanan",
                                        count: viewModel.completedTasksCount,
                                        icon: "checkmark.circle.fill",
                                        color: .green
                                    )

                                    // Bana Atanan Görevler
                                    StatCard(
                                        title: "Bana Atanan",
                                        count: viewModel.myTasksCount,
                                        icon: "person.fill",
                                        color: .orange
                                    )
                                } //: HStack
                            } //: VStack
                            .padding(.horizontal)
                        } //: VStack - ana division
                        .padding(.vertical)
                    } //: ScrollView
                    .refreshable {
                        viewModel.loadData()
                    }
                }
            }
            .alert("Hata", isPresented: $viewModel.showErrorAlert) {
                Button("Tamam", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage ?? "Bilinmeyen hata")
            }
            .onAppear {
                viewModel.setModelContext(modelContext)
            }
        }
    }
}

// Toplam görev kartı
struct TotalTasksCard: View {
    let totalCount: Int

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .font(.title)
                    .foregroundColor(.white)

                Spacer()

                Text("\(totalCount)")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(.white)
            } //: Hstack

            HStack {
                Text("Toplam Görev Sayısı")
                    .font(.headline)
                    .foregroundColor(.white.opacity(0.9))

                Spacer()
            }
        } //: VStack
        .padding(20)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.7)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .shadow(color: Color.blue.opacity(0.3), radius: 8, x: 0, y: 4)
    } //: body
}

// İstatistik kartı
struct StatCard: View {
    let title: String
    let count: Int
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)

                Spacer()
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("\(count)")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.primary)

                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } //: Vstack
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.customSecondaryBackground)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.2), lineWidth: 2)
        )
        .shadow(color: color.opacity(0.1), radius: 4, x: 0, y: 2)
    } //: body
}

#Preview {
    HomeView()
}
