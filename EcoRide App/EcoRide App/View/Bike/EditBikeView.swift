//
//  EditBikeView.swift
//  EcoRide App
//
//  Created by Linus on 08.11.25.
//
import SwiftUI
import SwiftData

struct EditBikeView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    // Inject the bike to edit (non-optional now)
    private let bike: Bike

    // Editable state, initialized in init(bike:)
    @State private var name: String
    @State private var brand: String
    @State private var type: BikeType
    @State private var outputText: String
    @State private var batteryWattageText: String

    init(bike: Bike) {
        self.bike = bike
        // Initialize @State backing storage from non-optional bike
        _name = State(initialValue: bike.name)
        _brand = State(initialValue: bike.brand)
        _type = State(initialValue: bike.type)
        _outputText = State(initialValue: String(bike.output))
        _batteryWattageText = State(initialValue: String(bike.batteryCapacityWh))
    }

    var body: some View {
        VStack(spacing: 32) {
            Form {
                Section(header: Text("Personal")) {
                    TextField("Name", text: $name)
                        .disableAutocorrection(true)
                    TextField("Brand", text: $brand)
                        .disableAutocorrection(true)
                }

                Section(header: Text("Technical")) {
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

                Button {

                    // Update existing bike's properties
                    bike.name = name
                    bike.brand = brand
                    bike.type = type
                    bike.output = Int(outputText) ?? 0
                    bike.batteryCapacityWh = Int(batteryWattageText) ?? 0

                    try? context.save()
                    dismiss()

                } label: {
                    Text("Save Changes").bold()
                }
                .disabled(name.isEmpty || brand.isEmpty || Int(outputText) == nil || Int(batteryWattageText) == nil)
                .buttonStyle(.plain)
                .frame(height: 64)
                .frame(maxWidth: .infinity)
                .background(.thinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding()
            }
        }
        .navigationTitle("Edit bike")
    }
}

