//
//  BikeOverview.swift
//  EcoRide App
//
//  Created by Linus on 04.11.25.
//
import SwiftUI
import SwiftData

struct BikeOverview: View {
    @Query private var bikes: [Bike]
    
    @Environment(\.modelContext) private var context
    
    @State private var selectedBike: Bike? = nil
    @State private var bikeToDelete: Bike? = nil
    @State private var bikeToEdit: Bike? = nil
    @State private var showDeleteConfirmation = false

    @ViewBuilder
    private func bikeRow(for bike: Bike) -> some View {
        Button(action: { self.selectedBike = bike }) {
            HStack {
                Image(systemName: "bicycle")
                    .font(.largeTitle)
                Spacer()
                Text(bike.name)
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
            Button("Edit") { self.bikeToEdit = bike }
            Button("Delete", role: .destructive) {
                self.bikeToDelete = bike
                self.showDeleteConfirmation = true
            }
        }
        .confirmationDialog(
            "Delete this bike?",
            isPresented: Binding(
                get: { self.showDeleteConfirmation && self.bikeToDelete?.id == bike.id },
                set: { newValue in
                    if !newValue {
                        self.showDeleteConfirmation = false
                        self.bikeToDelete = nil
                    }
                }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                if let bikeToDelete = self.bikeToDelete {
                    self.context.delete(bikeToDelete)
                    try? self.context.save()
                }
            }
            Button("Cancel", role: .cancel) {
                self.showDeleteConfirmation = false
                self.bikeToDelete = nil
            }
        }
    }

    var body: some View {
        
        VStack(spacing: 32) {
            
            HStack {
                Text("Bike Overview")
                    .font(.largeTitle)
                    .bold()
                Spacer()
                NavigationLink {
                    AddBikeView()
                } label: {
                    Label("Add Bike", systemImage: "plus.capsule")
                        .labelStyle(.iconOnly)
                        .font(.largeTitle)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal)
            
            ScrollView {
                
                ForEach(bikes, id: \.id) { bike in
                    bikeRow(for: bike)
                }
            }
            .padding(.horizontal)
            .navigationDestination(item: $selectedBike) { bike in
                BikeView(bike: bike)
            }
            .navigationDestination(item: $bikeToEdit) { bike in
                EditBikeView(bike: bike)
            }
            
            Spacer()
            
        }
        
    }
}

