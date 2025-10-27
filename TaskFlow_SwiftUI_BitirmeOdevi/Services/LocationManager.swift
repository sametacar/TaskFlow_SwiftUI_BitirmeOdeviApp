
import Foundation
import CoreLocation
import Combine

class LocationManager: NSObject, ObservableObject {
    static let shared = LocationManager()

    @Published var currentLatitude: Double?
    @Published var currentLongitude: Double?
    @Published var isLocationAvailable: Bool = false
    @Published var locationError: String?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined

    private let locationManager = CLLocationManager()
    private var completionHandlers: [(Double?, Double?) -> Void] = []

    override private init() {
        super.init()
        setupLocationManager()
    }

    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest

        //  authorization durumunu set et
        authorizationStatus = locationManager.authorizationStatus
    }

    func requestLocationPermission() {
        locationManager.requestWhenInUseAuthorization()
    }

    // Uygulama açılışında çağrılacak
    func fetchCurrentLocation(completion: ((Double?, Double?) -> Void)? = nil) {
        if let completion = completion {
            completionHandlers.append(completion)
        }

        locationError = nil

        // Eğer izin varsa direkt al
        switch locationManager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            locationManager.startUpdatingLocation()
        case .notDetermined:
            requestLocationPermission()
        case .denied, .restricted:
            locationError = "Konum izni reddedildi."
            isLocationAvailable = false
            notifyCompletion(lat: nil, long: nil)
        @unknown default:
            break
        }
    }

    private func notifyCompletion(lat: Double?, long: Double?) {
        completionHandlers.forEach { $0(lat, long) }
        completionHandlers.removeAll()
    }

    var hasLocation: Bool {
        return currentLatitude != nil && currentLongitude != nil
    }

    var currentLocation: (latitude: Double, longitude: Double)? {
        guard let lat = currentLatitude, let long = currentLongitude else {
            return nil
        }
        return (lat, long)
    }
}

// MARK: - CLLocationManagerDelegate
extension LocationManager: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        // Authorization durumunu güncelle
        authorizationStatus = manager.authorizationStatus

        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            fetchCurrentLocation()
        case .denied, .restricted:
            locationError = "Konum izni reddedildi. Lütfen ayarlardan izin verin."
            isLocationAvailable = false
            notifyCompletion(lat: nil, long: nil)
        case .notDetermined:
            requestLocationPermission()
        @unknown default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }

        // Public değişkenleri güncelle
        currentLatitude = location.coordinate.latitude
        currentLongitude = location.coordinate.longitude
        isLocationAvailable = true
        locationError = nil

        // Completion handler'ları bilgilendir
        notifyCompletion(lat: currentLatitude, long: currentLongitude)

        locationManager.stopUpdatingLocation()
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        locationError = "Konum alınamadı: \(error.localizedDescription)"
        isLocationAvailable = false
        notifyCompletion(lat: nil, long: nil)
        locationManager.stopUpdatingLocation()
    }
}
