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
    var routePolyline: MKPolyline? = nil       // <--- muss so heißen
    @Namespace private var mapScope

    var body: some View {
        ZStack(alignment: .topLeading) {
            Map(
                position: $cameraPosition,
                interactionModes: .all,
                scope: mapScope
            ) {
                // User-Position
                UserAnnotation()

                // Marker fürs Ziel
                if let coordinate = selectedPlaceCoordinate {
                    Marker("", coordinate: coordinate)
                }

                // ROUTE-ZEICHNUNG
                if let polyline = routePolyline {
                    MapPolyline(polyline)
                        .stroke(.blue, lineWidth: 4)
                        
                }
            }
            .mapControls { }

            // Overlay-Controls (Kompass, Location-Button)
            VStack(spacing: 16) {
                MapCompass(scope: mapScope)
                    .mapControlVisibility(.visible)
                MapUserLocationButton(scope: mapScope)
                    .labelStyle(.iconOnly)
                    .clipShape(Circle())
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
            .background {
                Rectangle()
                    .fill(.thickMaterial)
                    .opacity(0.8)
                    .clipShape(RoundedRectangle(cornerRadius: 32, style: .circular))
            }
            .padding(.leading, 16)
            .padding(.top, 64)
        }
        .mapScope(mapScope)
    }
}
