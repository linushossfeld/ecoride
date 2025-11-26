//
//  ContentView.swift
//  EcoRide App
//
//  Created by Linus on 31.10.25.
//

import SwiftUI
import MapKit

struct ContentView: View {
    @State private var showSettings = false
    @State private var showBikeOverview = false
    @State private var showPlaceOverview = false

    var body: some View {
        NavigationStack {
            HomeView(
                showSettings: $showSettings,
                showBikeOverview: $showBikeOverview,
                showPlaceOverview: $showPlaceOverview
            )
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
    }
}

#Preview {
    ContentView()
}
