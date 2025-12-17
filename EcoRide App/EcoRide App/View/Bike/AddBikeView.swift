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

    // MARK: - Form State

    @State private var name: String = ""
    @State private var brand: String = ""
    @State private var type: BikeType = .pedelec

    @State private var weightText: String = ""
    @State private var wheelRadiusText: String = ""
    @State private var wheelWidthText: String = ""
    @State private var motorWattText: String = ""
    @State private var motorVoltText: String = ""
    @State private var torqueText: String = ""
    @State private var batteryCapacityText: String = ""
    @State private var batteryVoltText: String = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {

                Form {
                    // MARK: - Personal
                    Section(header: Text("Personal")) {
                        TextField("Name", text: $name)
                            .disableAutocorrection(true)

                        TextField("Brand", text: $brand)
                            .disableAutocorrection(true)
                    }

                    // MARK: - Technical
                    Section(header: Text("Technical")) {

                        Picker("Type", selection: $type) {
                            ForEach(BikeType.allCases, id: \.self) { bikeType in
                                Text(bikeType.displayName)
                                    .tag(bikeType)
                            }
                        }
                        .pickerStyle(.segmented)

                        TextField("Weight (kg)", text: $weightText)
                            .keyboardType(.decimalPad)

                        TextField("Wheel Radius (mm)", text: $wheelRadiusText)
                            .keyboardType(.decimalPad)

                        TextField("Wheel Width (mm)", text: $wheelWidthText)
                            .keyboardType(.decimalPad)

                        TextField("Motor Output (W)", text: $motorWattText)
                            .keyboardType(.numberPad)

                        TextField("Motor Voltage (V)", text: $motorVoltText)
                            .keyboardType(.numberPad)
                        
                        TextField("Torque (nm)", text: $torqueText)
                            .keyboardType(.numberPad)

                        TextField("Battery Capacity (Wh)", text: $batteryCapacityText)
                            .keyboardType(.numberPad)

                        TextField("Battery Voltage (V)", text: $batteryVoltText)
                            .keyboardType(.numberPad)
                    }

                    // MARK: - Add Button
                    Button {
                        saveBike()
                    } label: {
                        Text("Add Bike to Fleet")
                            .bold()
                    }
                    .disabled(!isFormValid)
                    .buttonStyle(.plain)
                    .frame(height: 64)
                    .frame(maxWidth: .infinity)
                    .background(.thinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding()
                }
            }
            .navigationTitle("Add new bike")
        }
    }

    // MARK: - Validation

    private var isFormValid: Bool {
        guard
            !name.isEmpty,
            !brand.isEmpty,
            parseDouble(weightText) != nil,
            parseDouble(wheelRadiusText) != nil,
            parseDouble(wheelWidthText) != nil,
            Int(motorWattText) != nil,
            Int(motorVoltText) != nil,
            Int(torqueText) != nil,
            Int(batteryCapacityText) != nil,
            Int(batteryVoltText) != nil
        else {
            return false
        }
        return true
    }

    // MARK: - Actions

    private func saveBike() {
        guard
            let weight = parseDouble(weightText),
            let wheelRadius = parseDouble(wheelRadiusText),
            let wheelWidth = parseDouble(wheelWidthText),
            let motorWatt = Int(motorWattText),
            let motorVolt = Int(motorVoltText),
            let torque = Int(torqueText),
            let batteryCapacityWh = Int(batteryCapacityText),
            let batteryVolt = Int(batteryVoltText)
        else {
            return
        }

        let newBike = Bike(
            name: name,
            brand: brand,
            type: type,
            weight: weight,
            wheelRadius: wheelRadius,
            wheelWidth: wheelWidth,
            motorVolt: motorVolt,
            motorWatt: motorWatt,
            torque: torque,
            batteryCapacityWh: batteryCapacityWh,
            batteryVolt: batteryVolt
        )

        context.insert(newBike)
        try? context.save()
        dismiss()
    }

    // MARK: - Helpers

    /// Parses a Double and akzeptiert sowohl Punkt als auch Komma als Dezimaltrennzeichen.
    private func parseDouble(_ text: String) -> Double? {
        let normalized = text.replacingOccurrences(of: ",", with: ".")
        return Double(normalized)
    }
}

#Preview {
    AddBikeView()
}
