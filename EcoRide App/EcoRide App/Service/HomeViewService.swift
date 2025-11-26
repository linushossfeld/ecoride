//
//  HomeViewService.swift
//  EcoRide App
//
//  Created by Linus on 26.11.25.
//

import SwiftUI
import Foundation
import MapKit
import Combine

final class HomeViewService: ObservableObject {
    @Published var snap: SheetSnap = .peek
    @Published var searchText: String = ""
    @Published var isSearchFocused: Bool = false
    @Published var cameraPosition: MapCameraPosition = .userLocation(fallback: .automatic)
    @Published var selectedPlaceCoordinate: CLLocationCoordinate2D?
    @Published private(set) var suggestions: [MKLocalSearchCompletion] = []

    private let searchService = SearchService()
    private let locationService = LocationService()
    private var cancellables = Set<AnyCancellable>()

    init() {
        // SearchService-Suggestions in ViewModel spiegeln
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

    // MARK: - Lifecycle

    func onAppear() {
        locationService.requestWhenInUseAuthorization()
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
                self.snap = .peek   // oder .collapsed – je nach UX-Wunsch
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

    // MARK: - Map-Update

    private func updateMapForDestination(coordinate: CLLocationCoordinate2D) {
        selectedPlaceCoordinate = coordinate
        let span = MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        let region = MKCoordinateRegion(center: coordinate, span: span)
        cameraPosition = .region(region)
    }
}
