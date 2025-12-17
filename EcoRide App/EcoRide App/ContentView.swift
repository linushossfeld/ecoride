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
    @Query private var user: [User]
    
    @State private var showSettings = false
    @State private var showBikeOverview = false
    @State private var showPlaceOverview = false
    @State private var settingsUser: User? = nil

    var body: some View {
        NavigationStack {
            
            HomeView(
                showSettings: $showSettings,
                showBikeOverview: $showBikeOverview,
                showPlaceOverview: $showPlaceOverview
            )
            .navigationDestination(item: $settingsUser) { user in
                SettingsView(user: user)
            }
            .navigationDestination(isPresented: $showBikeOverview) {
                BikeOverview()
            }
            .navigationDestination(isPresented: $showPlaceOverview) {
                PlaceOverview()
            }
            // Kompletter Müll
            .onChange(of: showSettings) {_, newValue in
                guard newValue else { return }
                if let u = user.first {
                    settingsUser = u
                } else {
                    do {
                        let u = try saveUser()
                        settingsUser = u
                    } catch {
                        print("Failed to create user: \(error)")
                    }
                }
                showSettings = false
            }
        }
    }
    
    //Müll. Sollte defintiv überarbeitet werden
    @discardableResult
    private func saveUser() throws -> User {
        let newUser = User(
            name: "Linus",
            weight: 68,
            height: 182,
            level: .intermediate
        )
        context.insert(newUser)
        try context.save()
        return newUser
    }
}

#Preview {
    ContentView()
}
