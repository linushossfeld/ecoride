import SwiftUI
import MapKit

struct HomeView: View {
    // Navigation nach außen
    @Binding var showSettings: Bool
    @Binding var showBikeOverview: Bool
    @Binding var showPlaceOverview: Bool

    // Service für Sheet, Suche und Routing
    @StateObject private var viewModel = HomeViewService()

    // Standort aus Environment
    @EnvironmentObject private var locationService: LocationService
    

    var body: some View {
        ZStack(alignment: .bottom) {
            MapView(
                cameraPosition: $viewModel.cameraPosition,
                selectedPlaceCoordinate: $viewModel.selectedPlaceCoordinate,
                routePolyline: viewModel.currentRoute?.polyline
            )
            .ignoresSafeArea()

            BottomSheet(
                snap: $viewModel.snap,
                onSnapChange: { newSnap in
                    viewModel.onSheetSnapChange(newSnap)
                },
                header: {
                    SearchBar(
                        query: $viewModel.searchText,
                        onFocus: {
                            viewModel.focusSearch()
                        },
                        onSubmit: {
                            viewModel.performSearch()
                        },
                        isFocusedExternally: $viewModel.isSearchFocused
                    )
                },
                content: {
                    VStack(alignment: .leading, spacing: 16) {
                        actionButtonsRow

                        if viewModel.hasSuggestions {
                            suggestionsList
                        } else {
                            CollapsingListView()
                        }
                    }
                }
            )
            .padding(.horizontal, 4)
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .task {
            // Hier einmalig nach Erlaubnis fragen
            locationService.requestWhenInUseAuthorization()
        }
        .onChange(of: viewModel.searchText) { _, newValue in
            viewModel.onChangeSearchText(newValue)
        }
    }
}

// MARK: - Unter-Views

private extension HomeView {
    var actionButtonsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                
                
                PrimaryActionButton(title: "Route") {
                    guard let start = locationService.currentLocation else {
                        print("Keine User-Location verfügbar – Routing kann nicht gestartet werden.")
                        return
                    }
                    viewModel.startRoute(from: start)
                }
                
                SecondaryActionButton(title: "Bikes", icon: "bicycle") {
                    showBikeOverview = true
                }
                SecondaryActionButton(title: "Places", icon: "star") {
                    showPlaceOverview = true
                }
                SecondaryActionButton(title: "Settings", icon: "gear") {
                    showSettings = true
                }
                Spacer(minLength: 0)
            }
        }
    }

    var suggestionsList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(viewModel.suggestions.enumerated()), id: \.offset) { _, completion in
                    Button {
                        viewModel.selectSuggestion(completion)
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
    }
}
