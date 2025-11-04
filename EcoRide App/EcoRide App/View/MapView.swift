//
//  MapView.swift
//  EcoRide App
//
//  Created by Linus on 03.11.25.
//
import SwiftUI

struct MapView: View {
    var body: some View {
        // Platzhalter – später durch MapKit/Mapbox ersetzen
        Rectangle()
            .fill(LinearGradient(colors: [.blue.opacity(0.25), .green.opacity(0.25)],
                                 startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay(
                Image(systemName: "map")
                    .font(.system(size: 80, weight: .light))
                    .opacity(0.25)
            )
            .ignoresSafeArea()
    }
}
