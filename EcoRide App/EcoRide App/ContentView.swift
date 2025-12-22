//
//  ContentView.swift
//  EcoRide App
//
//  Created by Linus on 31.10.25.
//

import SwiftUI
import MapKit
import SwiftData

struct ContentView: View {
    
    @Environment(\.modelContext) private var context
    
    @EnvironmentObject var userStore: UserStore
    
    @State private var showSettings = false
    @State private var showBikeOverview = false

    var body: some View {
        NavigationStack {
            
            HomeView(
                showSettings: $showSettings,
                showBikeOverview: $showBikeOverview,
            )
            .navigationDestination(isPresented: $showSettings) {
                SettingsView()
            }
            .navigationDestination(isPresented: $showBikeOverview) {
                BikeOverview()
            }
        }
    }
    
}

#Preview {
    ContentView()
}
