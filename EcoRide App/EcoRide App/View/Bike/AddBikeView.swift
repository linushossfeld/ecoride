//
//  AddBikeView.swift
//  EcoRide App
//
//  Created by Linus on 04.11.25.
//
import SwiftUI
import SwiftData

/*
 * View to add a bike to the fleet.
 */
struct AddBikeView: View {
    
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    @State private var name : String = ""
    @State private var brand: String = ""
    @State private var type : BikeType = .pedelec
    @State private var outputText : String = ""
    @State private var batteryWattageText : String = ""

    
    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                
                // Input for personal and technical data
                Form {
                    Section(header: Text("Personal")){
                        TextField("Name", text: $name)
                            .disableAutocorrection(true)
                        TextField("Brand", text: $brand)
                            .disableAutocorrection(true)
                    }
                    
                    Section(header: Text("Technical")){
                        Picker("Type", selection: $type) {
                            ForEach(BikeType.allCases, id: \.self) { bikeType in
                                Text(bikeType.displayName).tag(bikeType)
                            }
                        }
                        .pickerStyle(.segmented)
                        
                        TextField("Output (W)", text: $outputText)
                            .keyboardType(.numberPad)
                        
                        TextField("Battery Wattage (W)", text: $batteryWattageText)
                            .keyboardType(.numberPad)
                    }
                    
                    // Inputs are checked and then added to fleet
                    Button {
                        
                        let newBike = Bike(
                            name: name,
                            brand: brand,
                            type: type,
                            output: Int(outputText) ?? 0,
                            batteryCapacityWh: Int(batteryWattageText) ?? 0
                        )
                        
                        context.insert(newBike)
                        try? context.save()
                        dismiss()
                        
                    } label: {
                        Text("Add Bike to Fleet").bold()
                    }
                    .disabled(name.isEmpty || Int(outputText) == nil || Int(batteryWattageText) == nil)
                    .buttonStyle(.plain)
                    .frame(height: 64)
                    .frame(maxWidth: .infinity)
                    .background(.thinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding()
                }
            }
        }
        .navigationTitle("Add new bike")
    }
}

#Preview {
    AddBikeView()
}
