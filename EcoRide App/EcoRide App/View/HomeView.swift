//
//  HomeView.swift
//  EcoRide App
//
//  Created by Linus on 26.11.25.
//
import SwiftUI
import MapKit

struct HomeView: View {
    // Navigation nach außen
    @Binding var showSettings: Bool
    @Binding var showBikeOverview: Bool
    @Binding var showPlaceOverview: Bool

    // ViewModel hält Map-, Sheet- und Suchzustand
    @StateObject private var viewModel = HomeViewService()

    var body: some View {
        ZStack(alignment: .bottom) {
            MapView(
                cameraPosition: $viewModel.cameraPosition,
                selectedPlaceCoordinate: $viewModel.selectedPlaceCoordinate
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
            viewModel.onAppear()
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
                    // TODO: Routing starten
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

