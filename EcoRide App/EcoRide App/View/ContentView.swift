//
//  ContentView.swift
//  EcoRide App
//
//  Created by Linus on 31.10.25.
//

import SwiftUI
import MapKit

struct ContentView: View {
    @State private var snap: SheetSnap = .peek
    @State private var searchText: String = ""
    @State private var showSettings = false
    @State private var showBikeOverview = false
    @State private var showPlaceOverview = false
    @State private var isSearchFocused = false
    @State private var cameraPosition: MapCameraPosition = .userLocation(fallback: .automatic)
    @State private var selectedPlaceCoordinate: CLLocationCoordinate2D?
    
    @StateObject private var searchCompleter = SearchService()
    @StateObject private var locationService = LocationService()

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                MapView(cameraPosition: $cameraPosition,
                        selectedPlaceCoordinate: $selectedPlaceCoordinate)
                    .ignoresSafeArea()
                
                BottomSheet(snap: $snap, onSnapChange: { newSnap in
                    if newSnap != .expanded {
                        isSearchFocused = false   // <-- Fokus deaktivieren, Tastatur schließen
                    }
                }) {
                    SearchBar(
                        query: $searchText,
                        onFocus: {
                            snap = .expanded
                            isSearchFocused = true
                        },
                        onSubmit: {
                            performSearch()
                        },
                        isFocusedExternally: $isSearchFocused
                    )
                } content: {
                    VStack(alignment: .leading, spacing: 16) {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                PrimaryActionButton(title: "Route") { /* TODO */ }
                                SecondaryActionButton(title: "Bikes", icon: "bicycle") {
                                    showBikeOverview = true
                                }
                                SecondaryActionButton(title: "Places", icon: "star") {
                                    showPlaceOverview = true
                                }
                                SecondaryActionButton(title: "Settings", icon: "gear") {
                                    showSettings = true
                                }
                                Spacer()
                            }
                        }

                        if isSearchFocused,
                               !searchText.isEmpty,
                               !searchCompleter.suggestions.isEmpty {

                                ScrollView {
                                    VStack(alignment: .leading, spacing: 8) {
                                        ForEach(Array(searchCompleter.suggestions.enumerated()), id: \.offset) { _, completion in
                                            Button {
                                                selectSuggestion(completion)
                                            } label: {
                                                VStack(alignment: .leading, spacing: 2) {
                                                    Text(completion.title)
                                                        .font(.headline)
                                                    if !completion.subtitle.isEmpty {
                                                        Text(completion.subtitle)
                                                            .font(.subheadline)
                                                            .foregroundStyle(.secondary)
                                                    }
                                                }
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                .padding(.vertical, 6)
                                            }
                                            .buttonStyle(.plain)

                                            Divider()
                                        }
                                    }
                                    .padding(.top, 4)
                                }

                            } else {
                                // Standard-Content, wenn nicht gesucht wird
                                CollapsingListView()
                            }
                    }
                }
                .padding(.horizontal, 4)
                .ignoresSafeArea(.keyboard, edges: .bottom)
            }
            .navigationDestination(isPresented: $showSettings) {
                SettingsView()
            }
            .navigationDestination(isPresented: $showBikeOverview) {
                BikeOverview()
            }
            .navigationDestination(isPresented: $showPlaceOverview) {
                PlaceOverview()
            }
        }
        .task {
                    // beim ersten Start nach Erlaubnis fragen
                    locationService.requestWhenInUseAuthorization()
                }
        .onChange(of: searchText) { oldValue, newValue in
            searchCompleter.updateQuery(newValue)
        }

    }
    private func performSearch() {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = trimmed

        let search = MKLocalSearch(request: request)
        search.start { response, error in
            guard error == nil,
                  let mapItem = response?.mapItems.first else {
                // Optional: Fehlerhandling / Alert
                return
            }
             guard let coordinate = mapItem.placemark.location?.coordinate else { return }

            // Ziel speichern (für Marker)
            selectedPlaceCoordinate = coordinate

            // Karte auf das Ziel zentrieren
            let span = MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            let region = MKCoordinateRegion(center: coordinate, span: span)
            cameraPosition = .region(region)

            // Vorschläge leeren
            searchCompleter.clear()

            // Tastatur schließen / Fokus raus
            isSearchFocused = false
            snap = .peek   // oder .collapsed, je nachdem was du willst
        }
    }
    private func selectSuggestion(_ completion: MKLocalSearchCompletion) {
        let request = MKLocalSearch.Request(completion: completion)
        let search = MKLocalSearch(request: request)

        search.start { response, error in
            guard error == nil,
                  let mapItem = response?.mapItems.first else {
                return
            }
            guard let coordinate = mapItem.placemark.location?.coordinate else { return }

            // Ziel speichern (für Marker)
            selectedPlaceCoordinate = coordinate

            // Karte auf das Ziel zentrieren
            let span = MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            let region = MKCoordinateRegion(center: coordinate, span: span)
            cameraPosition = .region(region)

            // Textfeld mit lesbarem Namen füllen
            let title = completion.title
            let subtitle = completion.subtitle
            if subtitle.isEmpty {
                searchText = title
            } else {
                searchText = "\(title), \(subtitle)"
            }

            // Vorschläge leeren & Sheet einklappen
            searchCompleter.clear()
            isSearchFocused = false
            snap = .peek
        }
    }

}


// MARK: - Kleine UI-Bausteine

struct PrimaryActionButton: View {
    let title: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .fontWeight(.semibold)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(.tint)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }
}

struct SecondaryActionButton: View {
    let title: String
    let icon: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                Text(title)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(.bar)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }
    
}


#Preview {
    ContentView()
}
