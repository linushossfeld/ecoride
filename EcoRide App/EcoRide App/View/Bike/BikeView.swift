//
//  BikeView.swift
//  EcoRide App
//
//  Created by Linus on 04.11.25.
//
import SwiftUI

struct BikeView: View {
    
    @Environment(\.modelContext) private var context
    
    @State private var name: String
    @State private var type: BikeType
    @State private var output: Int
    @State private var batteryWattage: Int
    @State private var brand: String
    
    init(bike: Bike) {
        self.bike = bike
        // Initialize @State backing storage from non-optional bike
        _name = State(initialValue: bike.name)
        _type = State(initialValue: bike.type)
        _output = State(initialValue: Int(bike.output))
        _batteryWattage = State(initialValue: Int(bike.batteryCapacityWh))
        _brand = State(initialValue: bike.brand)
    }
    
    private var bike: Bike
    /*
     * TODO: View muss Interessanter werden. ggf. mehr Daten ins Model einfügen, die nur hier angezeigt werden
     */
    var body: some View {
        NavigationStack {
            
            VStack(spacing:16){
                VStack{
                    Text("\(brand)")
                        .font(.headline)
                    Text("\(name)")
                        .bold()
                        .font(.largeTitle)
                }
                .frame(height: 80)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(style: StrokeStyle(lineWidth: 4)))
                .padding(.horizontal)
                
                HStack(spacing:32){
                    VStack {
                        Text("Output")
                            .font(.headline)
                        Text("\(output) kW")
                            .font(.title)
                    }
                    .frame(width: 128, height: 128)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(style: StrokeStyle(lineWidth: 4)))
                    
                    VStack {
                        Text("Battery")
                            .font(.headline)
                        Text("\(batteryWattage) W")
                            .font(.title)
                    }
                    .frame(width: 128, height: 128)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(style: StrokeStyle(lineWidth: 4)))
                }
                .padding()
            }
        }
        .navigationTitle("\(name)")
        
    }
}

#Preview {
    let bike = Bike (
        name: "Cruiser 4",
        brand: "Cowboy",
        type: .pedelec,
        output: 250,
        batteryCapacityWh: 480)
    
    BikeView(bike: bike)
}
