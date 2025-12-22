import SwiftUI
import MapKit
import CoreLocation

struct HomeView: View {
    // Navigation nach außen
    @Binding var showSettings: Bool
    @Binding var showBikeOverview: Bool

    // Service für Sheet, Suche und Routing
    @StateObject private var viewModel = HomeViewService()
    @StateObject private var navigation = NavigationController()


    // Standort aus Environment
    @EnvironmentObject private var locationService: LocationService
    

    var body: some View {
        ZStack(alignment: .bottom) {
            MapView(
                cameraPosition: $viewModel.cameraPosition,
                selectedPlaceCoordinate: $viewModel.selectedPlaceCoordinate,
                routePolyline: viewModel.currentRoute?.polyline,
                isNavigating: navigation.isActive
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

                        if viewModel.hasSuggestions {
                            suggestionsList
                        } else {
                            actionButtonsRow
                            if (viewModel.currentRoute == nil) {
                                CollapsingListView()
                            }
                        }
                    }
                }
            )
            .padding(.horizontal, 4)
            .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .onAppear {
            navigation.onRerouteRequested = { [weak viewModel] newStart in
                // Re-route von aktueller Position zum selben Ziel
                viewModel?.startRoute(from: newStart)

                // Optional: automatisch weiter navigieren, sobald neue Route da ist
                // -> machen wir unten über onChange(currentRoute)
            }
        }
        .onChange(of: locationService.currentLocation) { _, newLoc in
            guard let newLoc else { return }

            // Navigation-Engine updaten
            navigation.update(location: newLoc)

            guard navigation.isActive else { return }

            // 1) Heading bestimmen: course wenn verfügbar, sonst compass heading
            let speed = newLoc.speed // m/s (kann -1 sein)
            let hasValidCourse = newLoc.course >= 0 && newLoc.course <= 360
            let useCourse = hasValidCourse && speed >= 1.2 // ~4.3 km/h

            let headingDeg: CLLocationDirection
            if useCourse {
                headingDeg = newLoc.course
            } else if let h = locationService.heading?.trueHeading, h > 0 {
                headingDeg = h
            } else {
                headingDeg = 0
            }

            // 2) Kamera folgt + dreht
            let cam = MapCamera(
                centerCoordinate: newLoc.coordinate,
                distance: 450,
                heading: headingDeg,
                pitch: 60
            )

            withAnimation(.linear(duration: 0.25)) {
                viewModel.cameraPosition = .camera(cam)
            }
        }
        .onChange(of: viewModel.currentRoute?.polyline.pointCount ?? 0) { _, _ in
            // Wenn wir gerade navigieren und es kam eine neue Route (z.B. durch reroute),
            // Route direkt im NavigationController aktualisieren.
            if navigation.isActive, let polyline = viewModel.currentRoute?.polyline {
                navigation.start(with: polyline)
            }
        }
        .overlay(alignment: .top) {
            if navigation.isActive {
                VStack(spacing: 6) {
                    Text(navigation.nextInstruction)
                        .font(.headline)

                    Text("In \(Int(navigation.distanceToNextManeuver)) m • Rest \(Int(navigation.remainingDistance)) m")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(.thickMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(.top, 60)
                .padding(.horizontal, 16)
            }
        }
        .onChange(of: CoordinateKey(viewModel.selectedPlaceCoordinate)) { _, newKey in
            guard newKey != nil else { return }
            guard let userLoc = locationService.currentLocation?.coordinate else {
                print("Keine User-Location verfügbar – kann Route noch nicht berechnen.")
                return
            }
            viewModel.startRoute(from: userLoc)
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
                
                if (viewModel.currentRoute != nil) {
                    PrimaryActionButton(title: navigation.isActive ? "Stop" : "Start Navi") {
                        
                        
                        if navigation.isActive {
                            navigation.stop()
                            viewModel.clearRouteAndDestination()
                        } else if let polyline = viewModel.currentRoute?.polyline {
                            navigation.start(with: polyline)
                            viewModel.cameraPosition = .userLocation(fallback: .automatic)
                            
                        }
                        
                    }
                }
                
                    SecondaryActionButton(title: "Bikes", icon: "bicycle") {
                        showBikeOverview = true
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

struct CoordinateKey: Equatable {
    let lat: Double
    let lon: Double

    init?(_ coord: CLLocationCoordinate2D?) {
        guard let c = coord else { return nil }
        self.lat = c.latitude
        self.lon = c.longitude
    }
}

