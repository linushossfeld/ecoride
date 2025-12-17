//
//  BikeView.swift
//  EcoRide App
//
//  Created by Linus on 04.11.25.
//
import SwiftUI

struct BikeView: View {
    
    let bike: Bike

    init(bike: Bike) {
        self.bike = bike
    }

    var body: some View {
        VStack(spacing: 16) {
            VStack {
                Text(bike.brand)
                    .font(.headline)
                Text(bike.name)
                    .bold()
                    .font(.largeTitle)
            }
            .frame(height: 80)
            .frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(style: StrokeStyle(lineWidth: 2))
            )
            
            //MARK: - General
            HStack(spacing: 8) {
                
                Image(systemName: "helmet.fill")
                    .imageScale(.large)
                Divider()
                StatView(name: "Weight", value: bike.weight, unit: "kg")
                Divider()
                StatView(name: "Wheel Radius", value: bike.wheelRadius, unit: "mm")
                Divider()
                StatView(name: "Wheel Width", value: bike.wheelWidth, unit: "mm")
                
            }
            .padding(.horizontal,8)
            .frame(height: 96)
            .frame(maxWidth: .infinity, alignment: .leading)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(style: StrokeStyle(lineWidth: 2))
            )
            
            //MARK: - Battery
            HStack(spacing: 8) {
                
                Image(systemName: "battery.100percent")
                    .imageScale(.large)
                Divider()
                StatView(name: "Capacity", value: Double(bike.batteryCapacityWh), unit: "Wh")
                Divider()
                StatView(name: "Voltage", value: Double(bike.batteryVolt), unit: "V")
                Divider()
                StatView(name: "Amperage", value: bike.batteryAmpH, unit: "Ah")
                
            }
            .padding(.horizontal,8)
            .frame(height: 96)
            .frame(maxWidth: .infinity, alignment: .leading)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(style: StrokeStyle(lineWidth: 2))
            )
            
            //MARK: - Motor
            
            HStack(spacing: 8) {
                
                Image(systemName: "bolt.fill")
                    .imageScale(.large)
                Divider()
                StatView(name: "Motor Output", value: Double(bike.motorWatt), unit: "W")
                Divider()
                StatView(name: "Motor Voltage", value: Double(bike.motorVolt), unit: "V")
                Divider()
                StatView(name: "Torque", value: Double(bike.torque), unit: "nm")
                
            }
            .padding(.horizontal,8)
            .frame(height: 96)
            .frame(maxWidth: .infinity, alignment: .leading)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(style: StrokeStyle(lineWidth: 2))
            )
            
            Spacer()
            
        }
        .navigationTitle(bike.name)
        .padding(.horizontal)
        .padding(.vertical, 32)
        
        
    }
    
}

//MARK: - View Helper

struct StatView: View {
    
    let name : String
    let value : Double
    let unit : String
    
    var body: some View {
        VStack {
            Text(name)
                .bold()
            Text("\(value)" + " " + unit)
                
        }
        
    }
}

#Preview {
    let dummyBike = Bike(
        name: "City Commuter",
        brand: "EcoRide",
        type: .pedelec,
        weight: 22.5,
        wheelRadius: 350,
        wheelWidth: 45,
        motorVolt: 36,
        motorWatt: 250,
        torque: 45,
        batteryCapacityWh: 504,
        batteryVolt: 36
    )
    
        BikeView(bike: dummyBike)
    
}

