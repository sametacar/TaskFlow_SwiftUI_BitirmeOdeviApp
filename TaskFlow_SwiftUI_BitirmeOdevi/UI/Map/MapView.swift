
import SwiftUI
import MapKit

struct MapView: View {
    @ObservedObject private var viewModel = MapViewModel()
    @ObservedObject private var locationManager = LocationManager.shared

    var body: some View {
        NavigationView {
            ZStack(alignment: .topLeading) {
                // Harita - iOS 17+ modern API
                Map(position: $viewModel.cameraPosition) {
                    if let location = viewModel.currentLocation {
                        Marker("Konumunuz", coordinate: location.coordinate)
                            .tint(.red)
                    }
                }
                .ignoresSafeArea()

                // Konum bilgisi kartı
                if let location = viewModel.currentLocation {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "location.fill")
                                .foregroundColor(.blue)

                            Text("Mevcut Konumunuz")
                                .font(.headline)
                        }

                        Divider()

                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("Enlem:")
                                    .font(.caption)
                                    .foregroundColor(.secondary)

                                Text(String(format: "%.6f", location.latitude))
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .fontDesign(.monospaced)
                            }

                            HStack {
                                Text("Boylam:")
                                    .font(.caption)
                                    .foregroundColor(.secondary)

                                Text(String(format: "%.6f", location.longitude))
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .fontDesign(.monospaced)
                            }
                        } //: VStack
                    } //: VStack - konum info kartı
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.customSecondaryBackground)
                            .shadow(radius: 5)
                    )
                    .padding()
                }

                // Hata mesajı
                if let error = viewModel.locationError {
                    VStack {
                        Spacer()

                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.orange)

                            Text(error)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        } //: HStack
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.customSecondaryBackground)
                                .shadow(radius: 5)
                        )
                        .padding()
                    } //: VStack
                }

                // Yükleniyor göstergesi
                if viewModel.isLoading {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            ProgressView("Konum alınıyor...")
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.customSecondaryBackground)
                                        .shadow(radius: 5)
                                )
                            Spacer()
                        }
                        Spacer()
                    }
                }

                // Konum izni durumu kontrolü
                if locationManager.authorizationStatus == .notDetermined {
                    // İlk kez izin isteme
                    VStack {
                        Spacer()

                        VStack(spacing: 16) {
                            Image(systemName: "location.circle.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.blue)

                            Text("Konum İzni")
                                .font(.headline)
                                .foregroundColor(.primary)

                            Text("Haritayı kullanabilmek için konum erişimi gereklidir.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)

                            Button {
                                locationManager.requestLocationPermission()
                            } label: {
                                HStack {
                                    Image(systemName: "location.fill")
                                    Text("Konum İzni Ver")
                                        .fontWeight(.semibold)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            } //: Button
                        } //: VStack
                        .padding(24)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.customSecondaryBackground)
                                .shadow(radius: 10)
                        )
                        .padding(.horizontal, 32)

                        Spacer()
                    } //: VStack
                } else if locationManager.authorizationStatus == .denied || locationManager.authorizationStatus == .restricted {
                    // Ayarlara yönlendir
                    VStack {
                        Spacer()

                        VStack(spacing: 16) {
                            Image(systemName: "location.slash.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.orange)

                            Text("Konum İzni Reddedildi")
                                .font(.headline)
                                .foregroundColor(.primary)

                            Text("Haritayı kullanabilmek için Ayarlar'dan konum iznini açmanız gerekmektedir.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)

                            Button {
                                openAppSettings() // Settings'i aç
                            } label: {
                                HStack {
                                    Image(systemName: "gear")
                                    Text("Ayarlara Git")
                                        .fontWeight(.semibold)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.orange)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            } //: Button
                        } // VStack
                        .padding(24)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.customSecondaryBackground)
                                .shadow(radius: 10)
                        )
                        .padding(.horizontal, 32)

                        Spacer()
                    } //: VStack
                }
            } // ZStack
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.refreshLocation()
                    } label: {
                        Image(systemName: "location.fill")
                            .foregroundColor(.blue)
                    }
                }
            } //: toolbar
            .onAppear {
                viewModel.updateLocationFromManager()
            }
        }
    }

    // iOS Ayarlar sayfası
    private func openAppSettings() {
        if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
            if UIApplication.shared.canOpenURL(settingsURL) {
                UIApplication.shared.open(settingsURL)
            }
        }
    }
}

#Preview {
    MapView()
}
