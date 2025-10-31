//
//  Item.swift
//  EcoRide App
//
//  Created by Linus on 31.10.25.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
