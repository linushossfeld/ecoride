//
//  BikeStore.swift
//  EcoRide App
//
//  Created by Linus on 04.11.25.
//
import SwiftUI
import Combine

final class BikeStore: ObservableObject {
    @Published var bikes: [Bike] = []
}
