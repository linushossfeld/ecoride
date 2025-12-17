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
    
    @State private var weightText: String
    @State private var wheelRadiusText: String
    @State private var wheelWidthText: String
    @State private var motorWattText: String
    @State private var motorVoltText: String
    @State private var torqueText: String
    @State private var batteryCapacityWh: String
    @State private var batteryVoltText: String
    
    @State private var showSaveErrorAlert: Bool = false
    @State private var saveErrorMessage: String = "Error while saving the bike"

    init(bike: Bike) {
        self.bike = bike
        // Initialize @State backing storage from non-optional bike
        _name = State(initialValue: bike.name)
        _brand = State(initialValue: bike.brand)
        _type = State(initialValue: bike.type)
        _weightText = State(initialValue: String(bike.weight))
        _wheelRadiusText = State(initialValue: String(bike.wheelRadius))
        _wheelWidthText = State(initialValue: String (bike.wheelWidth))
        _motorWattText = State(initialValue: String (bike.motorWatt))
        _motorVoltText = State(initialValue: String( bike.motorVolt))
        _torqueText = State(initialValue: String (bike.torque))
        _batteryCapacityWh = State(initialValue: String (bike.batteryCapacityWh))
        _batteryVoltText = State(initialValue: String (bike.batteryVolt))
    }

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

                        TextField("Battery Capacity (Wh)", text: $batteryCapacityWh)
                            .keyboardType(.numberPad)

                        TextField("Battery Voltage (V)", text: $batteryVoltText)
                            .keyboardType(.numberPad)
                    }

                    // MARK: - Save Button
                    Button {
                        saveBike()
                    } label: {
                        Text("Save Changes")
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
            .navigationTitle("Edit Bike")
            .alert("Error", isPresented: $showSaveErrorAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(saveErrorMessage)
            }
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
            Int(batteryCapacityWh) != nil,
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
            let batteryCapacityWh = Int(batteryCapacityWh),
            let batteryVolt = Int(batteryVoltText)
        else {
            return
        }

        // Update the existing bike instance instead of creating a new one
        bike.name = name
        bike.brand = brand
        bike.type = type
        bike.weight = weight
        bike.wheelRadius = wheelRadius
        bike.wheelWidth = wheelWidth
        bike.motorVolt = motorVolt
        bike.motorWatt = motorWatt
        bike.torque = torque
        bike.batteryCapacityWh = batteryCapacityWh
        bike.batteryVolt = batteryVolt

        do {
            try context.save()
            dismiss()
        } catch {
            saveErrorMessage = error.localizedDescription
            showSaveErrorAlert = true
        }
    }
    
    
    // MARK: - Helpers
    
    private func parseDouble(_ text: String) -> Double? {
        let normalized = text.replacingOccurrences(of: ",", with: ".")
        return Double(normalized)
    }
}
