//
//  SettingsStore.swift
//  EcoRide App
//
//  Created by Linus on 04.11.25.
//
import SwiftUI
import Combine

final class SettingsStore: ObservableObject {
    /*
     * TODO: Hier sollen alle Einstellungsoptionen hin
     */
    @AppStorage("lang") var lang: String = "en"
}
