//
//  ContentView.swift
//  EcoRide App
//
//  Created by Linus on 31.10.25.
//

import SwiftUI

struct ContentView: View {
    @State private var snap: SheetSnap = .peek
    @State private var searchText: String = ""
    @State private var showSettings = false
    @State private var showBikeOverview = false
    @State private var isSearchFocused = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                MapView()
                    .ignoresSafeArea()
                
                VStack {
                    HStack {
                        Spacer()
                        Button {
                            // TODO: Center on user location
                        } label: {
                            Image(systemName: "location.fill")
                                .padding(10)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                        }
                    }
                    .padding(.top, 12)
                    .padding(.horizontal, 12)
                    Spacer()
                }
                .allowsHitTesting(false)
                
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
                                SecondaryActionButton(title: "Places", icon: "star") { /* TODO */ }
                                SecondaryActionButton(title: "Settings", icon: "gear") {
                                    showSettings = true
                                }
                                Spacer()
                            }
                        }

                        CollapsingListView()
                    }
                }
                .ignoresSafeArea(.keyboard, edges: .bottom)
            }
            .navigationDestination(isPresented: $showSettings) {
                SettingsView()
            }
            .navigationDestination(isPresented: $showBikeOverview) {
                BikeOverview()
            }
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
