//
//  PlaceOverview.swift
//  EcoRide App
//
//  Created by Linus on 06.11.25.
//
import SwiftUI
import SwiftData

struct PlaceOverview: View {
    
    @Query var places: [Place]
    @Query var lastVisited: [History]
    
    @Environment(\.modelContext) private var context
    
    @State private var selectedPlace: Place? = nil
    @State private var placeToEdit: Place? = nil
    @State private var placeToDelete: Place? = nil
    @State private var showDeleteConfirmation: Bool = false
    
    @ViewBuilder
    private func placeRow(for place: Place) -> some View {
        Button(action: { self.selectedPlace = place }) {
            HStack {
                Image(systemName: "mappin")
                    .font(.largeTitle)
                Spacer()
                Text(place.name)
                    .bold()
            }
            .padding(.horizontal)
            .frame(height: 64)
            .frame(maxWidth: .infinity)
            .background(.thinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .padding(.horizontal)
        .buttonStyle(.plain)
        .contextMenu {
            Button("Edit") { self.placeToEdit = place }
            Button("Delete", role: .destructive) {
                self.placeToDelete = place
                self.showDeleteConfirmation = true
            }
        }
        .confirmationDialog(
            "Delete this bike?",
            isPresented: Binding(
                get: { self.showDeleteConfirmation && self.placeToDelete?.id == place.id },
                set: { newValue in
                    if !newValue {
                        self.showDeleteConfirmation = false
                        self.placeToDelete = nil
                    }
                }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                if let placeToDelete = self.placeToDelete {
                    self.context.delete(placeToDelete)
                    try? self.context.save()
                }
            }
            Button("Cancel", role: .cancel) {
                self.showDeleteConfirmation = false
                self.placeToDelete = nil
            }
        }
    }
    /*
     * TODO: Hier soll eine Liste aller gespeicherten Orte und der letzten 10 besuchten Orten angezeigt werden
     */
    var body: some View {
        
        VStack(spacing: 32) {
            
            HStack {
                Text("Place Overview")
                    .font(.largeTitle)
                    .bold()
                Spacer()
                NavigationLink {
                    AddBikeView()
                } label: {
                    Label("Add Place", systemImage: "plus.capsule")
                        .labelStyle(.iconOnly)
                        .font(.largeTitle)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal)
            
            ScrollView {
                Text("Saved")
                    .font(.caption)
                ForEach(places, id: \.id) { place in
                    placeRow(for: place)
                }
                Spacer()
                
                //TODO: Row in Generic umwandeln und in Components auslagern. Wird für Places, Bikes und History genutzt.
                
                /*
                Text("Last Visited")
                    .font(.caption)
                ForEach(lastVisited.prefix(10), id: \.id) { place in
                    placeRow(for: place)
                }
                 */
            }
            .padding(.horizontal)
            .navigationDestination(item: $selectedPlace) { place in
               //  PlaceView(place: place)
            }
            .navigationDestination(item: $placeToEdit) { place in
               // EditPlaceView(place: place)
            }
            
            Spacer()
            
        }
        
    }
}
