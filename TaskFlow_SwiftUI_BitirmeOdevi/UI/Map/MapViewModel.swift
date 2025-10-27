//
//  MapViewModel.swift
//  TaskFlow_SwiftUI_BitirmeOdevi
//
//  Created by vili on 21.10.2025.
//

import Foundation
import SwiftUI
import CoreLocation
import MapKit
import Combine

class MapViewModel: ObservableObject {
    @Published var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 41.0082, longitude: 28.9784), // İstanbul default
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        )
    )

    @Published var currentLocation: MapLocation?

    private let locationManager = LocationManager.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        setupLocationObservers()
        updateLocationFromManager()
    }

    private func setupLocationObservers() {
        // LocationManager'dan gelen güncellemeleri dinle
        locationManager.$currentLatitude
            .combineLatest(locationManager.$currentLongitude)
            .sink { [weak self] latitude, longitude in
                guard let self = self,
                      let lat = latitude,
                      let long = longitude else { return }

                // Konum bilgisini güncelle
                self.currentLocation = MapLocation(latitude: lat, longitude: long)

                // Harita güncelle
                self.cameraPosition = .region(
                    MKCoordinateRegion(
                        center: CLLocationCoordinate2D(latitude: lat, longitude: long),
                        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                    )
                )
            }
            .store(in: &cancellables)
    }

    func updateLocationFromManager() {
        if let lat = locationManager.currentLatitude,
           let long = locationManager.currentLongitude {
            currentLocation = MapLocation(latitude: lat, longitude: long)
            cameraPosition = .region(
                MKCoordinateRegion(
                    center: CLLocationCoordinate2D(latitude: lat, longitude: long),
                    span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                )
            )
        }
    }

    func refreshLocation() {
        locationManager.fetchCurrentLocation()
    }

    var locationError: String? {
        locationManager.locationError
    }

    var isLoading: Bool {
        !locationManager.isLocationAvailable && locationManager.locationError == nil
    }
}
