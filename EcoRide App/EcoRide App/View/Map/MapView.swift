//
//  MapView.swift
//  EcoRide App
//
//  Created by Linus on 03.11.25.
//
import SwiftUI
import MapKit

struct MapView: View {
    @Binding var cameraPosition: MapCameraPosition
        @Binding var selectedPlaceCoordinate: CLLocationCoordinate2D?
        @Namespace private var mapScope   // Scope verbindet Map und Controls   // Scope verbindet Map und Controls

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Karte selbst: fullscreen, unter Notch / Dynamic Island
            Map(position: $cameraPosition,
                interactionModes: .all,
                scope: mapScope          // <- Map bekommt denselben Scope
            ) {
                // Eigene Position
                    UserAnnotation()
                    
                    // Suchziel
                    if let coordinate = selectedPlaceCoordinate {
                        Marker("Destination", coordinate: coordinate)
                    }
            }
            .mapControls { }             // automatische Controls abschalten
                       // nur die Kachel ignoriert Safe Area

            // Floating-Bar oben rechts, an Safe Area ausgerichtet
            VStack(spacing: 16) {
                MapCompass(scope: mapScope)
                    .mapControlVisibility(.visible)
                MapUserLocationButton(scope: mapScope)
                    .labelStyle(.iconOnly)            // nur das Symbol
                            .clipShape(Circle())              // macht ihn wirklich rund
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
            .background {
                Rectangle()
                    .fill(.thickMaterial)
                    .opacity(0.8)   // <-- nur der Hintergrund, nicht der Inhalt
                    .clipShape(RoundedRectangle(cornerRadius: 32, style: .circular))
            }
            .padding(.leading, 16)
            .padding(.top, 64)
        }
        // Scope für Map + Controls im gleichen View-Hierarchie-Kontext setzen
        .mapScope(mapScope)
    }
}
