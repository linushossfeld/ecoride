//
//  HomeViewService.swift
//  EcoRide App
//
//  Created by Linus on 26.11.25.
//

import Foundation
import SwiftUI
import MapKit
import Combine

final class HomeViewService: ObservableObject {
    @Published var snap: SheetSnap = .peek
        @Published var searchText: String = ""
        @Published var isSearchFocused: Bool = false
        @Published var cameraPosition: MapCameraPosition = .userLocation(fallback: .automatic)
        @Published var selectedPlaceCoordinate: CLLocationCoordinate2D?
        @Published private(set) var suggestions: [MKLocalSearchCompletion] = []
        @Published var currentRoute: RoutePlanningResult?      // <--- WICHTIG

        private let searchService = SearchService()
        private let settingsStore = SettingsStore()
        private lazy var routePlanner = RoutePlannerService(settingsStore: settingsStore)

        private var cancellables = Set<AnyCancellable>()

        init() {
            searchService.$suggestions
                .receive(on: DispatchQueue.main)
                .sink { [weak self] newSuggestions in
                    self?.suggestions = newSuggestions
                }
                .store(in: &cancellables)
        }

        var hasSuggestions: Bool {
            isSearchFocused && !searchText.isEmpty && !suggestions.isEmpty
        }

    // MARK: - Suche

    func onChangeSearchText(_ newValue: String) {
        searchService.updateQuery(newValue)
    }

    func clearSuggestions() {
        searchService.clear()
    }

    func focusSearch() {
        snap = .expanded
        isSearchFocused = true
    }

    func onSheetSnapChange(_ newSnap: SheetSnap) {
        snap = newSnap
        if newSnap != .expanded {
            isSearchFocused = false
        }
    }

    func performSearch() {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = trimmed

        let search = MKLocalSearch(request: request)
        search.start { [weak self] response, error in
            guard let self,
                  error == nil,
                  let mapItem = response?.mapItems.first,
                  let coordinate = mapItem.placemark.location?.coordinate else {
                return
            }

            DispatchQueue.main.async {
                self.updateMapForDestination(coordinate: coordinate)
                self.clearSuggestions()
                self.isSearchFocused = false
                self.snap = .peek
            }
        }
    }

    func selectSuggestion(_ completion: MKLocalSearchCompletion) {
        let request = MKLocalSearch.Request(completion: completion)
        let search = MKLocalSearch(request: request)

        search.start { [weak self] response, error in
            guard let self,
                  error == nil,
                  let mapItem = response?.mapItems.first,
                  let coordinate = mapItem.placemark.location?.coordinate else {
                return
            }

            DispatchQueue.main.async {
                self.updateMapForDestination(coordinate: coordinate)

                let title = completion.title
                let subtitle = completion.subtitle
                self.searchText = subtitle.isEmpty ? title : "\(title), \(subtitle)"

                self.clearSuggestions()
                self.isSearchFocused = false
                self.snap = .peek
            }
        }
    }

    // MARK: - Routing

    func startRoute(from start: CLLocationCoordinate2D) {
            guard let destination = selectedPlaceCoordinate else {
                print("Kein Ziel für Routing gesetzt.")
                return
            }

            routePlanner.calculateRoute(from: start, to: destination) { [weak self] result in
                switch result {
                case .success(let planningResult):
                    DispatchQueue.main.async {
                        print("ROUTE DEBUG: polyline points = \(planningResult.polyline.pointCount), distance = \(planningResult.distance)")
                        self?.currentRoute = planningResult

                        let rect = planningResult.polyline.boundingMapRect
                        let region = MKCoordinateRegion(rect)
                        self?.cameraPosition = MapCameraPosition.region(region)
                    }
                case .failure(let error):
                    print("Route planning error:", error.localizedDescription)
                }
            }
        }

    // MARK: - Map-Update

    private func updateMapForDestination(coordinate: CLLocationCoordinate2D) {
        selectedPlaceCoordinate = coordinate
        let span = MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        let region = MKCoordinateRegion(center: coordinate, span: span)
        cameraPosition = MapCameraPosition.region(region)
    }
    
    func clearRouteAndDestination() {
        currentRoute = nil
        selectedPlaceCoordinate = nil
        // optional:
        searchText = ""
        cameraPosition = .userLocation(fallback: .automatic)
    }
    
}
